# Supervisión de invernaderos · Entrega 5 (aplicación conectada al simulador) · proyecto qmake
# Abrir este archivo con Qt Creator y ejecutar con un kit de Qt 6 (6.5 o posterior).
# Desde terminal:  qmake prototipo_invernadero.pro  &&  make   (o nmake / mingw32-make en Windows)

QT += quick quickcontrols2
CONFIG += c++17
TEMPLATE = app
TARGET = invernaderos

# Lógica en C++: el simulador y el sistema (control, alarmas, riego, histórico)
INCLUDEPATH += src
HEADERS += \
    src/simulador.h \
    src/sistema.h
SOURCES += \
    main.cpp \
    src/simulador.cpp \
    src/sistema.cpp

# Todos los QML van dentro del ejecutable (qml.qrc).
# En el recurso están todos en la raíz (qrc:/), aunque en disco estén
# en carpetas, para que se vean entre sí sin imports adicionales.
RESOURCES += qml.qrc

# Para que Qt Creator muestre los QML en el árbol del proyecto
DISTFILES += \
    README.md \
    qml/qmldir \
    qml/*.qml \
    qml/componentes/*.qml \
    qml/pantallas/*.qml

# Los textos del código llevan tildes: el compilador de Microsoft necesita saber que es UTF-8
msvc: QMAKE_CXXFLAGS += /utf-8

# Ejecutable de Windows sin ventana de consola
win32: CONFIG += windows
