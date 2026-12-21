import QtQuick

// Contenedor visual con borde. Los hijos se colocan con anclas o layouts.
Rectangle {
    property bool destacada: false
    property color colorDestacado: Tema.critica
    radius: 10
    color: Tema.superficie
    border.color: destacada ? colorDestacado : Tema.bordeSuave
    border.width: destacada ? 3 : 1.5
}
