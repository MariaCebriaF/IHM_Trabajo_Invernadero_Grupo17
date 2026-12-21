import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Ruta de navegación (migas de pan), siempre visible bajo el banner.
// Cada pantalla define su ruta; los elementos con acción se pueden pulsar.
Rectangle {
    id: barra
    property var elementos: []

    implicitHeight: Math.round(36 * Tema.escala)
    color: Tema.superficie
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tema.margen
        anchors.rightMargin: Tema.margen
        spacing: 6

        Text { text: "Está en:"; font.pixelSize: Tema.tPeque; color: Tema.textoSuave }

        Repeater {
            model: barra.elementos
            delegate: RowLayout {
                id: miga
                required property var modelData
                required property int index
                readonly property bool ultima: index === barra.elementos.length - 1
                readonly property bool pulsable: !ultima && !!modelData.ir
                spacing: 6
                Text {
                    visible: miga.index > 0
                    text: "›"
                    font.pixelSize: Tema.tMedio
                    color: Tema.textoSuave
                }
                Text {
                    text: miga.modelData.t
                    font.pixelSize: Tema.tNormal
                    font.bold: miga.ultima
                    font.underline: miga.pulsable
                    color: miga.ultima ? Tema.texto : (miga.pulsable ? Tema.primario : Tema.textoSuave)
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -8
                        enabled: miga.pulsable
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: miga.modelData.ir()
                    }
                }
            }
        }
        Item { Layout.fillWidth: true }
    }
}
