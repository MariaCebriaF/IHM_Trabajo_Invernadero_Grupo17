import QtQuick
import QtQuick.Controls

// Casilla de verificación grande y accesible: marcada = cuadro relleno con ✓
// y texto oscuro; sin marcar = cuadro vacío. «atenuada» pone el texto en gris
// cuando no está marcada (selector de variables de Tendencias).
CheckBox {
    id: casilla
    property bool atenuada: false
    property color colorMuestra: "transparent"
    font.pixelSize: Tema.tNormal
    spacing: 10
    padding: 4

    indicator: Rectangle {
        implicitWidth: Math.round(26 * Tema.escala)
        implicitHeight: Math.round(26 * Tema.escala)
        x: casilla.leftPadding
        y: (casilla.height - height) / 2
        radius: 4
        color: casilla.checked ? Tema.primario : Tema.superficie
        border.color: casilla.checked ? Tema.primario : Tema.borde
        border.width: 2
        Text {
            anchors.centerIn: parent
            visible: casilla.checked
            text: "✓"
            font.pixelSize: Tema.tMedio
            font.bold: true
            color: Tema.sobrePrimario
        }
        Rectangle {
            visible: casilla.visualFocus
            anchors.fill: parent
            anchors.margins: -4
            radius: 6
            color: "transparent"
            border.color: Tema.foco
            border.width: 3
        }
    }
    contentItem: Text {
        leftPadding: casilla.indicator.width + casilla.spacing
        text: casilla.text
        font.pixelSize: casilla.font.pixelSize
        font.bold: casilla.checked
        color: casilla.atenuada && !casilla.checked ? Tema.deshabilitado : Tema.texto
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
    }
}
