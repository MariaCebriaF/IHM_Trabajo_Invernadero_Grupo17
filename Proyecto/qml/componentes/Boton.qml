import QtQuick
import QtQuick.Controls

// Botón con zona táctil grande (48 px). El texto dice la acción exacta.
// «principal» lo destaca (uno por pantalla); deshabilitado se ve en gris
// y el motivo se explica en la pantalla (RNF-07). El foco se marca con un anillo.
Button {
    id: control
    property bool principal: false
    property bool grande: false
    property bool compacto: false
    // Para filtros: marcado como seleccionado (relleno oscuro y ✓)
    property bool seleccionado: false

    implicitHeight: grande ? Math.round(Tema.alturaBoton * 1.2) : (compacto ? Math.round(Tema.alturaBoton * 0.8) : Tema.alturaBoton)
    implicitWidth: Math.max(compacto ? Math.round(56 * Tema.escala) : Math.round(96 * Tema.escala), contenido.implicitWidth + (compacto ? 20 : 32))
    font.pixelSize: grande ? Tema.tMedio : (compacto ? Tema.tPeque : Tema.tNormal)
    font.bold: true
    hoverEnabled: true

    readonly property bool relleno: principal || seleccionado

    contentItem: Text {
        id: contenido
        text: (control.seleccionado && !control.principal ? "✓ " : "") + control.text
        font: control.font
        color: !control.enabled ? Tema.deshabilitado
               : (control.relleno ? Tema.sobrePrimario : Tema.texto)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: Tema.radio
        color: !control.enabled ? Tema.superficieGris
               : control.relleno ? (control.down ? Qt.darker(Tema.primario, 1.2) : Tema.primario)
               : (control.down ? Tema.seleccion : (control.hovered ? Tema.superficieGris : Tema.superficie))
        border.color: !control.enabled ? Tema.bordeSuave : (control.relleno ? Tema.primario : Tema.borde)
        border.width: 2

        // Anillo de foco de teclado
        Rectangle {
            visible: control.visualFocus
            anchors.fill: parent
            anchors.margins: -5
            radius: Tema.radio + 4
            color: "transparent"
            border.color: Tema.foco
            border.width: 3
        }
    }
}
