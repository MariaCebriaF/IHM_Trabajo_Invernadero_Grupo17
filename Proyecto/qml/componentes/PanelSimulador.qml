import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Invernadero

// Panel del facilitador (Entrega 5): provoca los fallos del simulador durante
// la demostración y cambia la velocidad de la simulación. No forma parte de
// la interfaz de los usuarios: se abre con F8 o con --facilitador.
Popup {
    id: panel
    signal cerrar()
    parent: Overlay.overlay
    modal: false
    focus: false
    closePolicy: Popup.NoAutoClose
    width: Math.round(330 * Tema.escala)
    x: parent ? parent.width - width - 8 : 0
    y: Math.round(60 * Tema.escala)
    height: parent ? Math.min(implicitHeight, parent.height - y - 8) : implicitHeight
    padding: 12

    background: Rectangle {
        radius: Tema.radio
        color: Tema.superficie
        border.color: Tema.info
        border.width: 3
    }

    // Botón que alterna un fallo: «Provocar» / «Quitar»
    component Fallo: RowLayout {
        id: fallo
        property string titulo: ""
        property string tipo: ""
        property int inv: 0
        property string sector: ""
        readonly property bool activo: { var f = Simulador.fallos; return Simulador.falloActivo(tipo, inv, sector) }
        Layout.fillWidth: true
        spacing: 6
        Text {
            text: (fallo.activo ? "● " : "○ ") + fallo.titulo
            font.pixelSize: Tema.tPeque
            font.bold: fallo.activo
            color: fallo.activo ? Tema.critica : Tema.texto
            Layout.fillWidth: true
            elide: Text.ElideRight
        }
        Boton {
            compacto: true
            text: fallo.activo ? "Quitar" : "Provocar"
            principal: !fallo.activo
            implicitWidth: Math.round(92 * Tema.escala)
            onClicked: fallo.activo ? Sistema.quitarFallo(fallo.tipo, fallo.inv, fallo.sector)
                                    : Sistema.provocarFallo(fallo.tipo, fallo.inv, fallo.sector)
        }
    }

    contentItem: Flickable {
        clip: true
        contentHeight: columna.implicitHeight
        implicitHeight: columna.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        ColumnLayout {
            id: columna
            width: parent.width
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                Text { text: "SIMULADOR"; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.info; Layout.fillWidth: true }
                Boton { compacto: true; text: "✕"; implicitWidth: Math.round(44 * Tema.escala); onClicked: panel.cerrar() }
            }
            Text {
                text: "Solo para el facilitador de la demostración (F8)"
                font.pixelSize: Tema.tPeque
                color: Tema.textoSuave
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
            }

            Text { text: "HORA SIMULADA · " + Datos.hora; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.topMargin: 4 }
            Flow {
                Layout.fillWidth: true
                spacing: 4
                Repeater {
                    model: [ { t: "Tiempo real", v: 1 }, { t: "1 s = 1 min", v: 60 }, { t: "1 s = 5 min", v: 300 } ]
                    delegate: Boton {
                        required property var modelData
                        compacto: true
                        text: modelData.t
                        seleccionado: Simulador.velocidad === modelData.v && !Simulador.pausado
                        onClicked: { Simulador.velocidad = modelData.v; Simulador.pausado = false }
                    }
                }
                Boton {
                    compacto: true
                    text: Simulador.pausado ? "▶ Seguir" : "‖ Pausa"
                    seleccionado: Simulador.pausado
                    onClicked: Simulador.pausado = !Simulador.pausado
                }
            }

            Text { text: "FALLOS"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.topMargin: 6 }
            Fallo { titulo: "Helada (exterior −10 °C)"; tipo: "helada" }
            Fallo { titulo: "Corte de agua"; tipo: "agua" }
            Fallo { titulo: "Bomba 1 averiada"; tipo: "bomba"; inv: 1 }
            Fallo { titulo: "Bomba 3 averiada"; tipo: "bomba"; inv: 3 }
            Fallo { titulo: "Sensor suelo inv. 2 · B"; tipo: "sensor"; inv: 2; sector: "B" }
            Fallo { titulo: "Sensor suelo inv. 3 · C"; tipo: "sensor"; inv: 3; sector: "C" }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 6
                Boton { compacto: true; Layout.fillWidth: true; text: "Quitar todos"; onClicked: Sistema.quitarFallos() }
                Boton { compacto: true; Layout.fillWidth: true; text: "Reiniciar 03:30"; onClicked: Sistema.reiniciarEscenario() }
            }
            Text {
                text: "Atajos: F2 helada · F3 quitar fallos · F4 reiniciar"
                font.pixelSize: Tema.tPeque
                color: Tema.textoSuave
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
            }
        }
    }
}
