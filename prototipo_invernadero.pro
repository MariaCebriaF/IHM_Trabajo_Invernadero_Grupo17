# Prototipo navegable v2 (cambios tras la evaluación + paleta accesible) · proyecto qmake
# Abrir este archivo con Qt Creator y ejecutar con un kit de Qt 6 (6.2 o posterior).
# Desde terminal:  qmake prototipo_invernadero.pro  &&  make   (o nmake / mingw32-make en Windows)

QT += quick quickcontrols2
CONFIG += c++17
TEMPLATE = app
TARGET = prototipo_invernadero

SOURCES += main.cpp

# Todos los QML van dentro del ejecutable (qml.qrc).
# En el recurso están todos en la raíz (qrc:/), aunque en disco estén
# en carpetas, para que se vean entre sí sin imports adicionales.
RESOURCES += qml.qrc

# Para que Qt Creator muestre los QML en el árbol del proyecto
DISTFILES += \
    qml/qmldir \
    qml/*.qml \
    qml/componentes/*.qml \
    qml/pantallas/*.qml

# Ejecutable de Windows sin ventana de consola
win32: CONFIG += windows
