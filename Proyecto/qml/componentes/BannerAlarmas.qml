import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Banner de alarmas (C5): siempre visible para Experto y Operario.
// Muestra la alarma sin reconocer de mayor prioridad y los contadores,
// cada uno con su símbolo, su palabra y su color.
Rectangle {
    id: banner
    readonly property var app: ApplicationWindow.window
    // Alarma sin reconocer más importante (Sistema ya las da ordenadas)
    readonly property var alarma: Datos.primeraSinReconocer
    readonly property bool sinReconocer: alarma !== null
    readonly property int reconocidas: Datos.alarmas.length - Datos.alarmas.filter(function (a) { return a.sinReconocer }).length

    implicitHeight: Math.round(46 * Tema.escala)
    readonly property string prioridad: alarma ? alarma.prioridad : ""
    color: prioridad === "critica" ? Tema.criticaFondo : prioridad === "alta" ? Tema.altaFondo
           : prioridad === "media" ? Tema.mediaFondo : Tema.superficieGris

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 2
        color: banner.prioridad === "critica" ? Tema.critica : banner.prioridad === "alta" ? Tema.alta
               : banner.prioridad === "media" ? Tema.media : Tema.bordeSuave
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tema.margen
        anchors.rightMargin: Tema.margen
        spacing: 10

        SimboloPrioridad {
            prioridad: banner.alarma ? banner.alarma.prioridad : "critica"
            parpadea: banner.alarma !== null && banner.alarma.estado === "activa"
            visible: banner.sinReconocer
        }
        Text {
            Layout.fillWidth: true
            elide: Text.ElideRight
            font.pixelSize: Tema.tNormal
            font.bold: banner.sinReconocer
            color: Tema.texto
            text: {
                var a = banner.alarma
                if (a !== null) {
                    // Lo importante primero, por si el texto se recorta
                    var p = a.etiqueta.substring(2)
                    if (a.estado === "resuelta")
                        return p + " · SIN RECONOCER · " + a.titulo + " · Resuelta · desde " + a.desde
                    return p + " · SIN RECONOCER · " + a.titulo + " · " + a.valor + " · desde " + a.desde
                }
                if (banner.reconocidas > 0)
                    return "✓ Ninguna alarma sin reconocer · " + banner.reconocidas
                           + (banner.reconocidas === 1 ? " reconocida con la causa activa" : " reconocidas con la causa activa")
                return "✓ Ninguna alarma sin reconocer"
            }
        }
        Etiqueta { texto: "▲ Crítica " + Datos.numCriticas; tipo: Datos.numCriticas > 0 ? "critica" : "neutra" }
        Etiqueta { texto: "● Alta " + Datos.numAltas; tipo: Datos.numAltas > 0 ? "alta" : "neutra" }
        Etiqueta { texto: "◆ Media " + Datos.numMedias; tipo: Datos.numMedias > 0 ? "media" : "neutra" }
    }

    MouseArea {
        anchors.fill: parent
        enabled: Datos.alarmas.length > 0
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            if (banner.alarma) banner.app.navegar("alarma", { alarmaId: banner.alarma.id }, true)
            else banner.app.navegar("alarmas", {}, false)
        }
    }

    // Aviso de equipos que siguen en manual al resolverse la alarma (RF-30)
    Popup {
        id: recordatorio
        parent: Overlay.overlay
        visible: Datos.recordatorio.texto !== undefined && banner.visible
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
                text: Datos.recordatorio.texto || ""
                font.pixelSize: Tema.tNormal
                color: Tema.texto
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                Boton { text: "Más tarde"; onClicked: Datos.descartarRecordatorio() }
                Boton {
                    text: "⟳ A automático"
                    principal: true
                    enabled: !!banner.app && banner.app.puedeActuar
                    onClicked: banner.app.pedirAutomatico(Datos.recordatorio.equipo)
                }
            }
        }
    }
}
