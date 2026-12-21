// Aplicación de supervisión de invernaderos (Entrega 5).
// La interfaz está en QML (qml.qrc) y la lógica en C++ (src/):
//   Simulador: los 3 invernaderos y sus fallos (sustituible por el del profesor).
//   Sistema:   control, alarmas, riego, límites, histórico y tendencias.
// Ejecutar con --oficina para el puesto de 1920 x 1080 y con --facilitador
// para abrir el panel del simulador al arrancar.

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QUrl>
#include <QVariantMap>
#include <QtQml>

#include "src/simulador.h"
#include "src/sistema.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setOrganizationName(QStringLiteral("UPV-IHM-Grupo17"));
    QGuiApplication::setApplicationName(QStringLiteral("Invernaderos"));
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    const QStringList args = app.arguments();
    const bool oficina = args.contains(QStringLiteral("--oficina"));
    const bool facilitador = args.contains(QStringLiteral("--facilitador"));

    Simulador simulador;
    Sistema sistema(&simulador);
    sistema.arrancar();

    // Singletons para QML: «import Invernadero» y después Sistema.xxx / Simulador.xxx
    qmlRegisterSingletonInstance("Invernadero", 1, 0, "Sistema", &sistema);
    qmlRegisterSingletonInstance("Invernadero", 1, 0, "Simulador", &simulador);

    QQmlApplicationEngine engine;
    engine.setInitialProperties({ { QStringLiteral("modoOficina"), oficina },
                                  { QStringLiteral("panelFacilitador"), facilitador } });

    // Los QML están en qml.qrc, todos en la raíz del recurso (qrc:/)
    const QUrl url(QStringLiteral("qrc:/Main.qml"));
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreated, &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}
