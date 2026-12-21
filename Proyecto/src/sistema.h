#pragma once

// Lógica de la aplicación (Entrega 5). Es la única clase que habla con el
// simulador. La interfaz QML la usa como singleton «Sistema» (ver main.cpp)
// a través de propiedades, métodos Q_INVOKABLE y señales.
//
// Se encarga de:
//  - control automático de calefacción, ventanas, mallas y riego según las
//    consignas de cada invernadero, salvo en los equipos que están en MANUAL;
//  - órdenes manuales con confirmación del equipo;
//  - detección y ciclo de vida de las alarmas (Entrega 3, §5.4);
//  - programas de riego y límites/consignas por invernadero;
//  - histórico de alarmas y eventos guardado en un fichero (JSON por líneas);
//  - muestras para las tendencias y exportación a CSV;
//  - inicio de sesión con roles y usuario recordado (QSettings).

#include <QDateTime>
#include <QHash>
#include <QObject>
#include <QVariant>
#include <QVector>

class Simulador;

class Sistema : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString hora READ hora NOTIFY datosCambiados)
    Q_PROPERTY(QDateTime ahora READ ahora NOTIFY datosCambiados)
    Q_PROPERTY(QVariantMap exterior READ exterior NOTIFY datosCambiados)
    Q_PROPERTY(bool aguaDisponible READ aguaDisponible NOTIFY datosCambiados)
    Q_PROPERTY(QVariantList invernaderos READ invernaderos NOTIFY invernaderosCambiados)
    Q_PROPERTY(QVariantList equipos READ equipos NOTIFY equiposCambiados)
    Q_PROPERTY(QVariantList alarmas READ alarmas NOTIFY alarmasCambiadas)
    Q_PROPERTY(QVariantList programas READ programas NOTIFY programasCambiados)
    Q_PROPERTY(QVariantList limites READ limites NOTIFY limitesCambiados)
    Q_PROPERTY(QVariantMap recordatorio READ recordatorio NOTIFY recordatorioCambiado)
    Q_PROPERTY(int numCriticas READ numCriticas NOTIFY alarmasCambiadas)
    Q_PROPERTY(int numAltas READ numAltas NOTIFY alarmasCambiadas)
    Q_PROPERTY(int numMedias READ numMedias NOTIFY alarmasCambiadas)
    Q_PROPERTY(QVariantList historico READ historico NOTIFY historicoCambiado)
    Q_PROPERTY(QString usuarioRecordado READ usuarioRecordado WRITE setUsuarioRecordado NOTIFY usuarioRecordadoCambiado)
    Q_PROPERTY(QString ficheroHistorico READ ficheroHistorico CONSTANT)

public:
    explicit Sistema(Simulador *simulador, QObject *parent = nullptr);

    // Simula las horas anteriores al arranque para que haya tendencias y
    // arranca el temporizador del simulador
    void arrancar();

    QString hora() const;
    QDateTime ahora() const;
    QVariantMap exterior() const;
    bool aguaDisponible() const;
    QVariantList invernaderos() const { return m_vInvernaderos; }
    QVariantList equipos() const { return m_vEquipos; }
    QVariantList alarmas() const { return m_vAlarmas; }
    QVariantList programas() const { return m_vProgramas; }
    QVariantList limites() const { return m_vLimites; }
    QVariantMap recordatorio() const { return m_recordatorioPublicado; }
    int numCriticas() const { return contar(QStringLiteral("critica")); }
    int numAltas() const { return contar(QStringLiteral("alta")); }
    int numMedias() const { return contar(QStringLiteral("media")); }
    QVariantList historico() const;
    QString usuarioRecordado() const;
    void setUsuarioRecordado(const QString &usuario);
    QString ficheroHistorico() const { return m_ficheroHistorico; }

    // ---------------------------------------------------------------- sesión
    // Devuelve { ok, nombre, rol } o { ok: false, error }
    Q_INVOKABLE QVariantMap iniciarSesion(const QString &usuario, const QString &clave);
    Q_INVOKABLE void cerrarSesion(const QString &nombre);

    // ---------------------------------------------------------------- equipos
    Q_INVOKABLE void ordenar(const QString &idEquipo, bool activar, const QString &usuario);
    Q_INVOKABLE void devolverAutomatico(const QString &idEquipo, const QString &usuario);
    Q_INVOKABLE void descartarRecordatorio();

    // ---------------------------------------------------------------- alarmas
    Q_INVOKABLE void reconocer(const QString &idAlarma, const QString &usuario);
    Q_INVOKABLE QVariantMap alarma(const QString &idAlarma) const;

    // ---------------------------------------------------------------- riego
    Q_INVOKABLE void guardarPrograma(int inv, const QString &sector, const QVariantMap &cambios, const QString &usuario);

    // ---------------------------------------------------------------- límites
    Q_INVOKABLE QVariantList limitesCultivo(const QString &cultivo) const;
    Q_INVOKABLE void guardarLimites(int inv, const QVariantMap &valores, const QString &usuario);

    // ---------------------------------------------------------------- histórico y tendencias
    Q_INVOKABLE void registrar(const QString &texto, const QString &usuario, const QString &tipo = QStringLiteral("Acción"), int inv = 0);
    // magnitud: "temperatura" | "humedad"; inv 0 = exterior. Puntos { t (ms), v }
    Q_INVOKABLE QVariantList serie(const QString &magnitud, int inv, int minutos) const;
    // Alarmas y acciones manuales de las últimas «minutos» (marcas de la gráfica)
    Q_INVOKABLE QVariantList eventos(int minutos) const;
    // Devuelve la ruta del fichero creado o "" si no se pudo
    Q_INVOKABLE QString exportarCsv(const QString &magnitud, int minutos) const;

    // ---------------------------------------------------------------- facilitador
    Q_INVOKABLE void provocarFallo(const QString &tipo, int inv = 0, const QString &sector = QString());
    Q_INVOKABLE void quitarFallo(const QString &tipo, int inv = 0, const QString &sector = QString());
    Q_INVOKABLE void quitarFallos();
    Q_INVOKABLE void reiniciarEscenario();

signals:
    // Cada lista avisa solo cuando cambia de verdad, para que las vistas
    // de QML no se rehagan (ni pierdan el desplazamiento) sin necesidad
    void datosCambiados();          // hora y exterior: en cada paso del simulador
    void invernaderosCambiados();
    void equiposCambiados();
    void alarmasCambiadas();
    void programasCambiados();
    void limitesCambiados();
    void recordatorioCambiado();
    void historicoCambiado();
    void usuarioRecordadoCambiado();

private:
    struct Equipo {
        QString id, nombre, tipo, sector;
        int inv = 0;
        bool manual = false;
        QString desde;         // hora desde la que está en manual
        bool pendiente = false;
        bool sinRespuesta = false;
        bool objetivo = false; // estado pedido (orden manual o control automático)
        int espera = 0;        // pasos esperando la confirmación
    };
    struct Alarma {
        QString id, tipo, prioridad, que, origen, sensor, valor, sector;
        int inv = 0;
        QDateTime desde;
        QString estado;        // "activa" | "reconocida" | "resuelta"
        QString reconocidaPor, horaReconocida;
        int minutosBien = 0;   // minutos seguidos sin la condición (histéresis)
    };
    struct Programa {
        int inv = 0;
        QString sector, horas, dias, estado;
        int duracion = 0, umbral = 30;
        bool condicion = false;
    };
    struct Riego { int inv = 0; QString sector; QDateTime fin; };
    struct Muestra { QDateTime t; double tExt, hrExt; double t1, t2, t3, h1, h2, h3; };
    struct Evento { QDateTime t; QString tipo, texto, usuario; int inv = 0; bool anterior = false; };

    void alMinuto();
    void alActualizar();
    void controlAutomatico();
    void ejecutarRiego();
    void revisarAlarmas();
    void condicionAlarma(const QString &id, bool hay, bool bien, int minutosHisteresis, const Alarma &plantilla);
    void recordar(int inv, const QString &que);
    void cerrarAlarma(int indice, const QString &motivo);
    void comprobarOrdenes();
    void reconstruir();
    void cargarHistorico();
    void anadirEvento(const Evento &e, bool guardar = true);
    void escenarioInicial();

    bool estadoReal(const Equipo &e) const;
    void enviar(const Equipo &e, bool activar);
    Equipo *equipo(const QString &id);
    const Equipo *equipo(int inv, const QString &tipo, const QString &sector = QString()) const;
    double limite(int inv, const QString &id) const;
    QString textoEquipo(const Equipo &e) const;
    QString cultivo(int inv) const;
    QDateTime proximoRiego(const Programa &p) const;
    int contar(const QString &prioridad) const;
    double tendencia(int inv) const;

    Simulador *m_sim;
    QVector<Equipo> m_equipos;
    QVector<Alarma> m_alarmas;
    QVector<Programa> m_programas;
    QVector<Riego> m_riegos;
    QVector<QVariantList> m_limites;   // por invernadero
    QVector<Muestra> m_muestras;
    QVector<Evento> m_eventos;         // más antiguo primero
    QVariantMap m_recordatorio, m_recordatorioPublicado;
    QHash<int, QDateTime> m_ultimaSugerencia;
    QHash<QString, double> m_ultimoSuelo;   // último valor válido por «inv:sector»
    bool m_calentando = false;          // simulando las horas previas al arranque
    QString m_ficheroHistorico;

    QVariantList m_vInvernaderos, m_vEquipos, m_vAlarmas, m_vProgramas, m_vLimites;
};
