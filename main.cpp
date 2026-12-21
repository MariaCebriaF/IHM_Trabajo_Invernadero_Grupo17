// Prototipo navegable sin lógica (Entrega 4).
// No se conecta al simulador: los datos son de ejemplo (Datos.qml).
// Ejecutar con --oficina para simular el puesto de 1920 x 1080.

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QUrl>
#include <QVariantMap>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("Invernaderos"));
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    const bool oficina = app.arguments().contains(QStringLiteral("--oficina"));

    QQmlApplicationEngine engine;
    engine.setInitialProperties({{QStringLiteral("modoOficina"), oficina}});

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
