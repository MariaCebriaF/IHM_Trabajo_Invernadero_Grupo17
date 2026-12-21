#include "simulador.h"

#include <QtMath>
#include <cmath>
#include <limits>
#include <utility>

namespace {
double limitar(double v, double minimo, double maximo) { return qBound(minimo, v, maximo); }
double horaDecimal(const QDateTime &t) { return t.time().hour() + t.time().minute() / 60.0; }
}

Simulador::Simulador(QObject *parent)
    : QObject(parent)
{
    m_temporizador.setInterval(1000);
    connect(&m_temporizador, &QTimer::timeout, this, &Simulador::pasoTemporizador);
    reiniciar(QDateTime(QDate::currentDate(), QTime(3, 30)));
}

void Simulador::reiniciar(const QDateTime &inicio)
{
    m_inv.clear();
    const QList<QStringList> sectores = {
        { QStringLiteral("A"), QStringLiteral("B") },
        { QStringLiteral("A"), QStringLiteral("B") },
        { QStringLiteral("A"), QStringLiteral("B"), QStringLiteral("C"), QStringLiteral("D") }
    };
    const QList<QList<double>> humedades = { { 38, 35 }, { 34, 31 }, { 41, 33, 37, 36 } };
    for (int i = 0; i < NumInvernaderos; ++i) {
        Invernadero inv;
        inv.t = 0;   // se fija abajo, según la temperatura exterior de esa hora
        inv.hr = 75 + 5 * i;
        inv.sectores = sectores[i];
        for (int s = 0; s < inv.sectores.size(); ++s) {
            inv.suelo.insert(inv.sectores[s], humedades[i][s]);
            inv.valvulas.insert(inv.sectores[s], false);
        }
        m_inv.append(inv);
    }
    m_hora = inicio;
    m_tExt = 10.0 + 5.0 * std::cos(2 * M_PI * (horaDecimal(inicio) - 17.0) / 24.0);
    for (int i = 0; i < m_inv.size(); ++i) m_inv[i].t = m_tExt + 2.5 - 0.3 * i;
    m_tExtHelada = 0;
    m_hrExt = 85;
    m_rad = 0;
    m_resto = 0;
    m_fallos.clear();
    emit fallosCambiados();
    emit actualizado();
}

void Simulador::setVelocidad(int v)
{
    v = qBound(1, v, 3600);
    if (v == m_velocidad) return;
    m_velocidad = v;
    emit velocidadCambiada();
}

void Simulador::setPausado(bool p)
{
    if (p == m_pausado) return;
    m_pausado = p;
    emit velocidadCambiada();
}

QStringList Simulador::fallos() const
{
    QStringList l = m_fallos.values();
    l.sort();
    return l;
}

// ---------------------------------------------------------------- lecturas
double Simulador::temperaturaInterior(int inv) const { return valido(inv) ? m_inv[inv - 1].t : qQNaN(); }
double Simulador::humedadInterior(int inv) const { return valido(inv) ? m_inv[inv - 1].hr : qQNaN(); }
QStringList Simulador::sectores(int inv) const { return valido(inv) ? m_inv[inv - 1].sectores : QStringList(); }

double Simulador::humedadSuelo(int inv, const QString &sector) const
{
    if (!valido(inv) || !m_inv[inv - 1].suelo.contains(sector)) return qQNaN();
    if (m_fallos.contains(clave(QStringLiteral("sensor"), inv, sector))) return qQNaN();
    return m_inv[inv - 1].suelo.value(sector);
}

bool Simulador::calefaccion(int inv) const { return valido(inv) && m_inv[inv - 1].calef; }
int Simulador::ventanas(int inv) const { return valido(inv) ? m_inv[inv - 1].ventanas : 0; }
bool Simulador::mallas(int inv) const { return valido(inv) && m_inv[inv - 1].mallas; }
bool Simulador::bombaAveriada(int inv) const { return m_fallos.contains(clave(QStringLiteral("bomba"), inv, QString())); }
bool Simulador::bomba(int inv) const { return valido(inv) && m_inv[inv - 1].bombaOrden && !bombaAveriada(inv); }
bool Simulador::valvula(int inv, const QString &sector) const { return valido(inv) && m_inv[inv - 1].valvulas.value(sector, false); }

// ---------------------------------------------------------------- órdenes
void Simulador::setCalefaccion(int inv, bool v) { if (valido(inv)) m_inv[inv - 1].calef = v; }
void Simulador::setVentanas(int inv, int v) { if (valido(inv)) m_inv[inv - 1].ventanas = qBound(0, v, 100); }
void Simulador::setMallas(int inv, bool v) { if (valido(inv)) m_inv[inv - 1].mallas = v; }
void Simulador::setBomba(int inv, bool v) { if (valido(inv)) m_inv[inv - 1].bombaOrden = v; }
void Simulador::setValvula(int inv, const QString &sector, bool v)
{
    if (valido(inv) && m_inv[inv - 1].valvulas.contains(sector)) m_inv[inv - 1].valvulas[sector] = v;
}

// ---------------------------------------------------------------- fallos
QString Simulador::clave(const QString &tipo, int inv, const QString &sector)
{
    if (tipo == QLatin1String("bomba")) return QStringLiteral("bomba:%1").arg(inv);
    if (tipo == QLatin1String("sensor")) return QStringLiteral("sensor:%1:%2").arg(inv).arg(sector);
    return tipo;   // "helada", "agua"
}

void Simulador::provocarFallo(const QString &tipo, int inv, const QString &sector)
{
    m_fallos.insert(clave(tipo, inv, sector));
    emit fallosCambiados();
}

void Simulador::quitarFallo(const QString &tipo, int inv, const QString &sector)
{
    m_fallos.remove(clave(tipo, inv, sector));
    emit fallosCambiados();
}

void Simulador::quitarFallos()
{
    m_fallos.clear();
    emit fallosCambiados();
}

bool Simulador::falloActivo(const QString &tipo, int inv, const QString &sector) const
{
    return m_fallos.contains(clave(tipo, inv, sector));
}

// ---------------------------------------------------------------- dinámica
void Simulador::pasoTemporizador()
{
    if (m_pausado) return;
    m_resto += m_velocidad;
    const int minutos = m_resto / 60;
    m_resto %= 60;
    for (int i = 0; i < minutos; ++i) pasoMinuto();
    emit actualizado();
}

void Simulador::avanzarMinutos(int minutos)
{
    for (int i = 0; i < minutos; ++i) pasoMinuto();
    emit actualizado();
}

// Modelo sencillo, paso de 1 minuto:
//  - exterior: ciclo diario (mínimo hacia las 05:00, máximo hacia las 17:00);
//    el fallo de helada lo baja unos 10 °C en media hora, más o menos.
//  - interior: se acerca al exterior; la calefacción y el sol lo calientan,
//    las ventanas lo enfrían, las mallas reducen el efecto del sol.
//  - suelo: se seca poco a poco y sube al regar (válvula abierta, bomba en
//    marcha y agua disponible).
void Simulador::pasoMinuto()
{
    m_hora = m_hora.addSecs(60);
    const double h = horaDecimal(m_hora);

    const double objetivoHelada = m_fallos.contains(QStringLiteral("helada")) ? -10.0 : 0.0;
    m_tExtHelada += (objetivoHelada - m_tExtHelada) * 0.1;
    const double tBase = 10.0 + 5.0 * std::cos(2 * M_PI * (h - 17.0) / 24.0);
    m_tExt += (tBase + m_tExtHelada - m_tExt) * 0.1;
    m_hrExt = limitar(95 - (m_tExt - 1) * 3, 40, 98);
    m_rad = (h > 7 && h < 19) ? 750 * std::sin(M_PI * (h - 7) / 12) : 0;

    const bool agua = aguaDisponible();
    for (int i = 0; i < m_inv.size(); ++i) {
        Invernadero &inv = m_inv[i];
        const double sol = m_rad * 0.00016 * (inv.mallas ? 0.35 : 1.0);
        const double ventilacion = inv.ventanas / 100.0 * 0.03 * (inv.t - m_tExt);
        // Pérdidas por la cubierta: el invernadero 2 es el más antiguo y el que peor aísla
        const double perdida = i == 1 ? 0.019 : (i == 0 ? 0.015 : 0.013);
        inv.t += perdida * (m_tExt - inv.t) + (inv.calef ? 0.2 : 0.0) + sol - ventilacion;
        const double hrObjetivo = limitar(95 - (inv.t - 5) * 2.5, 50, 95) - inv.ventanas * 0.1;
        inv.hr = limitar(inv.hr + 0.05 * (hrObjetivo - inv.hr), 30, 99);

        const bool bombeando = inv.bombaOrden && !bombaAveriada(i + 1) && agua;
        for (const QString &s : std::as_const(inv.sectores)) {
            double v = inv.suelo.value(s);
            v -= 0.004 + m_rad * 0.00002;
            if (bombeando && inv.valvulas.value(s)) v += 1.0;
            inv.suelo[s] = limitar(v, 10, 60);
        }
    }
    emit minutoSimulado();
}
