import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C6 · Detalle de la alarma (helada del escenario E2)
// v2: origen y posible causa destacados, y un panel «Qué hacer ahora» con
// tres pasos numerados que se marcan con ✓ al hacerlos. Queda claro qué
// significa «Reconocer» y qué viene después.
Rectangle {
    id: pantalla
    property string nombrePantalla: "alarma"
    readonly property var app: ApplicationWindow.window
    readonly property var calefaccion: { var l = Datos.equipos; return Datos.equipo("i2-cal") }
    readonly property bool puedeReconocer: !!app && app.puedeActuar && Datos.heladaSinReconocer
    readonly property bool paso1Hecho: Datos.estadoHelada === "reconocida" || Datos.estadoHelada === "ninguna"
    readonly property bool paso2Hecho: calefaccion !== null && calefaccion.activo
    readonly property var ruta: [
        { t: "Alarmas", ir: function () { app.navegar("alarmas", {}, false) } },
        { t: "Helada · Invernadero 2", ir: null }
    ]
    color: Tema.fondo

    component Paso: RowLayout {
        id: paso
        property int numero: 1
        property string titulo: ""
        property string ayuda: ""
        property bool hecho: false
        property bool actual: false
        default property alias acciones: zonaAcciones.data
        spacing: 12
        Rectangle {
            Layout.alignment: Qt.AlignTop
            implicitWidth: Math.round(34 * Tema.escala)
            implicitHeight: implicitWidth
            radius: width / 2
            color: paso.actual || paso.hecho ? Tema.texto : Tema.superficie
            border.color: Tema.texto
            border.width: 2
            Text { anchors.centerIn: parent; text: paso.hecho ? "✓" : paso.numero; font.pixelSize: Tema.tMedio; font.bold: true; color: paso.actual || paso.hecho ? Tema.superficie : Tema.texto }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            Text { text: paso.titulo; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto; Layout.fillWidth: true; wrapMode: Text.WordWrap }
            Text { text: paso.ayuda; font.pixelSize: Tema.tPeque; color: Tema.textoSuave; Layout.fillWidth: true; wrapMode: Text.WordWrap }
            ColumnLayout { id: zonaAcciones; Layout.fillWidth: true; Layout.topMargin: 4 }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Boton { text: "‹ Volver"; onClicked: pantalla.app.volver() }
            SimboloPrioridad { prioridad: "critica"; parpadea: Datos.estadoHelada === "activa" }
            Text { text: "HELADA · Invernadero 2"; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto }
            Etiqueta { texto: "▲ CRÍTICA"; tipo: "critica" }
            Etiqueta { texto: Datos.textoEstadoHelada().toUpperCase(); tipo: "neutra" }
            Item { Layout.fillWidth: true }
        }

        Text {
            visible: !Datos.heladaVisible
            text: "✓ Esta alarma ya está cerrada. Puede consultarla en el histórico de alarmas."
            font.pixelSize: Tema.tMedio
            color: Tema.texto
        }

        RowLayout {
            visible: Datos.heladaVisible
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tema.margen

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                // Origen
                Tarjeta {
                    Layout.fillWidth: true
                    implicitHeight: origen.implicitHeight + 2 * Tema.margen
                    ColumnLayout {
                        id: origen
                        anchors.fill: parent
                        anchors.margins: Tema.margen
                        spacing: 2
                        Text { text: "ORIGEN"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }
                        Text { text: "Sensor de temperatura interior · Invernadero 2 (tomate)"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
                        RowLayout {
                            spacing: 12
                            Text { text: Datos.formato(Datos.temp2, 1) + " °C"; font.pixelSize: Tema.tGrande; font.bold: true; color: Datos.temp2 < 3 ? Tema.critica : Tema.texto }
                            Text {
                                Layout.fillWidth: true
                                text: "límite 3,0 °C · desde 04:55 · " + (Datos.temp2 < 3 ? "↓ −0,8 °C/h · ≈ 1 h 30 min hasta 0 °C" : "↑ en recuperación")
                                font.pixelSize: Tema.tPeque
                                color: Tema.textoSuave
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
                // Gráfica de las últimas 6 h (estática en el prototipo)
                Tarjeta {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Canvas {
                        id: grafica
                        anchors.fill: parent
                        anchors.margins: 8
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        Connections { target: Tema; function onAltoContrasteChanged() { grafica.requestPaint() } }
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            var w = width, h = height
                            var y = function (t) { return h - 18 - (t + 1) * (h - 28) / 9 }
                            var x = function (i) { return 30 + i * (w - 40) / 12 }
                            ctx.font = "bold 13px sans-serif"
                            for (var t = 0; t <= 8; t += 2) {
                                ctx.fillStyle = String(Tema.textoSuave)
                                ctx.fillText(t.toString(), 6, y(t) + 4)
                                ctx.strokeStyle = String(Tema.rejilla)
                                ctx.lineWidth = 1
                                ctx.beginPath(); ctx.moveTo(30, y(t)); ctx.lineTo(w - 10, y(t)); ctx.stroke()
                            }
                            ctx.strokeStyle = String(Tema.critica)
                            ctx.lineWidth = 2
                            ctx.setLineDash([7, 4])
                            ctx.beginPath(); ctx.moveTo(30, y(3)); ctx.lineTo(w - 10, y(3)); ctx.stroke()
                            ctx.setLineDash([])
                            ctx.fillStyle = String(Tema.critica)
                            ctx.fillText("límite 3,0 °C", 36, y(3) - 6)
                            var datos = [6.8, 6.3, 5.7, 5.0, 4.4, 3.9, 3.4, 2.9, 2.4, 2.0, 1.6, 1.3, 1.2]
                            ctx.strokeStyle = String(Tema.texto)
                            ctx.lineWidth = 3
                            ctx.beginPath()
                            for (var i = 0; i < datos.length; i++) {
                                if (i === 0) ctx.moveTo(x(i), y(datos[i])); else ctx.lineTo(x(i), y(datos[i]))
                            }
                            ctx.stroke()
                            ctx.fillStyle = String(Tema.textoSuave)
                            ctx.fillText("−6 h", 30, h - 2)
                            ctx.fillText("ahora", w - 48, h - 2)
                        }
                    }
                }
                // Posible causa
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: causa.implicitHeight + 2 * Tema.margen
                    radius: 10
                    color: Tema.superficieGris
                    border.color: Tema.texto
                    border.width: 1.5
                    visible: pantalla.calefaccion !== null && pantalla.calefaccion.manual && !pantalla.calefaccion.activo
                    ColumnLayout {
                        id: causa
                        anchors.fill: parent
                        anchors.margins: Tema.margen
                        spacing: 2
                        Text { text: "POSIBLE CAUSA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }
                        Text {
                            text: pantalla.calefaccion ? "Calefacción del invernadero 2: " + Datos.textoEstado(pantalla.calefaccion).toUpperCase()
                                                         + " en MANUAL desde " + pantalla.calefaccion.desde : ""
                            font.pixelSize: Tema.tNormal
                            font.bold: true
                            color: Tema.texto
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // ------------------------------------------------ Qué hacer ahora
            Tarjeta {
                Layout.fillHeight: true
                Layout.preferredWidth: Math.round(340 * Tema.escala)
                border.color: Tema.texto
                border.width: 2
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Tema.margen
                    spacing: 8
                    Text { text: "QUÉ HACER AHORA"; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }

                    Paso {
                        Layout.fillWidth: true
                        numero: 1
                        titulo: "Reconocer la alarma"
                        ayuda: pantalla.paso1Hecho ? "Reconocida por " + Datos.reconocidaPor + " a las " + Datos.horaReconocida
                                                     + ". Los demás saben que usted se ocupa."
                                                   : "Avisa a los demás de que usted se ocupa. No la cierra."
                        hecho: pantalla.paso1Hecho
                        actual: !pantalla.paso1Hecho
                        Boton {
                            visible: !pantalla.paso1Hecho
                            compacto: true
                            Layout.fillWidth: true
                            text: "Reconocer"
                            principal: true
                            enabled: pantalla.puedeReconocer
                            onClicked: Datos.reconocerHelada(pantalla.app.usuario)
                        }
                    }
                    Paso {
                        Layout.fillWidth: true
                        numero: 2
                        titulo: "Encender la calefacción"
                        ayuda: pantalla.paso2Hecho ? "Encendida. La temperatura empezará a subir." : "Está apagada en manual: causa probable."
                        hecho: pantalla.paso2Hecho
                        actual: pantalla.paso1Hecho && !pantalla.paso2Hecho
                        Boton {
                            visible: !pantalla.paso2Hecho
                            compacto: true
                            Layout.fillWidth: true
                            text: "Encender calefacción"
                            principal: pantalla.paso1Hecho
                            enabled: !!pantalla.app && pantalla.app.puedeActuar && pantalla.calefaccion !== null && pantalla.calefaccion.orden === ""
                            onClicked: pantalla.app.pedirOrden("i2-cal", true)
                        }
                    }
                    Paso {
                        Layout.fillWidth: true
                        numero: 3
                        titulo: "Vigilar la temperatura"
                        ayuda: "Se cierra sola al superar 4,0 °C (5 min)."
                        actual: pantalla.paso1Hecho && pantalla.paso2Hecho
                        Boton {
                            compacto: true
                            Layout.fillWidth: true
                            text: "Ver invernadero 2"
                            onClicked: pantalla.app.navegar("detalle", { invernadero: 2 }, true)
                        }
                    }
                    Item { Layout.fillHeight: true }
                    Text {
                        visible: !!pantalla.app && !pantalla.app.puedeActuar
                        text: pantalla.app ? pantalla.app.motivoSoloConsulta : ""
                        font.pixelSize: Tema.tPeque
                        color: Tema.textoSuave
                    }
                }
            }
        }
    }
}
