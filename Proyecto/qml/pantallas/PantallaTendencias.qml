import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Invernadero

// C8 · Tendencias (CU-03). Entrega 5: datos reales del simulador, guardados
// por Sistema una vez por minuto simulado (hasta 3 días).
// Las variables seleccionadas van en oscuro y las no seleccionadas en gris;
// cada serie tiene color apto para daltónicos, trazo propio y su nombre al
// final de la línea (no hace falta leyenda). Marcas: ▲ alarma, ● acción manual.
Rectangle {
    id: pantalla
    property string nombrePantalla: "tendencias"
    property string magnitud: "temperatura"   // "temperatura" | "humedad"
    readonly property var app: ApplicationWindow.window
    readonly property string unidad: magnitud === "humedad" ? "%" : "°C"
    readonly property var periodos: [ { t: "1 h", min: 60 }, { t: "6 h", min: 360 }, { t: "24 h", min: 1440 }, { t: "3 días", min: 4320 } ]
    property int minutos: 360
    readonly property var ruta: [
        { t: "Tendencias", ir: null },
        { t: (magnitud === "humedad" ? "Humedad del aire" : "Temperatura") + " · últimas "
             + periodos.filter(function (p) { return p.min === minutos })[0].t, ir: null }
    ]
    color: Tema.fondo

    // inv 0 = exterior
    readonly property var definicion: [
        { inv: 1, nombre: "Interior · Inv. 1", corto: "Inv. 1", color: Tema.serie1, trazo: [] },
        { inv: 2, nombre: "Interior · Inv. 2", corto: "Inv. 2", color: Tema.serie2, trazo: [12, 6] },
        { inv: 3, nombre: "Interior · Inv. 3", corto: "Inv. 3", color: Tema.serie3, trazo: [2, 5] },
        { inv: 0, nombre: "Exterior", corto: "Exterior", color: Tema.serieExterior, trazo: [12, 4, 3, 4] }
    ]
    property var visibles: [true, true, true, true]
    property var series: []      // [[{t, v}], ...] en el orden de «definicion»
    property var marcas: []
    property string seleccion: "Toque la gráfica para ver el valor exacto"

    function cargar() {
        var l = []
        for (var i = 0; i < definicion.length; i++) l.push(Sistema.serie(magnitud, definicion[i].inv, minutos))
        series = l
        marcas = Sistema.eventos(minutos)
        lienzo.requestPaint()
    }
    onMagnitudChanged: cargar()
    onMinutosChanged: cargar()
    Component.onCompleted: cargar()
    Connections { target: Sistema; function onDatosCambiados() { pantalla.cargar() } }

    function horaDe(ms) { return Qt.formatDateTime(new Date(ms), minutos > 1440 ? "dd/MM hh:mm" : "hh:mm") }

    // Muestra del trazo de cada serie junto a su casilla
    component MuestraTrazo: Canvas {
        id: muestra
        property color colorLinea: "black"
        property var trazo: []
        property bool activa: true
        implicitWidth: Math.round(44 * Tema.escala)
        implicitHeight: 14
        onActivaChanged: requestPaint()
        onColorLineaChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = String(activa ? colorLinea : Tema.deshabilitado)
            ctx.lineWidth = 3
            ctx.setLineDash(trazo)
            ctx.beginPath(); ctx.moveTo(2, height / 2); ctx.lineTo(width - 2, height / 2); ctx.stroke()
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: Tema.margen

        Tarjeta {
            Layout.fillHeight: true
            Layout.preferredWidth: Math.round(290 * Tema.escala)
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tema.margen
                spacing: 4
                Text { text: "MAGNITUD"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
                RowLayout {
                    spacing: 4
                    Boton { compacto: true; text: "Temperatura"; seleccionado: pantalla.magnitud === "temperatura"; onClicked: pantalla.magnitud = "temperatura" }
                    Boton { compacto: true; text: "Humedad"; seleccionado: pantalla.magnitud === "humedad"; onClicked: pantalla.magnitud = "humedad" }
                }
                Text { text: "VARIABLES"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.topMargin: 6 }
                Repeater {
                    model: pantalla.definicion
                    delegate: RowLayout {
                        id: filaSerie
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        CasillaVerificacion {
                            Layout.fillWidth: true
                            text: filaSerie.modelData.nombre
                            atenuada: true
                            font.pixelSize: Tema.tPeque
                            checked: pantalla.visibles[filaSerie.index]
                            onToggled: {
                                var v = pantalla.visibles.slice()
                                v[filaSerie.index] = checked
                                pantalla.visibles = v
                                lienzo.requestPaint()
                            }
                        }
                        MuestraTrazo { colorLinea: filaSerie.modelData.color; trazo: filaSerie.modelData.trazo; activa: pantalla.visibles[filaSerie.index] }
                    }
                }
                Text { text: "PERIODO"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.topMargin: 6 }
                Flow {
                    Layout.fillWidth: true
                    spacing: 4
                    Repeater {
                        model: pantalla.periodos
                        delegate: Boton {
                            required property var modelData
                            compacto: true
                            text: modelData.t
                            seleccionado: pantalla.minutos === modelData.min
                            onClicked: pantalla.minutos = modelData.min
                        }
                    }
                }
                Item { Layout.fillHeight: true }
                Boton {
                    Layout.fillWidth: true
                    principal: true
                    text: "Exportar CSV"
                    onClicked: {
                        var ruta = Sistema.exportarCsv(pantalla.magnitud, pantalla.minutos)
                        pantalla.app.avisar(ruta !== "" ? "Datos exportados a:\n" + ruta + "\n\nUna fila por minuto; columnas separadas por «;» y unidades en la cabecera."
                                                         : "No se ha podido crear el fichero CSV.")
                    }
                }
            }
        }

        Tarjeta {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tema.margen
                spacing: 8
                Text {
                    text: (pantalla.magnitud === "humedad" ? "Humedad del aire (%)" : "Temperatura (°C)") + " · hasta las " + Datos.hora
                    font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto
                }

                Canvas {
                    id: lienzo
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    readonly property int izq: Math.round(40 * Tema.escala)
                    readonly property int dcha: Math.round(84 * Tema.escala)   // hueco para los nombres
                    property real vMin: 0
                    property real vMax: 1
                    property real t0: 0
                    property real t1: 1
                    function xDe(t) { return izq + (t - t0) * (width - izq - dcha) / Math.max(1, t1 - t0) }
                    function yDe(v) { return height - 30 - (v - vMin) * (height - 46) / Math.max(0.1, vMax - vMin) }
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                    Connections { target: Tema; function onAltoContrasteChanged() { lienzo.requestPaint() } }
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        var s = pantalla.series
                        if (s.length === 0 || s[0].length < 2) return
                        // Escalas
                        var mn = 1e9, mx = -1e9
                        for (var i = 0; i < s.length; i++) {
                            if (!pantalla.visibles[i]) continue
                            for (var k = 0; k < s[i].length; k++) { mn = Math.min(mn, s[i][k].v); mx = Math.max(mx, s[i][k].v) }
                        }
                        if (mn > mx) { mn = 0; mx = 1 }
                        var paso = (mx - mn) > 30 ? 10 : (mx - mn) > 12 ? 4 : 2
                        vMin = Math.floor(mn / paso) * paso - (pantalla.magnitud === "temperatura" ? 0 : 0)
                        vMax = Math.ceil(mx / paso) * paso
                        if (vMax - vMin < paso) vMax = vMin + paso
                        t0 = s[0][0].t
                        t1 = s[0][s[0].length - 1].t
                        var fuente = Math.round(13 * Tema.escala)
                        ctx.font = "bold " + fuente + "px sans-serif"
                        var x1 = width - dcha
                        for (var g = vMin; g <= vMax + 0.001; g += paso) {
                            ctx.strokeStyle = String(Tema.rejilla); ctx.lineWidth = 1
                            ctx.beginPath(); ctx.moveTo(izq, yDe(g)); ctx.lineTo(x1, yDe(g)); ctx.stroke()
                            ctx.fillStyle = String(Tema.textoSuave); ctx.fillText(Datos.formato(g, 0), 4, yDe(g) + 4)
                        }
                        for (var h = 0; h <= 4; h++) {
                            var th = t0 + (t1 - t0) * h / 4
                            ctx.fillText(pantalla.horaDe(th), xDe(th) - (h === 4 ? 48 : h === 0 ? 0 : 22), height - 8)
                        }
                        // Límite de helada (solo temperatura): el más alto de los tres
                        if (pantalla.magnitud === "temperatura") {
                            var lh = Math.max.apply(null, Datos.invernaderos.map(function (d) { return d.limiteHelada }))
                            if (lh > vMin && lh < vMax) {
                                ctx.strokeStyle = String(Tema.critica); ctx.setLineDash([8, 5]); ctx.lineWidth = 2
                                ctx.beginPath(); ctx.moveTo(izq, yDe(lh)); ctx.lineTo(x1, yDe(lh)); ctx.stroke()
                                ctx.setLineDash([])
                                ctx.fillStyle = String(Tema.critica); ctx.fillText("límite de helada " + Datos.formato(lh, 1) + " °C", izq + 6, yDe(lh) - 7)
                            }
                        }
                        // Series: color + trazo + nombre al final (RNF-03)
                        var etiquetas = []
                        for (var n = 0; n < s.length; n++) {
                            if (!pantalla.visibles[n] || s[n].length === 0) continue
                            var def = pantalla.definicion[n]
                            ctx.setLineDash(def.trazo); ctx.strokeStyle = String(def.color); ctx.lineWidth = 3
                            ctx.lineCap = def.trazo.length === 2 && def.trazo[0] < 4 ? "round" : "butt"
                            ctx.beginPath()
                            for (var p = 0; p < s[n].length; p++) {
                                if (p === 0) ctx.moveTo(xDe(s[n][p].t), yDe(s[n][p].v))
                                else ctx.lineTo(xDe(s[n][p].t), yDe(s[n][p].v))
                            }
                            ctx.stroke()
                            etiquetas.push({ y: yDe(s[n][s[n].length - 1].v), t: def.corto, c: String(def.color) })
                        }
                        ctx.setLineDash([])
                        etiquetas.sort(function (a, b) { return a.y - b.y })
                        for (var e = 1; e < etiquetas.length; e++)
                            if (etiquetas[e].y - etiquetas[e - 1].y < fuente + 4) etiquetas[e].y = etiquetas[e - 1].y + fuente + 4
                        for (var q = 0; q < etiquetas.length; q++) {
                            ctx.fillStyle = etiquetas[q].c
                            ctx.fillText(etiquetas[q].t, x1 + 8, etiquetas[q].y + 5)
                        }
                        // Marcas de eventos en la franja inferior: ▲ alarma, ● acción manual
                        var yb = height - 26
                        for (var m = 0; m < pantalla.marcas.length; m++) {
                            var ev = pantalla.marcas[m]
                            if (ev.t < t0) continue
                            var xm = xDe(ev.t)
                            if (ev.clase === "alarma") {
                                ctx.strokeStyle = String(Tema.critica); ctx.lineWidth = 2; ctx.fillStyle = String(Tema.superficie)
                                ctx.beginPath(); ctx.moveTo(xm, yb - 14); ctx.lineTo(xm + 7, yb - 2); ctx.lineTo(xm - 7, yb - 2); ctx.closePath(); ctx.fill(); ctx.stroke()
                            } else {
                                ctx.fillStyle = String(Tema.texto)
                                ctx.beginPath(); ctx.arc(xm, yb - 8, 6, 0, 2 * Math.PI); ctx.fill()
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: function (raton) {
                            var s = pantalla.series
                            if (s.length === 0 || s[0].length < 2) return
                            // ¿Marca de evento cerca?
                            if (raton.y > lienzo.height - 44) {
                                for (var m = 0; m < pantalla.marcas.length; m++) {
                                    var ev = pantalla.marcas[m]
                                    if (Math.abs(lienzo.xDe(ev.t) - raton.x) < 10) {
                                        pantalla.seleccion = ev.hora + " · " + ev.texto + (ev.usuario !== "sistema" ? " (" + ev.usuario + ")" : "")
                                        return
                                    }
                                }
                            }
                            var t = lienzo.t0 + (raton.x - lienzo.izq) * (lienzo.t1 - lienzo.t0) / (lienzo.width - lienzo.izq - lienzo.dcha)
                            var partes = []
                            for (var n = 0; n < s.length; n++) {
                                if (!pantalla.visibles[n] || s[n].length === 0) continue
                                var mejor = s[n][0]
                                for (var k = 1; k < s[n].length; k++) if (Math.abs(s[n][k].t - t) < Math.abs(mejor.t - t)) mejor = s[n][k]
                                partes.push(pantalla.definicion[n].corto + ": " + Datos.formato(mejor.v, pantalla.magnitud === "humedad" ? 0 : 1) + " " + pantalla.unidad)
                            }
                            pantalla.seleccion = pantalla.horaDe(t) + " · " + partes.join(" · ")
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(40 * Tema.escala)
                    radius: Tema.radio
                    color: Tema.superficieGris
                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: Tema.margen
                        verticalAlignment: Text.AlignVCenter
                        text: pantalla.seleccion
                        font.pixelSize: Tema.tNormal
                        color: Tema.texto
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
