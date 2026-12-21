import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Invernadero

// C6 · Detalle de una alarma (helada, calor, sensor sin datos, bomba averiada
// o corte de agua). Origen y posible causa destacados, y el panel «Qué hacer
// ahora» con tres pasos numerados que se marcan con ✓ al hacerlos.
// Entrega 5: los datos y la gráfica vienen de Sistema (C++).
Rectangle {
    id: pantalla
    property string nombrePantalla: "alarma"
    property string alarmaId: ""
    readonly property var app: ApplicationWindow.window

    // Se busca en cada actualización; si ya no está, es que se ha cerrado
    readonly property var a: Datos.alarma(alarmaId)
    property var ultima: null
    onAChanged: if (a !== null) ultima = a
    readonly property var d: a !== null ? a : ultima
    readonly property bool abierta: a !== null
    readonly property var paso: d ? d.paso : ({})
    readonly property var equipoPaso: paso.equipo ? Datos.equipo(paso.equipo) : null
    readonly property bool conGrafica: d !== null && (d.tipo === "helada" || d.tipo === "calor")
    readonly property var datosInv: d && d.inv > 0 ? Datos.invernaderos[d.inv - 1] : null
    readonly property real limite: !datosInv ? 0 : (d.tipo === "calor" ? datosInv.limiteMax : datosInv.limiteHelada)
    readonly property bool puedeReconocer: !!app && app.puedeActuar && abierta && a.sinReconocer
    readonly property bool paso1Hecho: !abierta || a.estado === "reconocida"
    readonly property bool paso2Hecho: paso.hecho === true
    readonly property var ruta: [
        { t: "Alarmas", ir: function () { app.navegar("alarmas", {}, false) } },
        { t: d ? d.que + (d.inv > 0 ? " · Invernadero " + d.inv : "") : "Alarma", ir: null }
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
            Text { text: paso.ayuda; font.pixelSize: Tema.tPeque; color: Tema.textoSuave; Layout.fillWidth: true; wrapMode: Text.WordWrap; maximumLineCount: 4; elide: Text.ElideRight }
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
            SimboloPrioridad {
                prioridad: pantalla.d ? pantalla.d.prioridad : "critica"
                parpadea: pantalla.abierta && pantalla.a.estado === "activa"
            }
            Text {
                text: pantalla.d ? pantalla.d.titulo : ""
                font.pixelSize: Tema.tTitulo
                font.bold: true
                color: Tema.texto
                elide: Text.ElideRight
                Layout.maximumWidth: Math.round(pantalla.width * 0.55)
            }
            Etiqueta { texto: pantalla.d ? pantalla.d.etiqueta : ""; tipo: pantalla.d ? pantalla.d.prioridad : "neutra" }
            Etiqueta { texto: pantalla.abierta ? pantalla.a.textoEstado.toUpperCase() : "CERRADA"; tipo: "neutra" }
            Item { Layout.fillWidth: true }
        }

        Text {
            visible: !pantalla.abierta
            text: "✓ Esta alarma ya está cerrada. Puede consultarla en el histórico de alarmas."
            font.pixelSize: Tema.tMedio
            color: Tema.texto
        }

        RowLayout {
            visible: pantalla.abierta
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
                        Text { text: pantalla.d ? pantalla.d.origenLargo : ""; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.fillWidth: true; elide: Text.ElideRight }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12
                            Text {
                                text: pantalla.conGrafica && pantalla.datosInv ? Datos.formato(pantalla.datosInv.temp, 1) + " °C"
                                                                               : (pantalla.d ? pantalla.d.valor : "")
                                font.pixelSize: pantalla.conGrafica ? Tema.tGrande : Tema.tTitulo
                                font.bold: true
                                color: pantalla.abierta && pantalla.a.estado === "activa" && pantalla.d.prioridad === "critica" ? Tema.critica : Tema.texto
                            }
                            Text {
                                Layout.fillWidth: true
                                text: {
                                    if (!pantalla.d) return ""
                                    var t = "desde " + pantalla.d.desde
                                    if (pantalla.conGrafica && pantalla.datosInv) {
                                        var v = pantalla.datosInv.tendencia
                                        t = "límite " + Datos.formato(pantalla.limite, 1) + " °C · " + t + " · "
                                            + (Math.abs(v) < 0.2 ? "estable" : (v < 0 ? "↓ " : "↑ +") + Datos.formato(v, 1) + " °C/h")
                                    }
                                    return t
                                }
                                font.pixelSize: Tema.tPeque
                                color: Tema.textoSuave
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }

                // Gráfica de las últimas 6 h (alarmas de temperatura)
                Tarjeta {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: pantalla.conGrafica
                    Canvas {
                        id: grafica
                        anchors.fill: parent
                        anchors.margins: 8
                        property var puntos: []
                        function actualizar() {
                            if (!pantalla.conGrafica || !pantalla.d) return
                            puntos = Sistema.serie("temperatura", pantalla.d.inv, 360)
                            requestPaint()
                        }
                        Component.onCompleted: actualizar()
                        Connections { target: Sistema; function onDatosCambiados() { grafica.actualizar() } }
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        Connections { target: Tema; function onAltoContrasteChanged() { grafica.requestPaint() } }
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            if (puntos.length < 2) return
                            var w = width, h = height
                            var min = pantalla.limite, max = pantalla.limite
                            for (var i = 0; i < puntos.length; i++) { min = Math.min(min, puntos[i].v); max = Math.max(max, puntos[i].v) }
                            min = Math.floor(min - 1); max = Math.ceil(max + 1)
                            var paso = max - min > 12 ? 4 : 2
                            var t0 = puntos[0].t, t1 = puntos[puntos.length - 1].t
                            var y = function (t) { return h - 18 - (t - min) * (h - 28) / (max - min) }
                            var x = function (t) { return 34 + (t - t0) * (w - 44) / Math.max(1, t1 - t0) }
                            ctx.font = "bold " + Math.round(13 * Tema.escala) + "px sans-serif"
                            for (var g = Math.ceil(min / paso) * paso; g <= max; g += paso) {
                                ctx.fillStyle = String(Tema.textoSuave)
                                ctx.fillText(Datos.formato(g, 0), 2, y(g) + 4)
                                ctx.strokeStyle = String(Tema.rejilla)
                                ctx.lineWidth = 1
                                ctx.beginPath(); ctx.moveTo(34, y(g)); ctx.lineTo(w - 10, y(g)); ctx.stroke()
                            }
                            ctx.strokeStyle = String(Tema.critica)
                            ctx.lineWidth = 2
                            ctx.setLineDash([7, 4])
                            ctx.beginPath(); ctx.moveTo(34, y(pantalla.limite)); ctx.lineTo(w - 10, y(pantalla.limite)); ctx.stroke()
                            ctx.setLineDash([])
                            ctx.fillStyle = String(Tema.critica)
                            ctx.fillText("límite " + Datos.formato(pantalla.limite, 1) + " °C", 40, y(pantalla.limite) - 6)
                            ctx.strokeStyle = String(Tema.texto)
                            ctx.lineWidth = 3
                            ctx.beginPath()
                            for (var k = 0; k < puntos.length; k++) {
                                if (k === 0) ctx.moveTo(x(puntos[k].t), y(puntos[k].v)); else ctx.lineTo(x(puntos[k].t), y(puntos[k].v))
                            }
                            ctx.stroke()
                            ctx.fillStyle = String(Tema.textoSuave)
                            ctx.fillText("−6 h", 34, h - 2)
                            ctx.fillText("ahora " + Datos.hora, w - 100, h - 2)
                        }
                    }
                }

                // Qué está pasando (alarmas sin gráfica)
                Tarjeta {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: !pantalla.conGrafica
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Tema.margen
                        spacing: 6
                        Text { text: "QUÉ SIGNIFICA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            font.pixelSize: Tema.tNormal
                            color: Tema.texto
                            text: {
                                if (!pantalla.d) return ""
                                switch (pantalla.d.tipo) {
                                case "sensor": return "El sensor de humedad del suelo del sector " + pantalla.d.sector
                                                      + " no envía datos. El último valor conocido no es fiable."
                                case "bomba": return "La bomba " + pantalla.d.inv + " no puede arrancar: el variador indica avería."
                                case "agua": return "No hay presión en la red de riego. Ninguna bomba puede regar."
                                default: return ""
                                }
                            }
                        }
                        Text { text: "AFECTA A"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.topMargin: 6 }
                        Repeater {
                            model: pantalla.d ? Datos.programas.filter(function (p) {
                                if (pantalla.d.tipo === "agua") return p.estado === "Activo"
                                if (pantalla.d.tipo === "bomba") return p.inv === pantalla.d.inv && p.estado === "Activo"
                                return p.inv === pantalla.d.inv && p.sector === pantalla.d.sector
                            }) : []
                            delegate: Text {
                                required property var modelData
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                font.pixelSize: Tema.tNormal
                                color: Tema.texto
                                text: "• Riego inv. " + modelData.inv + " · sector " + modelData.sector + " · " + modelData.proximo.toLowerCase()
                                      + (pantalla.d.tipo === "sensor" && modelData.condicion ? " · no se hará" : "")
                            }
                        }
                        Item { Layout.fillHeight: true }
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
                    visible: pantalla.d !== null && pantalla.d.causa !== ""
                    ColumnLayout {
                        id: causa
                        anchors.fill: parent
                        anchors.margins: Tema.margen
                        spacing: 2
                        Text { text: "POSIBLE CAUSA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }
                        Text {
                            text: pantalla.d ? pantalla.d.causa : ""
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
                        ayuda: pantalla.paso1Hecho && pantalla.abierta
                               ? "Reconocida por " + pantalla.a.reconocidaPor + " a las " + pantalla.a.horaReconocida + ". Los demás saben que usted se ocupa."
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
                            onClicked: Datos.reconocer(pantalla.alarmaId, pantalla.app.usuario)
                        }
                    }
                    Paso {
                        Layout.fillWidth: true
                        numero: 2
                        titulo: pantalla.paso.titulo || ""
                        ayuda: pantalla.paso.ayuda || ""
                        hecho: pantalla.paso2Hecho
                        actual: pantalla.paso1Hecho && !pantalla.paso2Hecho
                        Boton {
                            visible: !pantalla.paso2Hecho
                            compacto: true
                            Layout.fillWidth: true
                            text: pantalla.paso.boton || ""
                            principal: pantalla.paso1Hecho && pantalla.equipoPaso !== null
                            enabled: pantalla.equipoPaso === null
                                     || (!!pantalla.app && pantalla.app.puedeActuar && pantalla.equipoPaso.orden === "")
                            onClicked: {
                                if (pantalla.equipoPaso !== null) pantalla.app.pedirOrden(pantalla.equipoPaso.id, pantalla.paso.activar)
                                else pantalla.app.navegar("riego", { invernadero: Math.max(1, pantalla.d.inv) }, true)
                            }
                        }
                    }
                    Paso {
                        Layout.fillWidth: true
                        numero: 3
                        titulo: "Vigilar"
                        ayuda: pantalla.d ? pantalla.d.cierre : ""
                        actual: pantalla.paso1Hecho && pantalla.paso2Hecho
                        Boton {
                            visible: pantalla.d !== null && pantalla.d.inv > 0
                            compacto: true
                            Layout.fillWidth: true
                            text: pantalla.d ? "Ver invernadero " + pantalla.d.inv : ""
                            onClicked: pantalla.app.navegar("detalle", { invernadero: pantalla.d.inv }, true)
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
