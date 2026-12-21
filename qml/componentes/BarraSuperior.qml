import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Barra superior: puesto, hora, usuario y rol, alto contraste y cerrar sesión
Rectangle {
    id: barra
    readonly property var app: ApplicationWindow.window
    property string hora: Datos.horaActual()

    implicitHeight: Math.round(52 * Tema.escala)
    color: Tema.primario

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: barra.hora = Datos.horaActual()
    }

    component BotonBarra: Button {
        id: b
        font.pixelSize: Tema.tNormal
        font.bold: true
        implicitHeight: Math.round(40 * Tema.escala)
        leftPadding: 14
        rightPadding: 14
        contentItem: Text {
            text: b.text
            font: b.font
            color: Tema.sobrePrimario
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: Tema.radio
            color: b.down || b.checked ? Qt.darker(Tema.primario, 1.3) : "transparent"
            border.color: Tema.sobrePrimario
            border.width: 2
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tema.margen
        anchors.rightMargin: Tema.margen
        spacing: Math.round(14 * Tema.escala)

        Text {
            text: "Invernaderos · " + (barra.app ? barra.app.puesto : "")
            color: Tema.sobrePrimario
            font.pixelSize: Tema.tMedio
            font.bold: true
            Layout.fillWidth: true
            elide: Text.ElideRight
        }
        Text {
            text: barra.hora
            color: Tema.sobrePrimario
            font.pixelSize: Tema.tNormal
        }
        Text {
            text: barra.app ? barra.app.usuario + " · " + barra.app.rol : ""
            color: Tema.sobrePrimario
            font.pixelSize: Tema.tNormal
        }
        BotonBarra {
            text: "◐ Contraste"
            checkable: true
            checked: Tema.altoContraste
            onToggled: Tema.altoContraste = checked
            ToolTip.visible: hovered
            ToolTip.text: "Alto contraste (F6)"
        }
        BotonBarra {
            text: "Cerrar sesión"
            onClicked: barra.app.cerrarSesion()
        }
    }
}
