import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Diálogo de confirmación (C4 y C11). Dice qué se va a hacer y dónde,
// el estado de ahora y el de después, qué va a pasar y, si hay varios
// valores, una tabla Antes / Después.
Popup {
    id: dialogo
    property var o: ({})
    property string paso: ""

    function abrir(opciones) {
        o = opciones
        paso = opciones.paso || "Confirmar"
        open()
    }

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(Math.round(660 * Tema.escala), parent ? parent.width - 40 : 660)
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 24

    Overlay.modal: Rectangle { color: Tema.velo }

    background: Rectangle {
        radius: 12
        color: Tema.superficie
        border.color: Tema.texto
        border.width: 2
    }

    contentItem: ColumnLayout {
        spacing: 12
        Text {
            text: dialogo.o.titulo || ""
            font.pixelSize: Tema.tNormal
            color: Tema.textoSuave
        }
        Text {
            visible: !!dialogo.o.texto
            text: dialogo.o.texto || ""
            font.pixelSize: Tema.tTitulo
            font.bold: true
            color: Tema.texto
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        // Ahora → Después
        RowLayout {
            visible: !!dialogo.o.ahora
            spacing: 16
            Column {
                Text { text: "AHORA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }
                Text { text: dialogo.o.ahora || ""; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }
            }
            Text { text: "→"; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto }
            Column {
                Text { text: "DESPUÉS"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }
                Text { text: dialogo.o.despues || ""; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }
            }
        }

        // Tabla Antes / Después (riego, límites)
        GridLayout {
            visible: !!dialogo.o.tabla && dialogo.o.tabla.length > 0
            Layout.fillWidth: true
            columns: 3
            columnSpacing: 20
            rowSpacing: 6
            Text { text: "CAMPO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.fillWidth: true }
            Text { text: "ANTES"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(170 * Tema.escala) }
            Text { text: "DESPUÉS"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(190 * Tema.escala) }
            Repeater {
                model: dialogo.o.tabla ? dialogo.o.tabla.length * 3 : 0
                delegate: Text {
                    required property int index
                    readonly property var filaDatos: dialogo.o.tabla[Math.floor(index / 3)]
                    readonly property int col: index % 3
                    text: filaDatos[col]
                    font.pixelSize: Tema.tNormal
                    font.bold: col === 2
                    color: col === 1 ? Tema.textoSuave : Tema.texto
                    Layout.fillWidth: col === 0
                    wrapMode: Text.WordWrap
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Tema.bordeSuave; visible: !!dialogo.o.puntos }

        Text {
            visible: !!dialogo.o.puntos
            text: "Qué va a pasar:"
            font.pixelSize: Tema.tNormal
            font.bold: true
            color: Tema.texto
        }
        Repeater {
            model: dialogo.o.puntos || []
            delegate: Text {
                required property string modelData
                text: "•  " + modelData
                font.pixelSize: Tema.tNormal
                color: Tema.texto
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
        Text {
            visible: !!dialogo.o.detalle
            text: dialogo.o.detalle || ""
            font.pixelSize: Tema.tNormal
            color: Tema.texto
            wrapMode: Text.WordWrap
            textFormat: Text.StyledText
            Layout.fillWidth: true
        }
        // Aviso de valores fuera de lo habitual
        Rectangle {
            visible: !!dialogo.o.aviso
            Layout.fillWidth: true
            implicitHeight: textoAviso.implicitHeight + 20
            radius: Tema.radio
            color: Tema.altaFondo
            border.color: Tema.alta
            border.width: 2
            Text {
                id: textoAviso
                anchors.fill: parent
                anchors.margins: 10
                text: "● " + (dialogo.o.aviso || "")
                font.pixelSize: Tema.tNormal
                font.bold: true
                color: Tema.texto
                wrapMode: Text.WordWrap
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 6
            spacing: 12
            Boton {
                text: dialogo.o.textoCancelar || "Cancelar"
                grande: true
                Layout.fillWidth: true
                onClicked: dialogo.close()
            }
            Boton {
                text: dialogo.o.boton || "Confirmar"
                grande: true
                principal: true
                Layout.fillWidth: true
                onClicked: {
                    var a = dialogo.o.alAceptar
                    dialogo.close()
                    if (a) a()
                }
            }
        }
    }
}
