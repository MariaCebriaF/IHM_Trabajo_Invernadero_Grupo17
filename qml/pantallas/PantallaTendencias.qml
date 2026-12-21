import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C8 · Tendencias (CU-03). Datos de ejemplo de la noche de la helada.
// v2: las variables seleccionadas van en oscuro y las no seleccionadas en gris;
// cada serie tiene color apto para daltónicos, trazo propio y su nombre al
// final de la línea (no hace falta leyenda).
Rectangle {
    id: pantalla
    property string nombrePantalla: "tendencias"
    readonly property var app: ApplicationWindow.window
    readonly property var ruta: [
        { t: "Tendencias", ir: null },
        { t: "Temperatura · 12/01 00:00–08:00", ir: null }
    ]
    color: Tema.fondo

    // Muestras cada 30 min de 00:00 a 08:00 (17 valores); null = sin datos
    readonly property var series: [
        { nombre: "Temp. interior · Inv. 1", corto: "Inv. 1", color: Tema.serie1, trazo: [], valores: [9.5, 9.3, 9.0, 8.7, 8.3, 7.9, 7.6, 7.3, 7.1, 7.0, 6.9, 6.6, 6.2, 5.7, 5.3, 5.0, 4.8] },
        { nombre: "Temp. interior · Inv. 2", corto: "Inv. 2", color: Tema.serie2, trazo: [12, 6], valores: [6.5, 6.2, 5.9, 5.6, 5.3, 5.0, 4.6, 4.2, 3.8, 3.4, 3.0, 2.3, 1.6, 1.2, 2.5, 3.8, 5.0] },
        { nombre: "Temp. interior · Inv. 3", corto: "Inv. 3", color: Tema.serie3, trazo: [2, 5], valores: [8.0, 7.9, 7.8, 7.7, 7.6, 7.5, 7.4, 7.3, 7.2, 7.1, 7.0, null, null, 6.6, 6.6, 6.5, 6.5] },
        { nombre: "Temp. exterior", corto: "Exterior", color: Tema.serieExterior, trazo: [12, 4, 3, 4], valores: [1.0, 0.6, 0.2, -0.2, -0.6, -1.0, -1.3, -1.6, -1.9, -2.1, -2.3, -2.5, -2.6, -2.5, -2.3, -2.0, -1.8] }
    ]
    property var visibles: [true, true, false, true]
    property string seleccion: "Toque la gráfica para ver el valor exacto"
    property string periodo: "Intervalo"

    function hora(i) {
        var m = i * 30
        var h = Math.floor(m / 60)
        return (h < 10 ? "0" : "") + h + ":" + (m % 60 === 0 ? "00" : "30")
    }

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
            Layout.preferredWidth: Math.round(300 * Tema.escala)
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tema.margen
                spacing: 4
                Text { text: "VARIABLES"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
                Repeater {
                    model: pantalla.series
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
                Text { text: "Otras variables: humedad del aire, humedad del suelo, radiación (no incluidas en el prototipo)"; font.pixelSize: Tema.tPeque; color: Tema.textoSuave; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Text { text: "PERIODO"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.topMargin: 6 }
                Flow {
                    Layout.fillWidth: true
                    spacing: 4
                    Repeater {
                        model: ["1 h", "24 h", "7 días", "Intervalo"]
                        delegate: Boton {
                            required property string modelData
                            compacto: true
                            text: modelData
                            seleccionado: pantalla.periodo === modelData
                            onClicked: pantalla.periodo = modelData
                        }
                    }
                }
                Text { text: "12/01 00:00 → 12/01 08:00"; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.topMargin: 4 }
                Item { Layout.fillHeight: true }
                Boton {
                    Layout.fillWidth: true
                    principal: true
                    text: "Exportar CSV"
                    onClicked: pantalla.app.avisar("Se exportaría «temperaturas_2026-01-12.csv» con una columna de fecha y hora y una por variable, con las unidades en la cabecera. En el prototipo no se genera el fichero.")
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
                Text { text: "Temperatura (°C) · 12/01 00:00–08:00"; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }

                Canvas {
                    id: lienzo
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    readonly property real tMin: -4
                    readonly property real tMax: 12
                    readonly property int dcha: Math.round(84 * Tema.escala)   // hueco para los nombres
                    function xDe(i) { return 40 + i * (width - 40 - dcha) / 16 }
                    function yDe(t) { return height - 24 - (t - tMin) * (height - 40) / (tMax - tMin) }
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                    Connections { target: Tema; function onAltoContrasteChanged() { lienzo.requestPaint() } }
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        var fuente = Math.round(13 * Tema.escala)
                        ctx.font = "bold " + fuente + "px sans-serif"
                        var x1 = width - dcha
                        for (var t = tMin; t <= tMax; t += 2) {
                            ctx.strokeStyle = String(Tema.rejilla); ctx.lineWidth = 1
                            ctx.beginPath(); ctx.moveTo(40, yDe(t)); ctx.lineTo(x1, yDe(t)); ctx.stroke()
                            ctx.fillStyle = String(Tema.textoSuave); ctx.fillText(t.toString(), 8, yDe(t) + 4)
                        }
                        for (var h = 0; h <= 16; h += 4) ctx.fillText(pantalla.hora(h), xDe(h) - 18, height - 6)
                        // Límite de helada
                        ctx.strokeStyle = String(Tema.critica); ctx.setLineDash([8, 5]); ctx.lineWidth = 2
                        ctx.beginPath(); ctx.moveTo(40, yDe(3)); ctx.lineTo(x1, yDe(3)); ctx.stroke()
                        ctx.setLineDash([])
                        ctx.fillStyle = String(Tema.critica); ctx.fillText("límite de helada 3,0 °C", 46, yDe(3) - 7)
                        // Series: color + trazo + nombre al final (RNF-03)
                        var etiquetas = []
                        for (var s = 0; s < pantalla.series.length; s++) {
                            if (!pantalla.visibles[s]) continue
                            var serie = pantalla.series[s]
                            ctx.setLineDash(serie.trazo); ctx.strokeStyle = String(serie.color); ctx.lineWidth = 3
                            ctx.lineCap = serie.trazo.length === 2 && serie.trazo[0] < 4 ? "round" : "butt"
                            var abierto = false, ultimo = null
                            ctx.beginPath()
                            for (var i = 0; i < serie.valores.length; i++) {
                                var v = serie.valores[i]
                                if (v === null) { abierto = false; continue }   // hueco sin datos
                                if (!abierto) { ctx.moveTo(xDe(i), yDe(v)); abierto = true }
                                else ctx.lineTo(xDe(i), yDe(v))
                                ultimo = v
                            }
                            ctx.stroke()
                            if (ultimo !== null) etiquetas.push({ y: yDe(ultimo), t: serie.corto, c: String(serie.color) })
                        }
                        ctx.setLineDash([])
                        // Nombres al final de cada línea, separados si coinciden
                        etiquetas.sort(function (a, b) { return a.y - b.y })
                        for (var k = 1; k < etiquetas.length; k++)
                            if (etiquetas[k].y - etiquetas[k - 1].y < fuente + 4) etiquetas[k].y = etiquetas[k - 1].y + fuente + 4
                        for (var e = 0; e < etiquetas.length; e++) {
                            ctx.fillStyle = etiquetas[e].c
                            ctx.fillText(etiquetas[e].t, x1 + 8, etiquetas[e].y + 5)
                        }
                        // Eventos: alarma 04:55 (triángulo) y acción manual 06:23 (círculo)
                        var xa = xDe(9.83), ya = yDe(3)
                        ctx.strokeStyle = String(Tema.critica); ctx.lineWidth = 2; ctx.fillStyle = String(Tema.superficie)
                        ctx.beginPath(); ctx.moveTo(xa, ya + 6); ctx.lineTo(xa + 9, ya + 21); ctx.lineTo(xa - 9, ya + 21); ctx.closePath(); ctx.fill(); ctx.stroke()
                        ctx.fillStyle = String(Tema.critica); ctx.fillText("alarma 04:55", xa - 40, ya + 38)
                        var xb = xDe(12.77), yb = yDe(1.3)
                        ctx.fillStyle = String(Tema.texto); ctx.beginPath(); ctx.arc(xb, yb + 20, 7, 0, 2 * Math.PI); ctx.fill()
                        ctx.fillText("acción 06:23", xb - 40, yb + 46)
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: function (raton) {
                            var i = Math.round((raton.x - 40) * 16 / (lienzo.width - 40 - lienzo.dcha))
                            if (i < 0 || i > 16) return
                            if (Math.abs(raton.x - lienzo.xDe(12.77)) < 14 && raton.y > lienzo.yDe(1.3)) {
                                pantalla.seleccion = "06:23 · Calefacción del invernadero 2 encendida en manual (Amparo F.) · temperatura 1,4 °C"
                                return
                            }
                            var partes = []
                            for (var s = 0; s < pantalla.series.length; s++) {
                                if (!pantalla.visibles[s]) continue
                                var v = pantalla.series[s].valores[i]
                                partes.push(pantalla.series[s].corto + ": " + (v === null ? "sin datos" : Datos.formato(v, 1) + " °C"))
                            }
                            pantalla.seleccion = pantalla.hora(i) + " · " + partes.join(" · ")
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
