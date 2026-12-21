#pragma once

// Simulador de los 3 invernaderos (tema A).
//
// El enunciado prevé que el profesor entregue el simulador como una clase C++
// expuesta a QML. Mientras no lo tenemos, esta clase hace ese papel con los datos
// y los fallos del enunciado. La aplicación solo usa su interfaz pública
// (propiedades, métodos Q_INVOKABLE y señales); para cambiarlo por el del
// profesor basta con adaptar la clase Sistema, que es la única que lo usa.
//
// Datos: temperatura y humedad interior y exterior, humedad del suelo por
// sector, radiación, estado de bombas, válvulas, ventanas, calefacción y mallas.
// Fallos: helada, bomba averiada, sensor sin datos, corte de agua.

#include <QDateTime>
#include <QHash>
#include <QObject>
#include <QSet>
#include <QStringList>
#include <QTimer>
#include <QVector>

class Simulador : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QDateTime hora READ hora NOTIFY actualizado)
    Q_PROPERTY(int velocidad READ velocidad WRITE setVelocidad NOTIFY velocidadCambiada)
    Q_PROPERTY(bool pausado READ pausado WRITE setPausado NOTIFY velocidadCambiada)
    Q_PROPERTY(double temperaturaExterior READ temperaturaExterior NOTIFY actualizado)
    Q_PROPERTY(double humedadExterior READ humedadExterior NOTIFY actualizado)
    Q_PROPERTY(double radiacion READ radiacion NOTIFY actualizado)
    Q_PROPERTY(bool aguaDisponible READ aguaDisponible NOTIFY actualizado)
    Q_PROPERTY(QStringList fallos READ fallos NOTIFY fallosCambiados)

public:
    explicit Simulador(QObject *parent = nullptr);

    static constexpr int NumInvernaderos = 3;

    QDateTime hora() const { return m_hora; }
    int velocidad() const { return m_velocidad; }
    void setVelocidad(int segundosSimuladosPorSegundo);
    bool pausado() const { return m_pausado; }
    void setPausado(bool pausado);

    double temperaturaExterior() const { return m_tExt; }
    double humedadExterior() const { return m_hrExt; }
    double radiacion() const { return m_rad; }
    bool aguaDisponible() const { return !m_fallos.contains(QStringLiteral("agua")); }
    QStringList fallos() const;

    // Lecturas por invernadero (inv = 1..3)
    Q_INVOKABLE double temperaturaInterior(int inv) const;
    Q_INVOKABLE double humedadInterior(int inv) const;
    Q_INVOKABLE QStringList sectores(int inv) const;
    // Devuelve NaN si el sensor del sector no envía datos
    Q_INVOKABLE double humedadSuelo(int inv, const QString &sector) const;

    // Estado real de los actuadores
    Q_INVOKABLE bool calefaccion(int inv) const;
    Q_INVOKABLE int ventanas(int inv) const;          // apertura en %
    Q_INVOKABLE bool mallas(int inv) const;           // extendidas
    Q_INVOKABLE bool bomba(int inv) const;            // en marcha de verdad
    Q_INVOKABLE bool bombaAveriada(int inv) const;    // señal de fallo del variador
    Q_INVOKABLE bool valvula(int inv, const QString &sector) const;

    // Órdenes a los actuadores
    Q_INVOKABLE void setCalefaccion(int inv, bool encendida);
    Q_INVOKABLE void setVentanas(int inv, int apertura);
    Q_INVOKABLE void setMallas(int inv, bool extendidas);
    Q_INVOKABLE void setBomba(int inv, bool enMarcha);
    Q_INVOKABLE void setValvula(int inv, const QString &sector, bool abierta);

    // Fallos: "helada", "bomba" (inv), "sensor" (inv y sector), "agua"
    Q_INVOKABLE void provocarFallo(const QString &tipo, int inv = 0, const QString &sector = QString());
    Q_INVOKABLE void quitarFallo(const QString &tipo, int inv = 0, const QString &sector = QString());
    Q_INVOKABLE void quitarFallos();
    Q_INVOKABLE bool falloActivo(const QString &tipo, int inv = 0, const QString &sector = QString()) const;

    // Vuelve al estado inicial (madrugada fría, 03:30)
    Q_INVOKABLE void reiniciar(const QDateTime &inicio);

    // Avanza la simulación sin esperar al temporizador (para el arranque)
    void avanzarMinutos(int minutos);
    void arrancar() { m_temporizador.start(); }

signals:
    void minutoSimulado();     // una vez por cada minuto simulado
    void actualizado();        // una vez por cada paso del temporizador
    void fallosCambiados();
    void velocidadCambiada();

private:
    struct Invernadero {
        double t = 10, hr = 80;
        bool calef = false, mallas = false, bombaOrden = false;
        int ventanas = 0;
        QStringList sectores;
        QHash<QString, double> suelo;
        QHash<QString, bool> valvulas;
    };

    void pasoTemporizador();
    void pasoMinuto();
    static QString clave(const QString &tipo, int inv, const QString &sector);
    bool valido(int inv) const { return inv >= 1 && inv <= NumInvernaderos; }

    QVector<Invernadero> m_inv;
    QDateTime m_hora;
    double m_tExt = 3, m_hrExt = 90, m_rad = 0;
    double m_tExtHelada = 0;      // desplazamiento que añade el fallo de helada
    QSet<QString> m_fallos;
    int m_velocidad = 60;         // segundos simulados por segundo real
    bool m_pausado = false;
    int m_resto = 0;              // segundos acumulados que aún no llegan a un minuto
    QTimer m_temporizador;
};
