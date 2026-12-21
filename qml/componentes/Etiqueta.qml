import QtQuick

// Etiqueta de estado o prioridad: siempre símbolo + palabra + color.
// tipo: "critica" | "alta" | "media" | "info" | "manual" | "auto" | "sindatos" | "neutra"
// relleno: false = solo borde y texto del color (para filas con fondo de color)
Rectangle {
    id: etiqueta
    property string texto: ""
    property string tipo: "neutra"
    property bool relleno: true

    readonly property color colorRelleno: tipo === "critica" ? Tema.critica : tipo === "alta" ? Tema.altaRelleno
                                         : tipo === "media" ? Tema.mediaRelleno : tipo === "info" ? Tema.info
                                         : tipo === "manual" ? Tema.manual : Tema.superficie
    readonly property color colorSobre: tipo === "critica" ? Tema.sobreCritica : tipo === "alta" ? Tema.sobreAlta
                                       : tipo === "media" ? Tema.sobreMedia : tipo === "info" ? Tema.sobreInfo
                                       : tipo === "manual" ? Tema.sobreManual
                                       : tipo === "sindatos" ? Tema.textoSuave : Tema.texto
    readonly property color colorLinea: tipo === "critica" ? Tema.critica : tipo === "alta" ? Tema.alta
                                       : tipo === "media" ? Tema.media : tipo === "info" ? Tema.info : Tema.texto
    readonly property bool conRelleno: relleno && tipo !== "auto" && tipo !== "sindatos" && tipo !== "neutra"

    implicitHeight: Math.round(30 * Tema.escala)
    implicitWidth: rotulo.implicitWidth + Math.round(24 * Tema.escala)
    radius: height / 2
    color: conRelleno ? colorRelleno : Tema.superficie
    border.color: conRelleno ? colorRelleno : (relleno ? Tema.borde : colorLinea)
    border.width: tipo === "sindatos" ? 0 : 2

    // Borde discontinuo para datos no fiables
    Canvas {
        id: discontinuo
        anchors.fill: parent
        visible: etiqueta.tipo === "sindatos"
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Connections { target: Tema; function onAltoContrasteChanged() { discontinuo.requestPaint() } }
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.setLineDash([3, 2])
            ctx.strokeStyle = String(Tema.borde)
            ctx.lineWidth = 2
            ctx.beginPath()
            ctx.roundedRect(1, 1, width - 2, height - 2, height / 2 - 1, height / 2 - 1)
            ctx.stroke()
        }
    }

    Text {
        id: rotulo
        anchors.centerIn: parent
        text: etiqueta.texto
        font.pixelSize: Tema.tPeque
        font.bold: true
        color: etiqueta.conRelleno ? etiqueta.colorSobre : (etiqueta.relleno ? etiqueta.colorSobre : etiqueta.colorLinea)
    }
}
