import QtQuick
import QtQuick.Controls

// Barra de navegación lateral: contenedores marcados con ≡ en la Entrega 3.
// Los iconos son símbolos de texto monocromos (no emojis de color).
Rectangle {
    id: nav
    readonly property var app: ApplicationWindow.window
    readonly property var entradas: [
        { id: "resumen", texto: "Resumen", icono: "⌂" },
        { id: "equipos", texto: "Equipos", icono: "✱" },
        { id: "alarmas", texto: "Alarmas", icono: "▲" },
        { id: "tendencias", texto: "Tendencias", icono: "∿" },
        { id: "riego", texto: "Riego", icono: "≋" },
        { id: "limites", texto: "Límites", icono: "⇅" },
        { id: "mas", texto: "Más", icono: "☰" }
    ]

    implicitWidth: Math.round(96 * Tema.escala)
    color: Tema.superficieGris

    Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Tema.bordeSuave }

    Column {
        anchors.fill: parent
        Repeater {
            model: nav.entradas
            delegate: Rectangle {
                id: entrada
                required property var modelData
                readonly property bool activa: !!nav.app && nav.app.seccion[nav.app.pantallaActual] === modelData.id
                width: nav.width - 1
                height: Math.round(64 * Tema.escala)
                color: activa ? Tema.seleccion : (zona.pressed ? Tema.bordeSuave : "transparent")

                Rectangle {
                    visible: parent.activa
                    width: 5
                    height: parent.height
                    color: Tema.primario
                }
                Column {
                    anchors.centerIn: parent
                    spacing: 2
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.icono
                        font.pixelSize: Tema.tTitulo
                        color: Tema.texto
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.texto
                        font.pixelSize: Tema.tPeque
                        font.bold: entrada.activa
                        color: Tema.texto
                    }
                }
                MouseArea {
                    id: zona
                    anchors.fill: parent
                    onClicked: nav.app.navegar(modelData.id, {}, false)
                }
            }
        }
    }
}
