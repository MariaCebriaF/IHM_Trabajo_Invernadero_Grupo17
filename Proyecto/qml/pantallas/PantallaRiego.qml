import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Invernadero

// C9 · Programación del riego (CU-04)
// v2: barra de humedad del suelo con la línea del mínimo (explica por qué
// importa el valor), estados con símbolo, aviso de duraciones raras y
// resumen del próximo riego.
Rectangle {
    id: pantalla
    property string nombrePantalla: "riego"
    property int invernadero: 3
    readonly property var app: ApplicationWindow.window
    readonly property bool puedeEditar: !!app && app.esExperto
    readonly property var ruta: [
        { t: "Riego", ir: null },
        { t: "Invernadero " + invernadero + " · " + Datos.invernaderos[invernadero - 1].cultivo, ir: null }
    ]
    color: Tema.fondo

    readonly property var lista: Datos.programas.filter(function (p) { return p.inv === invernadero })

    function simboloEstado(e) { return e === "Activo" ? "▶ " : e === "Suspendido" ? "‖ " : "○ " }

    function cambiarEstado(p) {
        var activar = p.estado !== "Activo"
        app.confirmar({
            titulo: activar ? "Activar programa" : "Suspender programa",
            texto: "Invernadero " + p.inv + " · Sector " + p.sector + ": " + (activar ? "activar" : "suspender"),
            ahora: pantalla.simboloEstado(p.estado) + p.estado,
            despues: activar ? "▶ Activo" : "‖ Suspendido",
            puntos: activar ? ["Se regará según: " + Datos.textoPrograma(p) + "."]
                            : ["El programa se conserva, pero no se hará ningún riego hasta que lo active."],
            aviso: activar && Datos.duracionAtipica(p) ? p.duracion + " min es mucho más de lo habitual para "
                                                          + Datos.invernaderos[p.inv - 1].cultivo.toLowerCase() + " (" + Datos.duracionHabitual(p.inv) + ")." : "",
            boton: activar ? "▶ Activar" : "‖ Suspender",
            paso: activar ? "Activar" : "Suspender",
            alAceptar: function () {
                Datos.guardarPrograma(p.inv, p.sector, { estado: activar ? "Activo" : "Suspendido" }, app.usuario)
            }
        })
    }

    readonly property int cSector: Math.round(50 * Tema.escala)
    readonly property int cHumedad: Math.round(170 * Tema.escala)
    readonly property int cEstado: Math.round(116 * Tema.escala)
    readonly property int cProximo: Math.round(112 * Tema.escala)
    readonly property int cBotones: Math.round(214 * Tema.escala)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: [1, 2, 3]
                delegate: Boton {
                    required property int modelData
                    text: "Inv. " + modelData
                    seleccionado: pantalla.invernadero === modelData
                    onClicked: pantalla.invernadero = modelData
                }
            }
            Item { Layout.fillWidth: true }
            Text {
                visible: !pantalla.puedeEditar
                text: "Solo el Experto puede cambiar los programas"
                font.pixelSize: Tema.tPeque
                color: Tema.textoSuave
            }
        }

        Tarjeta {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tema.margen
                spacing: 0
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text { text: "SECTOR"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cSector; Layout.minimumWidth: pantalla.cSector; Layout.maximumWidth: pantalla.cSector }
                    Text { text: "HUMEDAD DEL SUELO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cHumedad; Layout.minimumWidth: pantalla.cHumedad; Layout.maximumWidth: pantalla.cHumedad; elide: Text.ElideRight }
                    Text { text: "PROGRAMA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.fillWidth: true; Layout.preferredWidth: 1 }
                    Text { text: "ESTADO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cEstado; Layout.minimumWidth: pantalla.cEstado; Layout.maximumWidth: pantalla.cEstado }
                    Text { text: "PRÓXIMO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cProximo; Layout.minimumWidth: pantalla.cProximo; Layout.maximumWidth: pantalla.cProximo }
                    Item { Layout.preferredWidth: pantalla.cBotones; Layout.minimumWidth: pantalla.cBotones; Layout.maximumWidth: pantalla.cBotones }
                }
                Rectangle { Layout.fillWidth: true; Layout.topMargin: 4; height: 2; color: Tema.texto }
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: pantalla.lista
                    delegate: Rectangle {
                        id: filaRiego
                        required property var modelData
                        width: ListView.view.width
                        height: Math.round(66 * Tema.escala)
                        color: "transparent"
                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }
                        RowLayout {
                            anchors.fill: parent
                            spacing: 10
                            Text { text: filaRiego.modelData.sector; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto; Layout.preferredWidth: pantalla.cSector; Layout.minimumWidth: pantalla.cSector; Layout.maximumWidth: pantalla.cSector; horizontalAlignment: Text.AlignHCenter }
                            // Barra de humedad con la línea del mínimo
                            Item {
                                Layout.preferredWidth: pantalla.cHumedad; Layout.minimumWidth: pantalla.cHumedad; Layout.maximumWidth: pantalla.cHumedad
                                Layout.fillHeight: true
                                Etiqueta {
                                    visible: filaRiego.modelData.hum < 0
                                    anchors.verticalCenter: parent.verticalCenter
                                    texto: "SIN DATOS · " + filaRiego.modelData.sinDatosDesde
                                    tipo: "sindatos"
                                }
                                Column {
                                    visible: filaRiego.modelData.hum >= 0
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 10
                                    spacing: 4
                                    Item {
                                        width: parent.width
                                        height: Math.round(18 * Tema.escala)
                                        Rectangle { anchors.fill: parent; radius: 4; color: Tema.superficie; border.color: Tema.borde; border.width: 1.5 }
                                        Rectangle {
                                            width: parent.width * Math.min(filaRiego.modelData.hum, 60) / 60
                                            height: parent.height
                                            radius: 4
                                            color: Tema.textoSuave
                                        }
                                        Rectangle {
                                            x: parent.width * filaRiego.modelData.minimo / 60 - 1.5
                                            y: -4
                                            width: 3
                                            height: parent.height + 8
                                            color: Tema.texto
                                        }
                                    }
                                    Text {
                                        // «<» marca que está por debajo del mínimo (conviene regar)
                                        text: filaRiego.modelData.hum + (filaRiego.modelData.hum < filaRiego.modelData.minimo ? " % < mínimo " : " % · mínimo ")
                                              + filaRiego.modelData.minimo + " %"
                                        font.pixelSize: Tema.tPeque
                                        font.bold: true
                                        color: Tema.texto
                                    }
                                }
                            }
                            Column {
                                Layout.fillWidth: true; Layout.preferredWidth: 1
                                Text { width: parent.width; elide: Text.ElideRight; text: filaRiego.modelData.duracion + " min a las " + filaRiego.modelData.horas; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
                                Text {
                                    visible: !Datos.duracionAtipica(filaRiego.modelData)
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: filaRiego.modelData.dias.toLowerCase() + (filaRiego.modelData.condicion ? " · si humedad < " + filaRiego.modelData.umbral + " %" : "")
                                    font.pixelSize: Tema.tPeque
                                    color: Tema.textoSuave
                                }
                                Text {
                                    visible: Datos.duracionAtipica(filaRiego.modelData)
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: "● " + filaRiego.modelData.duracion + " min es mucho para " + Datos.invernaderos[filaRiego.modelData.inv - 1].cultivo.toLowerCase()
                                    font.pixelSize: Tema.tPeque
                                    font.bold: true
                                    color: Tema.alta
                                }
                            }
                            Text {
                                text: filaRiego.modelData.regando ? "≋ Regando" : pantalla.simboloEstado(filaRiego.modelData.estado) + filaRiego.modelData.estado
                                font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.preferredWidth: pantalla.cEstado; Layout.minimumWidth: pantalla.cEstado; Layout.maximumWidth: pantalla.cEstado; elide: Text.ElideRight
                            }
                            Text { text: filaRiego.modelData.regando ? "quedan " + filaRiego.modelData.restante + " min" : filaRiego.modelData.proximo; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.preferredWidth: pantalla.cProximo; Layout.minimumWidth: pantalla.cProximo; Layout.maximumWidth: pantalla.cProximo; elide: Text.ElideRight }
                            RowLayout {
                                Layout.preferredWidth: pantalla.cBotones; Layout.minimumWidth: pantalla.cBotones; Layout.maximumWidth: pantalla.cBotones
                                spacing: 6
                                Boton {
                                    compacto: true
                                    text: "Editar"
                                    enabled: pantalla.puedeEditar
                                    onClicked: pantalla.app.navegar("editor", { invernadero: filaRiego.modelData.inv, sector: filaRiego.modelData.sector }, true)
                                }
                                Boton {
                                    compacto: true
                                    Layout.fillWidth: true
                                    text: filaRiego.modelData.estado === "Activo" ? "‖ Suspender" : "▶ Activar"
                                    enabled: pantalla.puedeEditar
                                    onClicked: pantalla.cambiarEstado(filaRiego.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Math.round(46 * Tema.escala)
            // barra: humedad actual; raya vertical: mínimo (por debajo conviene regar)
            radius: 10
            color: Tema.superficieGris
            border.color: Tema.bordeSuave
            Text {
                anchors.fill: parent
                anchors.leftMargin: Tema.margen
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                readonly property var regando: pantalla.lista.filter(function (p) { return p.regando }).map(function (p) { return p.sector })
                text: "<b>Ahora:</b> " + (regando.length ? "regando sector " + regando.join(", ") : "ningún sector regando")
                      + (Sistema.aguaDisponible ? "" : " · <b>sin agua</b>") + " · <b>Próximos:</b> "
                      + (pantalla.lista.filter(function (p) { return p.estado === "Activo" })
                                       .map(function (p) { return "sector " + p.sector + " " + p.proximo.replace("Hoy ", "").replace("Mañana", "mañana") })
                                       .join(" · ") || "ninguno")
                textFormat: Text.StyledText
                font.pixelSize: Tema.tNormal
                color: Tema.texto
            }
        }
    }
}
