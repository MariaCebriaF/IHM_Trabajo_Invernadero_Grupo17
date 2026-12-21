#include "sistema.h"
#include "simulador.h"

#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSettings>
#include <QStandardPaths>
#include <QTextStream>
#include <QtMath>
#include <algorithm>
#include <utility>

namespace {

const int MinutosMuestras = 3 * 24 * 60;    // se guardan 3 días de muestras (1 por minuto)
const int MaxEventosMemoria = 500;

QString num(double v, int dec)
{
    QString s = QString::number(v, 'f', dec);
    s.replace(QLatin1Char('.'), QLatin1Char(','));
    if (s.startsWith(QLatin1Char('-'))) s.replace(0, 1, QStringLiteral("−"));
    return s;
}

QString hhmm(const QDateTime &t) { return t.toString(QStringLiteral("hh:mm")); }

int rango(const QString &prioridad)
{
    if (prioridad == QLatin1String("critica")) return 0;
    if (prioridad == QLatin1String("alta")) return 1;
    return 2;
}

QString etiquetaPrioridad(const QString &prioridad)
{
    if (prioridad == QLatin1String("critica")) return QStringLiteral("▲ CRÍTICA");
    if (prioridad == QLatin1String("alta")) return QStringLiteral("● ALTA");
    return QStringLiteral("◆ MEDIA");
}

QString nombreTipo(const QString &tipo)
{
    if (tipo == QLatin1String("calefaccion")) return QStringLiteral("Calefacción");
    if (tipo == QLatin1String("ventana")) return QStringLiteral("Ventanas cenitales");
    if (tipo == QLatin1String("malla")) return QStringLiteral("Mallas de sombreo");
    return QStringLiteral("Bomba de riego");
}

} // namespace

Sistema::Sistema(Simulador *simulador, QObject *parent)
    : QObject(parent), m_sim(simulador)
{
    const QString dir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    QDir().mkpath(dir);
    m_ficheroHistorico = QDir(dir).filePath(QStringLiteral("historico.jsonl"));

    connect(m_sim, &Simulador::minutoSimulado, this, &Sistema::alMinuto);
    connect(m_sim, &Simulador::actualizado, this, &Sistema::alActualizar);

    cargarHistorico();
    escenarioInicial();
}

// ---------------------------------------------------------------- escenario
void Sistema::escenarioInicial()
{
    m_equipos.clear();
    for (int inv = 1; inv <= Simulador::NumInvernaderos; ++inv) {
        const QStringList tipos = { QStringLiteral("calefaccion"), QStringLiteral("ventana"),
                                    QStringLiteral("malla"), QStringLiteral("bomba") };
        const QStringList sufijos = { QStringLiteral("cal"), QStringLiteral("ven"),
                                      QStringLiteral("mal"), QStringLiteral("bomba") };
        for (int i = 0; i < tipos.size(); ++i) {
            Equipo e;
            e.id = QStringLiteral("i%1-%2").arg(inv).arg(sufijos[i]);
            e.inv = inv;
            e.tipo = tipos[i];
            e.nombre = tipos[i] == QLatin1String("bomba") ? QStringLiteral("Bomba %1").arg(inv) : nombreTipo(tipos[i]);
            m_equipos.append(e);
        }
    }
    // Escenario E2 (Entrega 2): el instalador dejó ayer la calefacción del
    // invernadero 2 apagada en manual. Si llega una helada, nadie la enciende.
    if (Equipo *e = equipo(QStringLiteral("i2-cal"))) {
        e->manual = true;
        e->objetivo = false;
        e->desde = QStringLiteral("ayer 17:40");
    }

    m_programas.clear();
    auto programa = [this](int inv, const QString &sector, int duracion, const QString &horas,
                           const QString &dias, bool condicion, int umbral, const QString &estado) {
        Programa p;
        p.inv = inv; p.sector = sector; p.duracion = duracion; p.horas = horas;
        p.dias = dias; p.condicion = condicion; p.umbral = umbral; p.estado = estado;
        m_programas.append(p);
    };
    programa(3, QStringLiteral("A"), 10, QStringLiteral("08:00"), QStringLiteral("Todos los días"), false, 30, QStringLiteral("Activo"));
    programa(3, QStringLiteral("B"), 80, QStringLiteral("07:00"), QStringLiteral("Todos los días"), false, 35, QStringLiteral("Suspendido"));
    programa(3, QStringLiteral("C"), 8, QStringLiteral("09:00"), QStringLiteral("Todos los días"), true, 40, QStringLiteral("Activo"));
    programa(3, QStringLiteral("D"), 6, QStringLiteral("15:00"), QStringLiteral("Todos los días"), false, 30, QStringLiteral("Sin activar"));
    programa(1, QStringLiteral("A"), 8, QStringLiteral("08:30"), QStringLiteral("Cada 2 días"), true, 32, QStringLiteral("Activo"));
    programa(1, QStringLiteral("B"), 8, QStringLiteral("08:40"), QStringLiteral("Cada 2 días"), true, 32, QStringLiteral("Activo"));
    programa(2, QStringLiteral("A"), 6, QStringLiteral("08:00"), QStringLiteral("Todos los días"), true, 36, QStringLiteral("Activo"));
    programa(2, QStringLiteral("B"), 8, QStringLiteral("09:00"), QStringLiteral("Todos los días"), false, 30, QStringLiteral("Activo"));

    m_limites.clear();
    for (int inv = 1; inv <= Simulador::NumInvernaderos; ++inv)
        m_limites.append(limitesCultivo(cultivo(inv)));

    m_alarmas.clear();
    m_riegos.clear();
    m_muestras.clear();
    m_recordatorio.clear();
    m_ultimaSugerencia.clear();
    m_ultimoSuelo.clear();

    // La simulación empieza a las 23:30 del día anterior y se adelanta 4 horas
    // (sin registrar eventos) para que las tendencias tengan datos al arrancar.
    m_sim->reiniciar(QDateTime(QDate::currentDate().addDays(-1), QTime(23, 30)));
    for (const Equipo &e : std::as_const(m_equipos)) enviar(e, e.objetivo);
}

void Sistema::arrancar()
{
    m_calentando = true;
    m_sim->avanzarMinutos(4 * 60);
    m_calentando = false;
    anadirEvento({ ahora(), QStringLiteral("Evento"), QStringLiteral("Inicio de la aplicación"), QStringLiteral("sistema"), 0 });
    reconstruir();
    m_sim->arrancar();
}

void Sistema::reiniciarEscenario()
{
    m_sim->quitarFallos();
    escenarioInicial();
    m_calentando = true;
    m_sim->avanzarMinutos(4 * 60);
    m_calentando = false;
    anadirEvento({ ahora(), QStringLiteral("Simulador"), QStringLiteral("Escenario reiniciado (03:30, sin fallos)"), QStringLiteral("facilitador"), 0 });
    reconstruir();
}

// ---------------------------------------------------------------- propiedades simples
QDateTime Sistema::ahora() const { return m_sim->hora(); }
QString Sistema::hora() const { return hhmm(m_sim->hora()); }
bool Sistema::aguaDisponible() const { return m_sim->aguaDisponible(); }

QVariantMap Sistema::exterior() const
{
    const double t = m_sim->temperaturaExterior();
    const double hr = m_sim->humedadExterior();
    const double rad = m_sim->radiacion();
    return {
        { QStringLiteral("temp"), t },
        { QStringLiteral("hr"), hr },
        { QStringLiteral("radiacion"), rad },
        { QStringLiteral("texto"), QStringLiteral("%1 °C · %2 % HR · %3 W/m²").arg(num(t, 1), num(hr, 0), num(rad, 0)) }
    };
}

QString Sistema::cultivo(int inv) const
{
    return inv == 1 ? QStringLiteral("Pimiento") : QStringLiteral("Tomate");
}

int Sistema::contar(const QString &prioridad) const
{
    int n = 0;
    for (const Alarma &a : m_alarmas)
        if (a.prioridad == prioridad) ++n;
    return n;
}

QString Sistema::usuarioRecordado() const
{
    return QSettings().value(QStringLiteral("sesion/usuarioRecordado")).toString();
}

void Sistema::setUsuarioRecordado(const QString &usuario)
{
    if (usuario == usuarioRecordado()) return;
    QSettings().setValue(QStringLiteral("sesion/usuarioRecordado"), usuario);
    emit usuarioRecordadoCambiado();
}

// ---------------------------------------------------------------- sesión
QVariantMap Sistema::iniciarSesion(const QString &usuario, const QString &clave)
{
    // Usuarios de la prueba (Entrega 2). La contraseña no se comprueba en la
    // demostración, pero no puede estar vacía.
    const QString u = usuario.trimmed().toLower();
    QString nombre, rol;
    if (u.startsWith(QStringLiteral("rafael"))) { nombre = QStringLiteral("Rafael G."); rol = QStringLiteral("Experto"); }
    else if (u.startsWith(QStringLiteral("amparo"))) { nombre = QStringLiteral("Amparo F."); rol = QStringLiteral("Operario"); }
    else if (u.startsWith(QStringLiteral("lucia")) || u.startsWith(QStringLiteral("lucía"))) { nombre = QStringLiteral("Lucía M."); rol = QStringLiteral("Investigador/Estudiante"); }
    if (nombre.isEmpty())
        return { { QStringLiteral("ok"), false }, { QStringLiteral("error"), QStringLiteral("Usuario no reconocido. Pruebe con amparo, rafael o lucia.") } };
    if (clave.isEmpty())
        return { { QStringLiteral("ok"), false }, { QStringLiteral("error"), QStringLiteral("Escriba la contraseña.") } };
    registrar(QStringLiteral("Inicio de sesión (%1)").arg(rol), nombre, QStringLiteral("Sesión"));
    return { { QStringLiteral("ok"), true }, { QStringLiteral("nombre"), nombre }, { QStringLiteral("rol"), rol } };
}

void Sistema::cerrarSesion(const QString &nombre)
{
    registrar(QStringLiteral("Cierre de sesión"), nombre, QStringLiteral("Sesión"));
}

// ---------------------------------------------------------------- equipos
Sistema::Equipo *Sistema::equipo(const QString &id)
{
    for (Equipo &e : m_equipos)
        if (e.id == id) return &e;
    return nullptr;
}

const Sistema::Equipo *Sistema::equipo(int inv, const QString &tipo, const QString &) const
{
    for (const Equipo &e : m_equipos)
        if (e.inv == inv && e.tipo == tipo) return &e;
    return nullptr;
}

bool Sistema::estadoReal(const Equipo &e) const
{
    if (e.tipo == QLatin1String("calefaccion")) return m_sim->calefaccion(e.inv);
    if (e.tipo == QLatin1String("ventana")) return m_sim->ventanas(e.inv) > 0;
    if (e.tipo == QLatin1String("malla")) return m_sim->mallas(e.inv);
    return m_sim->bomba(e.inv);
}

void Sistema::enviar(const Equipo &e, bool activar)
{
    if (e.tipo == QLatin1String("calefaccion")) m_sim->setCalefaccion(e.inv, activar);
    else if (e.tipo == QLatin1String("ventana")) m_sim->setVentanas(e.inv, activar ? 100 : 0);
    else if (e.tipo == QLatin1String("malla")) m_sim->setMallas(e.inv, activar);
    else m_sim->setBomba(e.inv, activar);
}

QString Sistema::textoEquipo(const Equipo &e) const
{
    return QStringLiteral("%1 del invernadero %2").arg(e.nombre).arg(e.inv);
}

void Sistema::ordenar(const QString &id, bool activar, const QString &usuario)
{
    Equipo *e = equipo(id);
    if (!e) return;
    e->manual = true;
    e->desde = hora();
    e->objetivo = activar;
    e->pendiente = true;
    e->sinRespuesta = false;
    e->espera = 0;
    enviar(*e, activar);
    QString verbo;
    if (e->tipo == QLatin1String("calefaccion")) verbo = activar ? QStringLiteral("encender") : QStringLiteral("apagar");
    else if (e->tipo == QLatin1String("malla")) verbo = activar ? QStringLiteral("extender") : QStringLiteral("recoger");
    else if (e->tipo == QLatin1String("bomba")) verbo = activar ? QStringLiteral("arrancar") : QStringLiteral("parar");
    else verbo = activar ? QStringLiteral("abrir") : QStringLiteral("cerrar");
    registrar(QStringLiteral("%1 → %2 en manual").arg(textoEquipo(*e), verbo), usuario, QStringLiteral("Acción"), e->inv);
    reconstruir();
}

void Sistema::devolverAutomatico(const QString &id, const QString &usuario)
{
    Equipo *e = equipo(id);
    if (!e) return;
    e->manual = false;
    e->pendiente = false;
    e->sinRespuesta = false;
    e->desde.clear();
    registrar(QStringLiteral("%1 → automático").arg(textoEquipo(*e)), usuario, QStringLiteral("Acción"), e->inv);
    if (m_recordatorio.value(QStringLiteral("equipo")).toString() == id) m_recordatorio.clear();
    controlAutomatico();
    reconstruir();
}

void Sistema::descartarRecordatorio()
{
    m_recordatorio.clear();
    reconstruir();
}

// Confirmación de las órdenes manuales (RF-29): el equipo debe llegar al
// estado pedido; si no responde en 4 s, se marca «Sin respuesta».
void Sistema::comprobarOrdenes()
{
    for (Equipo &e : m_equipos) {
        if (!e.pendiente) continue;
        ++e.espera;
        if (estadoReal(e) == e.objetivo && e.espera >= 1) {
            e.pendiente = false;
        } else if (e.espera >= 4) {
            e.pendiente = false;
            e.sinRespuesta = true;
            registrar(QStringLiteral("%1: la orden no se ha podido confirmar").arg(textoEquipo(e)),
                      QStringLiteral("sistema"), QStringLiteral("Evento"), e.inv);
        }
    }
}

// ---------------------------------------------------------------- control automático
double Sistema::limite(int inv, const QString &id) const
{
    if (inv < 1 || inv > m_limites.size()) return 0;
    for (const QVariant &v : m_limites[inv - 1]) {
        const QVariantMap l = v.toMap();
        if (l.value(QStringLiteral("id")).toString() == id) return l.value(QStringLiteral("valor")).toDouble();
    }
    return 0;
}

void Sistema::controlAutomatico()
{
    for (Equipo &e : m_equipos) {
        if (e.manual) continue;
        const double t = m_sim->temperaturaInterior(e.inv);
        const bool actual = estadoReal(e);
        bool deseado = actual;
        if (e.tipo == QLatin1String("calefaccion")) {
            const double c = limite(e.inv, QStringLiteral("calef"));
            if (t < c) deseado = true;
            else if (t > c + 2) deseado = false;
        } else if (e.tipo == QLatin1String("ventana")) {
            const double v = limite(e.inv, QStringLiteral("vent"));
            if (t > v) deseado = true;
            else if (t < v - 2) deseado = false;
        } else if (e.tipo == QLatin1String("malla")) {
            const double m = limite(e.inv, QStringLiteral("mallas"));
            if (m_sim->radiacion() > m) deseado = true;
            else if (m_sim->radiacion() < m - 100) deseado = false;
        } else {
            deseado = std::any_of(m_riegos.cbegin(), m_riegos.cend(), [&e](const Riego &r) { return r.inv == e.inv; });
            if (deseado && m_sim->bombaAveriada(e.inv)) deseado = false;
        }
        e.objetivo = deseado;
        if (deseado != actual) {
            enviar(e, deseado);
            if (e.tipo != QLatin1String("bomba")) {
                QString estado;
                if (e.tipo == QLatin1String("calefaccion")) estado = deseado ? QStringLiteral("encendida") : QStringLiteral("apagada");
                else if (e.tipo == QLatin1String("ventana")) estado = deseado ? QStringLiteral("abiertas") : QStringLiteral("cerradas");
                else estado = deseado ? QStringLiteral("extendidas") : QStringLiteral("recogidas");
                registrar(QStringLiteral("%1 %2 (automático)").arg(textoEquipo(e), estado),
                          QStringLiteral("sistema"), QStringLiteral("Notificación"), e.inv);
            }
        }
    }
}

// ---------------------------------------------------------------- riego
QDateTime Sistema::proximoRiego(const Programa &p) const
{
    if (p.estado != QLatin1String("Activo")) return {};
    const QTime h = QTime::fromString(p.horas, QStringLiteral("hh:mm"));
    if (!h.isValid()) return {};
    const QDateTime ahora = m_sim->hora();
    for (int d = 0; d < 3; ++d) {
        const QDateTime candidato(ahora.date().addDays(d), h);
        if (candidato <= ahora) continue;
        if (p.dias == QLatin1String("Cada 2 días") && candidato.date().dayOfYear() % 2 != 0) continue;
        return candidato;
    }
    return {};
}

void Sistema::ejecutarRiego()
{
    const QDateTime ahora = m_sim->hora();

    // Riegos que terminan
    for (int i = m_riegos.size() - 1; i >= 0; --i) {
        if (m_riegos[i].fin > ahora) continue;
        const Riego r = m_riegos.takeAt(i);
        registrar(QStringLiteral("Riego del sector %1 (invernadero %2) terminado").arg(r.sector).arg(r.inv),
                  QStringLiteral("sistema"), QStringLiteral("Notificación"), r.inv);
    }

    // Riegos que empiezan
    const QString hm = hhmm(ahora);
    for (const Programa &p : std::as_const(m_programas)) {
        if (p.estado != QLatin1String("Activo") || p.horas != hm) continue;
        if (p.dias == QLatin1String("Cada 2 días") && ahora.date().dayOfYear() % 2 != 0) continue;
        const QString sector = QStringLiteral("sector %1 (invernadero %2)").arg(p.sector).arg(p.inv);
        QString motivo;
        const double hum = m_sim->humedadSuelo(p.inv, p.sector);
        if (!m_sim->aguaDisponible()) motivo = QStringLiteral("no hay agua");
        else if (m_sim->bombaAveriada(p.inv)) motivo = QStringLiteral("la bomba %1 está averiada").arg(p.inv);
        else if (p.condicion && qIsNaN(hum)) motivo = QStringLiteral("el sensor de humedad no envía datos");
        if (!motivo.isEmpty()) {
            registrar(QStringLiteral("Riego del %1 no realizado: %2").arg(sector, motivo),
                      QStringLiteral("sistema"), QStringLiteral("Evento"), p.inv);
            continue;
        }
        if (p.condicion && hum >= p.umbral) {
            registrar(QStringLiteral("Riego del %1 no necesario: humedad %2 % ≥ %3 %").arg(sector, num(hum, 0)).arg(p.umbral),
                      QStringLiteral("sistema"), QStringLiteral("Notificación"), p.inv);
            continue;
        }
        m_riegos.append(Riego{ p.inv, p.sector, ahora.addSecs(60 * p.duracion) });
        registrar(QStringLiteral("Riego del %1 iniciado (%2 min)").arg(sector).arg(p.duracion),
                  QStringLiteral("sistema"), QStringLiteral("Notificación"), p.inv);
    }

    // Válvulas: abiertas si su sector se está regando o si la bomba está en
    // marcha en manual (riego manual de todo el invernadero)
    for (int inv = 1; inv <= Simulador::NumInvernaderos; ++inv) {
        const Equipo *b = equipo(inv, QStringLiteral("bomba"));
        const bool manualTodo = b && b->manual && b->objetivo;
        for (const QString &s : m_sim->sectores(inv)) {
            const bool regando = std::any_of(m_riegos.cbegin(), m_riegos.cend(),
                                             [inv, &s](const Riego &r) { return r.inv == inv && r.sector == s; });
            m_sim->setValvula(inv, s, regando || manualTodo);
        }
    }
}

void Sistema::guardarPrograma(int inv, const QString &sector, const QVariantMap &cambios, const QString &usuario)
{
    for (Programa &p : m_programas) {
        if (p.inv != inv || p.sector != sector) continue;
        if (cambios.contains(QStringLiteral("duracion"))) p.duracion = cambios.value(QStringLiteral("duracion")).toInt();
        if (cambios.contains(QStringLiteral("horas"))) p.horas = cambios.value(QStringLiteral("horas")).toString();
        if (cambios.contains(QStringLiteral("dias"))) p.dias = cambios.value(QStringLiteral("dias")).toString();
        if (cambios.contains(QStringLiteral("condicion"))) p.condicion = cambios.value(QStringLiteral("condicion")).toBool();
        if (cambios.contains(QStringLiteral("umbral"))) p.umbral = cambios.value(QStringLiteral("umbral")).toInt();
        if (cambios.contains(QStringLiteral("estado"))) {
            p.estado = cambios.value(QStringLiteral("estado")).toString();
            if (p.estado != QLatin1String("Activo"))
                m_riegos.erase(std::remove_if(m_riegos.begin(), m_riegos.end(),
                                              [&p](const Riego &r) { return r.inv == p.inv && r.sector == p.sector; }),
                               m_riegos.end());
        }
    }
    registrar(QStringLiteral("Programa del sector %1 (invernadero %2) modificado").arg(sector).arg(inv),
              usuario, QStringLiteral("Acción"), inv);
    reconstruir();
}

// ---------------------------------------------------------------- límites
QVariantList Sistema::limitesCultivo(const QString &cultivo) const
{
    const bool tomate = cultivo == QLatin1String("Tomate");
    auto l = [](const QString &id, const QString &nombre, const QString &unidad, double valor, int dec,
                double min, double max, const QString &efecto) {
        return QVariantMap{ { QStringLiteral("id"), id }, { QStringLiteral("nombre"), nombre },
                            { QStringLiteral("unidad"), unidad }, { QStringLiteral("valor"), valor },
                            { QStringLiteral("dec"), dec }, { QStringLiteral("min"), min },
                            { QStringLiteral("max"), max }, { QStringLiteral("efecto"), efecto } };
    };
    return {
        l(QStringLiteral("helada"), QStringLiteral("Límite de helada (alarma crítica)"), QStringLiteral("°C"), 3.0, 1, 2, 5,
          QStringLiteral("La alarma de helada saltará por debajo de")),
        l(QStringLiteral("tmax"), QStringLiteral("Temperatura máxima (alarma alta)"), QStringLiteral("°C"), tomate ? 30.0 : 32.0, 1,
          tomate ? 28 : 30, tomate ? 32 : 34, QStringLiteral("La alarma de calor saltará por encima de")),
        l(QStringLiteral("hsuelo"), QStringLiteral("Humedad del suelo mínima"), QStringLiteral("%"), tomate ? 30 : 28, 0, 25, 35,
          QStringLiteral("Los sectores se marcarán «por regar» por debajo de")),
        l(QStringLiteral("calef"), QStringLiteral("Encender calefacción por debajo de"), QStringLiteral("°C"), 5.0, 1, 4, 8,
          QStringLiteral("La calefacción automática se encenderá por debajo de")),
        l(QStringLiteral("vent"), QStringLiteral("Abrir ventanas por encima de"), QStringLiteral("°C"), 26.0, 1, 24, 28,
          QStringLiteral("Las ventanas automáticas se abrirán por encima de")),
        l(QStringLiteral("mallas"), QStringLiteral("Extender mallas por encima de"), QStringLiteral("W/m²"), 700, 0, 600, 800,
          QStringLiteral("Las mallas se extenderán con una radiación mayor de"))
    };
}

void Sistema::guardarLimites(int inv, const QVariantMap &valores, const QString &usuario)
{
    if (inv < 1 || inv > m_limites.size()) return;
    QVariantList lista = m_limites[inv - 1];
    QStringList cambios;
    for (QVariant &v : lista) {
        QVariantMap l = v.toMap();
        const QString id = l.value(QStringLiteral("id")).toString();
        if (!valores.contains(id)) continue;
        const double nuevo = valores.value(id).toDouble();
        if (!qFuzzyCompare(nuevo + 1, l.value(QStringLiteral("valor")).toDouble() + 1))
            cambios << QStringLiteral("%1 %2 → %3").arg(l.value(QStringLiteral("nombre")).toString().toLower(),
                                                         num(l.value(QStringLiteral("valor")).toDouble(), l.value(QStringLiteral("dec")).toInt()),
                                                         num(nuevo, l.value(QStringLiteral("dec")).toInt()));
        l.insert(QStringLiteral("valor"), nuevo);
        v = l;
    }
    m_limites[inv - 1] = lista;
    registrar(QStringLiteral("Límites del invernadero %1 modificados%2").arg(inv)
                  .arg(cambios.isEmpty() ? QString() : QStringLiteral(": ") + cambios.join(QStringLiteral("; "))),
              usuario, QStringLiteral("Acción"), inv);
    controlAutomatico();
    reconstruir();
}

// ---------------------------------------------------------------- alarmas
// Ciclo de vida (Entrega 3, §5.4):
//   activa (sin reconocer) --reconocer--> reconocida --causa resuelta--> cerrada
//   activa --causa resuelta--> resuelta (sin reconocer) --reconocer--> cerrada
// La causa se da por resuelta cuando la condición «bien» se mantiene unos
// minutos seguidos (histéresis), para que no salte y se cierre sin parar.
void Sistema::condicionAlarma(const QString &id, bool hay, bool bien, int minutosHisteresis, const Alarma &plantilla)
{
    int i = 0;
    while (i < m_alarmas.size() && m_alarmas[i].id != id) ++i;
    const bool existe = i < m_alarmas.size();

    if (hay) {
        if (!existe) {
            Alarma a = plantilla;
            a.id = id;
            a.desde = m_sim->hora();
            a.estado = QStringLiteral("activa");
            m_alarmas.append(a);
            registrar(QStringLiteral("%1 · %2 · %3").arg(a.que, a.origen, a.valor),
                      QStringLiteral("sistema"), QStringLiteral("Alarma"), a.inv);
        } else {
            Alarma &a = m_alarmas[i];
            a.valor = plantilla.valor;
            a.minutosBien = 0;
            if (a.estado == QLatin1String("resuelta")) a.estado = QStringLiteral("activa");
        }
        return;
    }
    if (!existe) return;
    Alarma &a = m_alarmas[i];
    a.valor = plantilla.valor;
    if (!bien) { a.minutosBien = 0; return; }
    if (++a.minutosBien < minutosHisteresis) return;

    if (a.estado == QLatin1String("activa")) {
        a.estado = QStringLiteral("resuelta");
        registrar(QStringLiteral("%1 · %2: causa resuelta, pendiente de reconocer").arg(a.que, a.origen),
                  QStringLiteral("sistema"), QStringLiteral("Evento"), a.inv);
        recordar(a.inv, a.que);
    } else if (a.estado == QLatin1String("reconocida")) {
        cerrarAlarma(i, QStringLiteral("causa resuelta"));
    }
}

void Sistema::cerrarAlarma(int indice, const QString &motivo)
{
    const Alarma a = m_alarmas.takeAt(indice);
    registrar(QStringLiteral("%1 · %2: alarma cerrada (%3)").arg(a.que, a.origen, motivo),
              QStringLiteral("sistema"), QStringLiteral("Evento"), a.inv);
    if (motivo == QLatin1String("causa resuelta")) recordar(a.inv, a.que);
}

// RF-30: al resolverse una alarma, recordar los equipos que siguen en manual
void Sistema::recordar(int inv, const QString &que)
{
    if (inv < 1) return;
    for (const Equipo &e : std::as_const(m_equipos)) {
        if (e.inv != inv || !e.manual) continue;
        m_recordatorio = {
            { QStringLiteral("inv"), inv },
            { QStringLiteral("equipo"), e.id },
            { QStringLiteral("texto"), QStringLiteral("ⓘ %1 sigue en MANUAL.\n%2 ya ha pasado: ¿lo devuelve a automático?")
                                           .arg(textoEquipo(e), que == QLatin1String("Helada") ? QStringLiteral("La helada") : QStringLiteral("La alarma")) }
        };
        return;
    }
}

void Sistema::revisarAlarmas()
{
    for (int inv = 1; inv <= Simulador::NumInvernaderos; ++inv) {
        const double t = m_sim->temperaturaInterior(inv);
        const QString invTxt = QStringLiteral("Inv. %1").arg(inv);

        // Helada (crítica)
        const double lh = limite(inv, QStringLiteral("helada"));
        Alarma h;
        h.tipo = QStringLiteral("helada"); h.prioridad = QStringLiteral("critica"); h.que = QStringLiteral("Helada");
        h.inv = inv; h.origen = invTxt + QStringLiteral(" · interior"); h.sensor = QStringLiteral("Sensor de temperatura");
        h.valor = QStringLiteral("%1 °C (lím. %2)").arg(num(t, 1), num(lh, 1));
        condicionAlarma(QStringLiteral("helada-%1").arg(inv), t < lh, t >= lh + 1, 5, h);

        // Sugerencia: se acerca a la helada (antes de que salte la alarma)
        if (t >= lh && t < lh + 1.5 && tendencia(inv) < -0.3) {
            const QDateTime ultima = m_ultimaSugerencia.value(inv);
            if (!ultima.isValid() || ultima.secsTo(m_sim->hora()) > 2 * 3600) {
                m_ultimaSugerencia.insert(inv, m_sim->hora());
                registrar(QStringLiteral("La temperatura del invernadero %1 se acerca al límite de helada (%2 °C)").arg(inv).arg(num(t, 1)),
                          QStringLiteral("sistema"), QStringLiteral("Sugerencia"), inv);
            }
        }

        // Calor (alta)
        const double lt = limite(inv, QStringLiteral("tmax"));
        Alarma c = h;
        c.tipo = QStringLiteral("calor"); c.prioridad = QStringLiteral("alta"); c.que = QStringLiteral("Temperatura alta");
        c.valor = QStringLiteral("%1 °C (lím. %2)").arg(num(t, 1), num(lt, 1));
        condicionAlarma(QStringLiteral("calor-%1").arg(inv), t > lt, t <= lt - 1, 5, c);

        // Sensor de humedad del suelo sin datos (media)
        for (const QString &s : m_sim->sectores(inv)) {
            const QString clave = QStringLiteral("%1:%2").arg(inv).arg(s);
            const double hum = m_sim->humedadSuelo(inv, s);
            if (!qIsNaN(hum)) m_ultimoSuelo.insert(clave, hum);
            Alarma a;
            a.tipo = QStringLiteral("sensor"); a.prioridad = QStringLiteral("media"); a.que = QStringLiteral("Sensor sin datos");
            a.inv = inv; a.sector = s; a.origen = invTxt + QStringLiteral(" · sector ") + s;
            a.sensor = QStringLiteral("Sensor de humedad del suelo");
            a.valor = m_ultimoSuelo.contains(clave) ? QStringLiteral("último %1 %").arg(num(m_ultimoSuelo.value(clave), 0)) : QStringLiteral("sin lecturas");
            condicionAlarma(QStringLiteral("sensor-%1-%2").arg(inv).arg(s), qIsNaN(hum), !qIsNaN(hum), 1, a);
        }

        // Bomba averiada (alta): señal de fallo del variador
        Alarma b;
        b.tipo = QStringLiteral("bomba"); b.prioridad = QStringLiteral("alta"); b.que = QStringLiteral("Bomba averiada");
        b.inv = inv; b.origen = invTxt + QStringLiteral(" · cabezal de riego"); b.sensor = QStringLiteral("Variador de la bomba %1").arg(inv);
        b.valor = QStringLiteral("fallo del variador");
        condicionAlarma(QStringLiteral("bomba-%1").arg(inv), m_sim->bombaAveriada(inv), !m_sim->bombaAveriada(inv), 1, b);
    }

    // Corte de agua (alta): afecta a toda la instalación
    Alarma w;
    w.tipo = QStringLiteral("agua"); w.prioridad = QStringLiteral("alta"); w.que = QStringLiteral("Corte de agua");
    w.inv = 0; w.origen = QStringLiteral("Instalación · acometida"); w.sensor = QStringLiteral("Presostato de la red de riego");
    w.valor = QStringLiteral("sin presión");
    condicionAlarma(QStringLiteral("agua"), !m_sim->aguaDisponible(), m_sim->aguaDisponible(), 1, w);
}

void Sistema::reconocer(const QString &id, const QString &usuario)
{
    for (int i = 0; i < m_alarmas.size(); ++i) {
        Alarma &a = m_alarmas[i];
        if (a.id != id) continue;
        registrar(QStringLiteral("%1 · %2: reconocida").arg(a.que, a.origen), usuario, QStringLiteral("Reconocimiento"), a.inv);
        if (a.estado == QLatin1String("resuelta")) {
            cerrarAlarma(i, QStringLiteral("reconocida tras resolverse"));
        } else {
            a.estado = QStringLiteral("reconocida");
            a.reconocidaPor = usuario;
            a.horaReconocida = hora();
        }
        break;
    }
    reconstruir();
}

QVariantMap Sistema::alarma(const QString &id) const
{
    for (const QVariant &v : m_vAlarmas)
        if (v.toMap().value(QStringLiteral("id")).toString() == id) return v.toMap();
    return {};
}

// ---------------------------------------------------------------- histórico
void Sistema::cargarHistorico()
{
    QFile f(m_ficheroHistorico);
    if (!f.open(QIODevice::ReadOnly | QIODevice::Text)) return;
    while (!f.atEnd()) {
        const QJsonObject o = QJsonDocument::fromJson(f.readLine()).object();
        if (o.isEmpty()) continue;
        Evento e;
        e.t = QDateTime::fromString(o.value(QStringLiteral("t")).toString(), Qt::ISODate);
        e.tipo = o.value(QStringLiteral("tipo")).toString();
        e.texto = o.value(QStringLiteral("texto")).toString();
        e.usuario = o.value(QStringLiteral("usuario")).toString();
        e.inv = o.value(QStringLiteral("inv")).toInt();
        e.anterior = true;
        m_eventos.append(e);
        if (m_eventos.size() > MaxEventosMemoria) m_eventos.removeFirst();
    }
}

void Sistema::anadirEvento(const Evento &e, bool guardar)
{
    m_eventos.append(e);
    if (m_eventos.size() > MaxEventosMemoria) m_eventos.removeFirst();
    if (guardar) {
        QFile f(m_ficheroHistorico);
        if (f.open(QIODevice::Append | QIODevice::Text)) {
            const QJsonObject o{
                { QStringLiteral("t"), e.t.toString(Qt::ISODate) },
                { QStringLiteral("registrado"), QDateTime::currentDateTime().toString(Qt::ISODate) },
                { QStringLiteral("tipo"), e.tipo },
                { QStringLiteral("texto"), e.texto },
                { QStringLiteral("usuario"), e.usuario },
                { QStringLiteral("inv"), e.inv }
            };
            f.write(QJsonDocument(o).toJson(QJsonDocument::Compact) + '\n');
        }
    }
    emit historicoCambiado();
}

void Sistema::registrar(const QString &texto, const QString &usuario, const QString &tipo, int inv)
{
    if (m_calentando) return;   // las horas simuladas antes del arranque no se registran
    anadirEvento({ m_sim->hora(), tipo, texto, usuario, inv });
}

QVariantList Sistema::historico() const
{
    QVariantList l;
    const QDate hoy = m_sim->hora().date();
    for (int i = m_eventos.size() - 1; i >= 0; --i) {
        const Evento &e = m_eventos[i];
        QString h;
        if (e.anterior) h = e.t.toString(QStringLiteral("dd/MM hh:mm"));
        else if (e.t.date() == hoy) h = hhmm(e.t);
        else h = QStringLiteral("ayer ") + hhmm(e.t);
        l.append(QVariantMap{
            { QStringLiteral("hora"), h }, { QStringLiteral("tipo"), e.tipo },
            { QStringLiteral("texto"), e.texto }, { QStringLiteral("usuario"), e.usuario },
            { QStringLiteral("inv"), e.inv }, { QStringLiteral("anterior"), e.anterior }
        });
    }
    return l;
}

// ---------------------------------------------------------------- tendencias
double Sistema::tendencia(int inv) const
{
    // Variación de la temperatura interior en °C/h (últimos 30 min)
    if (m_muestras.size() < 31) return 0;
    const Muestra &a = m_muestras[m_muestras.size() - 31];
    const Muestra &b = m_muestras.last();
    const double ta = inv == 1 ? a.t1 : inv == 2 ? a.t2 : a.t3;
    const double tb = inv == 1 ? b.t1 : inv == 2 ? b.t2 : b.t3;
    return (tb - ta) * 2;
}

QVariantList Sistema::serie(const QString &magnitud, int inv, int minutos) const
{
    QVariantList l;
    if (m_muestras.isEmpty()) return l;
    const QDateTime desde = m_sim->hora().addSecs(-60LL * minutos);
    const int paso = qMax(1, minutos / 240);   // como mucho unos 240 puntos
    const bool hum = magnitud == QLatin1String("humedad");
    for (int i = 0; i < m_muestras.size(); i += 1) {
        const Muestra &m = m_muestras[i];
        if (m.t < desde) continue;
        if ((m_muestras.size() - 1 - i) % paso != 0) continue;
        double v;
        if (inv == 0) v = hum ? m.hrExt : m.tExt;
        else if (inv == 1) v = hum ? m.h1 : m.t1;
        else if (inv == 2) v = hum ? m.h2 : m.t2;
        else v = hum ? m.h3 : m.t3;
        l.append(QVariantMap{ { QStringLiteral("t"), m.t.toMSecsSinceEpoch() }, { QStringLiteral("v"), v } });
    }
    return l;
}

QVariantList Sistema::eventos(int minutos) const
{
    QVariantList l;
    const QDateTime desde = m_sim->hora().addSecs(-60LL * minutos);
    for (const Evento &e : m_eventos) {
        if (e.anterior || e.t < desde) continue;
        QString clase;
        if (e.tipo == QLatin1String("Alarma")) clase = QStringLiteral("alarma");
        else if (e.tipo == QLatin1String("Acción") && e.inv > 0) clase = QStringLiteral("accion");
        else continue;
        l.append(QVariantMap{ { QStringLiteral("t"), e.t.toMSecsSinceEpoch() }, { QStringLiteral("clase"), clase },
                              { QStringLiteral("hora"), hhmm(e.t) }, { QStringLiteral("texto"), e.texto },
                              { QStringLiteral("usuario"), e.usuario }, { QStringLiteral("inv"), e.inv } });
    }
    return l;
}

QString Sistema::exportarCsv(const QString &magnitud, int minutos) const
{
    QString dir = QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation);
    if (dir.isEmpty()) dir = QDir::homePath();
    const bool hum = magnitud == QLatin1String("humedad");
    const QString ruta = QDir(dir).filePath(QStringLiteral("invernaderos_%1_%2.csv")
                                                .arg(hum ? QStringLiteral("humedad") : QStringLiteral("temperatura"),
                                                     m_sim->hora().toString(QStringLiteral("yyyy-MM-dd_hhmm"))));
    QFile f(ruta);
    if (!f.open(QIODevice::WriteOnly | QIODevice::Text)) return {};
    QTextStream s(&f);
    const QString u = hum ? QStringLiteral("%") : QStringLiteral("°C");
    s << "fecha_hora;inv1 (" << u << ");inv2 (" << u << ");inv3 (" << u << ");exterior (" << u << ")\n";
    const QDateTime desde = m_sim->hora().addSecs(-60LL * minutos);
    for (const Muestra &m : m_muestras) {
        if (m.t < desde) continue;
        const double v[4] = { hum ? m.h1 : m.t1, hum ? m.h2 : m.t2, hum ? m.h3 : m.t3, hum ? m.hrExt : m.tExt };
        s << m.t.toString(QStringLiteral("yyyy-MM-dd hh:mm"));
        for (double x : v) s << ';' << QString::number(x, 'f', 1).replace(QLatin1Char('.'), QLatin1Char(','));
        s << '\n';
    }
    return ruta;
}

// ---------------------------------------------------------------- facilitador
void Sistema::provocarFallo(const QString &tipo, int inv, const QString &sector)
{
    m_sim->provocarFallo(tipo, inv, sector);
    QString t;
    if (tipo == QLatin1String("helada")) t = QStringLiteral("Helada (la temperatura exterior baja unos 10 °C)");
    else if (tipo == QLatin1String("bomba")) t = QStringLiteral("Bomba %1 averiada").arg(inv);
    else if (tipo == QLatin1String("sensor")) t = QStringLiteral("Sensor de humedad del sector %1 (invernadero %2) sin datos").arg(sector).arg(inv);
    else t = QStringLiteral("Corte de agua");
    anadirEvento({ m_sim->hora(), QStringLiteral("Simulador"), QStringLiteral("Fallo provocado: ") + t, QStringLiteral("facilitador"), inv });
    reconstruir();
}

void Sistema::quitarFallo(const QString &tipo, int inv, const QString &sector)
{
    m_sim->quitarFallo(tipo, inv, sector);
    QString t = tipo;
    if (tipo == QLatin1String("bomba")) t = QStringLiteral("bomba %1").arg(inv);
    else if (tipo == QLatin1String("sensor")) t = QStringLiteral("sensor del sector %1 (invernadero %2)").arg(sector).arg(inv);
    else if (tipo == QLatin1String("agua")) t = QStringLiteral("corte de agua");
    anadirEvento({ m_sim->hora(), QStringLiteral("Simulador"), QStringLiteral("Fallo retirado: ") + t, QStringLiteral("facilitador"), inv });
    reconstruir();
}

void Sistema::quitarFallos()
{
    m_sim->quitarFallos();
    anadirEvento({ m_sim->hora(), QStringLiteral("Simulador"), QStringLiteral("Fallos retirados"), QStringLiteral("facilitador"), 0 });
    reconstruir();
}

// ---------------------------------------------------------------- ciclo
void Sistema::alMinuto()
{
    const QDateTime t = m_sim->hora();
    m_muestras.append(Muestra{ t, m_sim->temperaturaExterior(), m_sim->humedadExterior(),
                        m_sim->temperaturaInterior(1), m_sim->temperaturaInterior(2), m_sim->temperaturaInterior(3),
                        m_sim->humedadInterior(1), m_sim->humedadInterior(2), m_sim->humedadInterior(3) });
    if (m_muestras.size() > MinutosMuestras) m_muestras.removeFirst();

    ejecutarRiego();
    controlAutomatico();
    revisarAlarmas();
}

void Sistema::alActualizar()
{
    comprobarOrdenes();
    reconstruir();
}

// Convierte el estado interno en las listas que lee la interfaz
void Sistema::reconstruir()
{
    const QDateTime ahora = m_sim->hora();

    QVariantList vEquipos, vAlarmas, vInvernaderos, vProgramas, vLimites;

    // Equipos
    for (const Equipo &e : std::as_const(m_equipos)) {
        QString orden;
        if (e.pendiente) orden = QStringLiteral("Orden enviada…");
        else if (e.sinRespuesta && e.manual && estadoReal(e) != e.objetivo) orden = QStringLiteral("Sin respuesta");
        vEquipos.append(QVariantMap{
            { QStringLiteral("id"), e.id }, { QStringLiteral("inv"), e.inv }, { QStringLiteral("nombre"), e.nombre },
            { QStringLiteral("tipo"), e.tipo }, { QStringLiteral("activo"), estadoReal(e) },
            { QStringLiteral("manual"), e.manual }, { QStringLiteral("desde"), e.desde },
            { QStringLiteral("orden"), e.pendiente ? orden : QString() },
            { QStringLiteral("aviso"), e.pendiente ? QString() : orden },
            { QStringLiteral("averiado"), e.tipo == QLatin1String("bomba") && m_sim->bombaAveriada(e.inv) }
        });
    }

    // Alarmas: primero las no reconocidas; después prioridad y hora (Entrega 3, §5.5)
    QVector<Alarma> orden = m_alarmas;
    std::stable_sort(orden.begin(), orden.end(), [](const Alarma &a, const Alarma &b) {
        const bool sa = a.estado != QLatin1String("reconocida"), sb = b.estado != QLatin1String("reconocida");
        if (sa != sb) return sa;
        if (rango(a.prioridad) != rango(b.prioridad)) return rango(a.prioridad) < rango(b.prioridad);
        return a.desde < b.desde;
    });
    for (const Alarma &a : std::as_const(orden)) {
        const bool sinReconocer = a.estado != QLatin1String("reconocida");
        QString estado;
        if (a.estado == QLatin1String("activa")) estado = QStringLiteral("Sin reconocer");
        else if (a.estado == QLatin1String("resuelta")) estado = QStringLiteral("Resuelta · sin reconocer");
        else estado = QStringLiteral("Reconocida · %1 %2").arg(a.reconocidaPor, a.horaReconocida);

        // Paso 2 de «Qué hacer ahora» y posible causa, según el tipo
        QVariantMap paso;
        QString causa, cierre;
        const QString n = QString::number(a.inv);
        if (a.tipo == QLatin1String("helada") || a.tipo == QLatin1String("calor")) {
            const bool helada = a.tipo == QLatin1String("helada");
            const Equipo *e = equipo(a.inv, helada ? QStringLiteral("calefaccion") : QStringLiteral("ventana"));
            const bool hecho = e && estadoReal(*e);
            paso = {
                { QStringLiteral("titulo"), helada ? QStringLiteral("Encender la calefacción") : QStringLiteral("Abrir las ventanas") },
                { QStringLiteral("ayuda"), hecho ? (helada ? QStringLiteral("Encendida. La temperatura empezará a subir.") : QStringLiteral("Abiertas. La temperatura empezará a bajar."))
                                                 : (e && e->manual ? QStringLiteral("Está %1 en manual: causa probable.").arg(helada ? QStringLiteral("apagada") : QStringLiteral("cerrada"))
                                                                   : QStringLiteral("El automático no la ha activado todavía.")) },
                { QStringLiteral("hecho"), hecho },
                { QStringLiteral("boton"), helada ? QStringLiteral("Encender calefacción") : QStringLiteral("Abrir ventanas") },
                { QStringLiteral("equipo"), e ? e->id : QString() },
                { QStringLiteral("activar"), true }
            };
            if (e && e->manual && !estadoReal(*e))
                causa = QStringLiteral("%1 del invernadero %2: %3 en MANUAL desde %4")
                            .arg(e->nombre, n, helada ? QStringLiteral("APAGADA") : QStringLiteral("CERRADAS"), e->desde);
            const double l = limite(a.inv, helada ? QStringLiteral("helada") : QStringLiteral("tmax"));
            cierre = helada ? QStringLiteral("Se cierra sola al superar %1 °C (5 min).").arg(num(l + 1, 1))
                            : QStringLiteral("Se cierra sola al bajar de %1 °C (5 min).").arg(num(l - 1, 1));
        } else if (a.tipo == QLatin1String("sensor")) {
            paso = {
                { QStringLiteral("titulo"), QStringLiteral("Revisar el sensor del sector %1").arg(a.sector) },
                { QStringLiteral("ayuda"), QStringLiteral("Compruebe el cable y la sonda. Sin datos no se hacen sus riegos con condición.") },
                { QStringLiteral("hecho"), false }, { QStringLiteral("boton"), QStringLiteral("Ver riego") },
                { QStringLiteral("destino"), QStringLiteral("riego") }
            };
            cierre = QStringLiteral("Se cierra sola al volver los datos.");
        } else if (a.tipo == QLatin1String("bomba")) {
            paso = {
                { QStringLiteral("titulo"), QStringLiteral("Avisar a mantenimiento") },
                { QStringLiteral("ayuda"), QStringLiteral("No arranca (fallo del variador). Sin ella no se riega el invernadero %1.").arg(n) },
                { QStringLiteral("hecho"), false }, { QStringLiteral("boton"), QStringLiteral("Ver riego") },
                { QStringLiteral("destino"), QStringLiteral("riego") }
            };
            cierre = QStringLiteral("Se cierra sola al repararse la bomba.");
        } else {
            paso = {
                { QStringLiteral("titulo"), QStringLiteral("Comprobar el suministro de agua") },
                { QStringLiteral("ayuda"), QStringLiteral("Sin presión en la red: no se hará ningún riego programado.") },
                { QStringLiteral("hecho"), false }, { QStringLiteral("boton"), QStringLiteral("Ver riego") },
                { QStringLiteral("destino"), QStringLiteral("riego") }
            };
            cierre = QStringLiteral("Se cierra sola al volver el agua.");
        }

        vAlarmas.append(QVariantMap{
            { QStringLiteral("id"), a.id }, { QStringLiteral("tipo"), a.tipo }, { QStringLiteral("prioridad"), a.prioridad },
            { QStringLiteral("etiqueta"), etiquetaPrioridad(a.prioridad) }, { QStringLiteral("que"), a.que },
            { QStringLiteral("inv"), a.inv }, { QStringLiteral("sector"), a.sector },
            { QStringLiteral("titulo"), a.inv > 0 ? QStringLiteral("%1 · Invernadero %2").arg(a.que.toUpper(), n) : a.que.toUpper() },
            { QStringLiteral("origen"), a.origen }, { QStringLiteral("sensor"), a.sensor },
            { QStringLiteral("origenLargo"), a.inv > 0 ? QStringLiteral("%1 · Invernadero %2 (%3)").arg(a.sensor, n, cultivo(a.inv).toLower()) : a.sensor },
            { QStringLiteral("valor"), a.valor }, { QStringLiteral("desde"), hhmm(a.desde) },
            { QStringLiteral("estado"), a.estado }, { QStringLiteral("textoEstado"), estado },
            { QStringLiteral("sinReconocer"), sinReconocer },
            { QStringLiteral("reconocidaPor"), a.reconocidaPor }, { QStringLiteral("horaReconocida"), a.horaReconocida },
            { QStringLiteral("causa"), causa }, { QStringLiteral("paso"), paso }, { QStringLiteral("cierre"), cierre }
        });
    }

    // Invernaderos
    for (int inv = 1; inv <= Simulador::NumInvernaderos; ++inv) {
        QVariantList sectores;
        for (const QString &s : m_sim->sectores(inv)) {
            const double hum = m_sim->humedadSuelo(inv, s);
            const QString clave = QStringLiteral("%1:%2").arg(inv).arg(s);
            QString sinDatosDesde;
            for (const Alarma &a : std::as_const(m_alarmas))
                if (a.tipo == QLatin1String("sensor") && a.inv == inv && a.sector == s) sinDatosDesde = hhmm(a.desde);
            const bool regando = std::any_of(m_riegos.cbegin(), m_riegos.cend(),
                                             [inv, &s](const Riego &r) { return r.inv == inv && r.sector == s; });
            sectores.append(QVariantMap{
                { QStringLiteral("sector"), s }, { QStringLiteral("hum"), qIsNaN(hum) ? -1.0 : hum },
                { QStringLiteral("ultimo"), m_ultimoSuelo.value(clave, -1.0) },
                { QStringLiteral("sinDatosDesde"), qIsNaN(hum) ? (sinDatosDesde.isEmpty() ? hora() : sinDatosDesde) : QString() },
                { QStringLiteral("regando"), regando }, { QStringLiteral("valvula"), m_sim->valvula(inv, s) }
            });
        }
        // Alarma más importante del invernadero (ya están ordenadas)
        QVariantMap principal;
        int medias = 0, total = 0;
        for (const QVariant &v : std::as_const(vAlarmas)) {
            const QVariantMap a = v.toMap();
            const int ai = a.value(QStringLiteral("inv")).toInt();
            if (ai != inv && !(ai == 0 && a.value(QStringLiteral("tipo")).toString() == QLatin1String("agua"))) continue;
            ++total;
            if (a.value(QStringLiteral("prioridad")).toString() == QLatin1String("media")) ++medias;
            if (principal.isEmpty() || rango(a.value(QStringLiteral("prioridad")).toString()) < rango(principal.value(QStringLiteral("prioridad")).toString()))
                principal = a;
        }
        const double t = m_sim->temperaturaInterior(inv);
        vInvernaderos.append(QVariantMap{
            { QStringLiteral("id"), inv }, { QStringLiteral("nombre"), QStringLiteral("Invernadero %1").arg(inv) },
            { QStringLiteral("cultivo"), cultivo(inv) },
            { QStringLiteral("temp"), t }, { QStringLiteral("hr"), qRound(m_sim->humedadInterior(inv)) },
            { QStringLiteral("tendencia"), tendencia(inv) }, { QStringLiteral("radiacion"), m_sim->radiacion() },
            { QStringLiteral("sectores"), sectores }, { QStringLiteral("alarma"), principal },
            { QStringLiteral("numAlarmas"), total }, { QStringLiteral("numMedias"), medias },
            { QStringLiteral("limiteHelada"), limite(inv, QStringLiteral("helada")) },
            { QStringLiteral("limiteMax"), limite(inv, QStringLiteral("tmax")) },
            { QStringLiteral("limiteSuelo"), limite(inv, QStringLiteral("hsuelo")) }
        });
    }

    // Programas de riego
    for (const Programa &p : std::as_const(m_programas)) {
        const double hum = m_sim->humedadSuelo(p.inv, p.sector);
        const QString clave = QStringLiteral("%1:%2").arg(p.inv).arg(p.sector);
        QString sinDatosDesde;
        for (const Alarma &a : std::as_const(m_alarmas))
            if (a.tipo == QLatin1String("sensor") && a.inv == p.inv && a.sector == p.sector) sinDatosDesde = hhmm(a.desde);
        QString proximo = QStringLiteral("—");
        const QDateTime px = proximoRiego(p);
        if (px.isValid()) proximo = (px.date() == ahora.date() ? QStringLiteral("Hoy ") : QStringLiteral("Mañana ")) + hhmm(px);
        int restante = 0;
        for (const Riego &r : std::as_const(m_riegos))
            if (r.inv == p.inv && r.sector == p.sector) restante = qMax(1, int(ahora.secsTo(r.fin) / 60));
        vProgramas.append(QVariantMap{
            { QStringLiteral("inv"), p.inv }, { QStringLiteral("sector"), p.sector },
            { QStringLiteral("hum"), qIsNaN(hum) ? -1 : qRound(hum) },
            { QStringLiteral("ultimo"), m_ultimoSuelo.contains(clave) ? qRound(m_ultimoSuelo.value(clave)) : -1 },
            { QStringLiteral("minimo"), qRound(limite(p.inv, QStringLiteral("hsuelo"))) },
            { QStringLiteral("sinDatosDesde"), qIsNaN(hum) ? sinDatosDesde : QString() },
            { QStringLiteral("duracion"), p.duracion }, { QStringLiteral("horas"), p.horas },
            { QStringLiteral("dias"), p.dias }, { QStringLiteral("condicion"), p.condicion },
            { QStringLiteral("umbral"), p.umbral }, { QStringLiteral("estado"), p.estado },
            { QStringLiteral("proximo"), proximo }, { QStringLiteral("regando"), restante > 0 },
            { QStringLiteral("restante"), restante }
        });
    }

    for (const QVariantList &l : std::as_const(m_limites)) vLimites.append(QVariant(l));

    // Si el equipo del recordatorio ya no está en manual, el aviso sobra
    if (!m_recordatorio.isEmpty()) {
        const Equipo *e = nullptr;
        for (const Equipo &x : std::as_const(m_equipos))
            if (x.id == m_recordatorio.value(QStringLiteral("equipo")).toString()) e = &x;
        if (!e || !e->manual) m_recordatorio.clear();
    }

    if (vEquipos != m_vEquipos) { m_vEquipos = vEquipos; emit equiposCambiados(); }
    if (vAlarmas != m_vAlarmas) { m_vAlarmas = vAlarmas; emit alarmasCambiadas(); }
    if (vInvernaderos != m_vInvernaderos) { m_vInvernaderos = vInvernaderos; emit invernaderosCambiados(); }
    if (vProgramas != m_vProgramas) { m_vProgramas = vProgramas; emit programasCambiados(); }
    if (vLimites != m_vLimites) { m_vLimites = vLimites; emit limitesCambiados(); }
    if (m_recordatorio != m_recordatorioPublicado) { m_recordatorioPublicado = m_recordatorio; emit recordatorioCambiado(); }
    emit datosCambiados();
}
