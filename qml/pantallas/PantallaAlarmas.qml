import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C7 · Alarmas activas e histórico de eventos
// v2: columna ORIGEN (invernadero, ubicación y sensor), leyenda de símbolos y
// orden explícito.
Rectangle {
    id: pantalla
    property string nombrePantalla: "alarmas"
    readonly property var app: ApplicationWindow.window
    // El Investigador/Estudiante solo consulta el histórico (matriz T4)
    readonly property bool soloHistorico: !!app && app.esInvestigador
    property int pestana: soloHistorico ? 1 : 0
    readonly property var ruta: [
        { t: "Alarmas", ir: soloHistorico ? null : function () { pantalla.pestana = 0 } },
        { t: pestana === 0 ? "Activas" : "Histórico", ir: null }
    ]
    color: Tema.fondo

    readonly property var activas: {
        var l = []
        if (Datos.heladaVisible)
            l.push({ prioridad: "critica", etiqueta: "▲ CRÍTICA", que: "Helada",
                     origen: "Inv. 2 · interior", sensor: "Sensor de temperatura",
                     valor: Datos.formato(Datos.temp2, 1) + " °C (lím. 3,0)", desde: "04:55",
                     estado: Datos.textoEstadoHelada(), sinReconocer: Datos.heladaSinReconocer, abrir: true })
        l.push({ prioridad: "media", etiqueta: "◆ MEDIA", que: "Sensor sin datos",
                 origen: "Inv. 2 · sector B", sensor: "Sensor de humedad del suelo",
                 valor: "último 31 %", desde: "05:40", estado: "Reconocida · Amparo F. 05:52",
                 sinReconocer: false, abrir: false })
        // Orden: sin reconocer primero; después prioridad y hora (Entrega 3 §5.5)
        l.sort(function (a, b) { return (b.sinReconocer ? 1 : 0) - (a.sinReconocer ? 1 : 0) })
        return l
    }

    readonly property int cPrioridad: Math.round(112 * Tema.escala)
    readonly property int cQue: Math.round(136 * Tema.escala)
    readonly property int cValor: Math.round(118 * Tema.escala)
    readonly property int cDesde: Math.round(60 * Tema.escala)
    readonly property int cEstado: Math.round(126 * Tema.escala)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10

        RowLayout {
            spacing: 8
            Boton {
                visible: !pantalla.soloHistorico
                text: "Activas (" + pantalla.activas.length + ")"
                seleccionado: pantalla.pestana === 0
                onClicked: pantalla.pestana = 0
            }
            Boton {
                text: "Histórico"
                seleccionado: pantalla.pestana === 1
                onClicked: pantalla.pestana = 1
            }
            Item { Layout.fillWidth: true }
            Text {
                text: pantalla.pestana === 0 ? "Orden: primero las no reconocidas; después por prioridad y hora"
                                             : "Más recientes primero"
                font.pixelSize: Tema.tPeque
                color: Tema.textoSuave
            }
        }

        Tarjeta {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: pantalla.pestana === 0

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tema.margen
                spacing: 0
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Layout.leftMargin: 8
                    Layout.rightMargin: 8
                    Text { text: "PRIORIDAD"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cPrioridad }
                    Text { text: "QUÉ PASA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cQue }
                    Text { text: "ORIGEN"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.fillWidth: true }
                    Text { text: "VALOR"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cValor }
                    Text { text: "DESDE"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cDesde }
                    Text { text: "ESTADO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cEstado }
                    Item { Layout.preferredWidth: Math.round(96 * Tema.escala) }
                }
                Rectangle { Layout.fillWidth: true; Layout.topMargin: 4; height: 2; color: Tema.texto }
                Repeater {
                    model: pantalla.activas
                    delegate: Rectangle {
                        id: filaAlarma
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: Math.round(66 * Tema.escala)
                        color: modelData.sinReconocer ? Tema.criticaFondo : "transparent"
                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 10
                            Item {
                                Layout.preferredWidth: pantalla.cPrioridad
                                implicitHeight: et.implicitHeight
                                Etiqueta { id: et; texto: filaAlarma.modelData.etiqueta; tipo: filaAlarma.modelData.prioridad }
                            }
                            Text { text: filaAlarma.modelData.que; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto; Layout.preferredWidth: pantalla.cQue; elide: Text.ElideRight }
                            Column {
                                Layout.fillWidth: true
                                Text { width: parent.width; elide: Text.ElideRight; text: filaAlarma.modelData.origen; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
                                Text { width: parent.width; elide: Text.ElideRight; text: filaAlarma.modelData.sensor; font.pixelSize: Tema.tPeque; color: Tema.textoSuave }
                            }
                            Text { text: filaAlarma.modelData.valor; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.preferredWidth: pantalla.cValor; elide: Text.ElideRight }
                            Text { text: filaAlarma.modelData.desde; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.preferredWidth: pantalla.cDesde }
                            Text { text: filaAlarma.modelData.estado; font.pixelSize: Tema.tPeque; font.bold: filaAlarma.modelData.sinReconocer; color: Tema.texto; Layout.preferredWidth: pantalla.cEstado; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight }
                            Item {
                                Layout.preferredWidth: Math.round(96 * Tema.escala)
                                implicitHeight: botonAbrir.implicitHeight
                                Boton {
                                    id: botonAbrir
                                    width: parent.width
                                    text: "Abrir ›"
                                    visible: filaAlarma.modelData.abrir
                                    onClicked: pantalla.app.navegar("alarma", {}, true)
                                }
                            }
                        }
                    }
                }
                Item { Layout.fillHeight: true }
                // Leyenda de símbolos
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: leyenda.implicitHeight + 16
                    radius: Tema.radio
                    color: Tema.superficieGris
                    Flow {
                        id: leyenda
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 14
                        Text { text: "SÍMBOLOS"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }
                        Text { text: "▲ Crítica: actuar en minutos"; font.pixelSize: Tema.tPeque; color: Tema.texto }
                        Text { text: "● Alta: antes de 1 hora"; font.pixelSize: Tema.tPeque; color: Tema.texto }
                        Text { text: "◆ Media: durante el turno"; font.pixelSize: Tema.tPeque; color: Tema.texto }
                        Text { text: "ⓘ Aviso o sugerencia"; font.pixelSize: Tema.tPeque; color: Tema.texto }
                    }
                }
            }
        }

        Tarjeta {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: pantalla.pestana === 1

            ListView {
                anchors.fill: parent
                anchors.margins: Tema.margen
                clip: true
                model: Datos.historico
                header: RowLayout {
                    width: ListView.view ? ListView.view.width : 0
                    height: Math.round(34 * Tema.escala)
                    Text { text: "HORA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(90 * Tema.escala) }
                    Text { text: "TIPO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(110 * Tema.escala) }
                    Text { text: "MENSAJE"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.fillWidth: true }
                    Text { text: "USUARIO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(110 * Tema.escala) }
                }
                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: Math.round(44 * Tema.escala)
                    color: "transparent"
                    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }
                    RowLayout {
                        anchors.fill: parent
                        Text { text: modelData.hora; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.preferredWidth: Math.round(90 * Tema.escala) }
                        Text { text: modelData.tipo; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.preferredWidth: Math.round(110 * Tema.escala) }
                        Text { text: modelData.texto; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.fillWidth: true; elide: Text.ElideRight }
                        Text { text: modelData.usuario; font.pixelSize: Tema.tNormal; color: Tema.textoSuave; Layout.preferredWidth: Math.round(110 * Tema.escala) }
                    }
                }
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            }
        }
    }
}
