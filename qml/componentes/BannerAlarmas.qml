import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Banner de alarmas (C5): siempre visible para Experto y Operario.
// Muestra la alarma sin reconocer de mayor prioridad y los contadores,
// cada uno con su símbolo, su palabra y su color.
Rectangle {
    id: banner
    readonly property var app: ApplicationWindow.window
    readonly property bool sinReconocer: Datos.heladaSinReconocer

    implicitHeight: Math.round(46 * Tema.escala)
    color: sinReconocer ? Tema.criticaFondo : Tema.superficieGris

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 2
        color: banner.sinReconocer ? Tema.critica : Tema.bordeSuave
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tema.margen
        anchors.rightMargin: Tema.margen
        spacing: 10

        SimboloPrioridad {
            prioridad: "critica"
            parpadea: Datos.estadoHelada === "activa"
            visible: banner.sinReconocer
        }
        Text {
            Layout.fillWidth: true
            elide: Text.ElideRight
            font.pixelSize: Tema.tNormal
            font.bold: banner.sinReconocer
            color: Tema.texto
            text: {
                if (Datos.estadoHelada === "activa")
                    return "CRÍTICA · HELADA · Invernadero 2 · " + Datos.formato(Datos.temp2, 1)
                           + " °C (límite 3,0 °C) · desde 04:55 · SIN RECONOCER"
                if (Datos.estadoHelada === "resuelta")
                    return "CRÍTICA · HELADA · Invernadero 2 · desde 04:55 · Resuelta · SIN RECONOCER"
                if (Datos.estadoHelada === "reconocida")
                    return "✓ Ninguna alarma sin reconocer · Helada del invernadero 2 reconocida por "
                           + Datos.reconocidaPor + " · causa activa"
                return "✓ Ninguna alarma sin reconocer"
            }
        }
        Etiqueta { texto: "▲ Crítica " + Datos.numCriticas; tipo: Datos.numCriticas > 0 ? "critica" : "neutra" }
        Etiqueta { texto: "● Alta " + Datos.numAltas; tipo: Datos.numAltas > 0 ? "alta" : "neutra" }
        Etiqueta { texto: "◆ Media " + Datos.numMedias; tipo: Datos.numMedias > 0 ? "media" : "neutra" }
    }

    MouseArea {
        anchors.fill: parent
        enabled: Datos.heladaVisible
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: banner.app.navegar("alarma", {}, true)
    }

    // Aviso de equipos que siguen en manual al resolverse la alarma (RF-30)
    Popup {
        id: recordatorio
        parent: Overlay.overlay
        visible: Datos.recordatorioManual && banner.visible
        modal: false
        closePolicy: Popup.NoAutoClose
        x: parent ? parent.width - width - Tema.margen : 0
        y: parent ? parent.height - height - 8 : 0
        padding: 16
        background: Rectangle {
            radius: Tema.radio
            color: Tema.infoFondo
            border.color: Tema.info
            border.width: 2
        }
        contentItem: ColumnLayout {
            spacing: 10
            Text {
                text: "ⓘ La calefacción del invernadero 2 sigue en MANUAL.\nLa helada ya ha pasado: ¿la devuelve a automático?"
                font.pixelSize: Tema.tNormal
                color: Tema.texto
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                Boton { text: "Más tarde"; onClicked: Datos.recordatorioManual = false }
                Boton {
                    text: "⟳ A automático"
                    principal: true
                    enabled: !!banner.app && banner.app.puedeActuar
                    onClicked: {
                        Datos.recordatorioManual = false
                        banner.app.pedirAutomatico("i2-cal")
                    }
                }
            }
        }
    }
}
