import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C2 · Detalle del invernadero
// v2: dos bloques con cabecera clara («lo que se mide» / «lo que se puede
// accionar»), un icono por sensor, el botón «Evolución» en su propia columna
// (no se sale de la tarjeta) y equipos con la acción exacta.
Rectangle {
    id: pantalla
    property string nombrePantalla: "detalle"
    property int invernadero: 2
    readonly property var app: ApplicationWindow.window
    readonly property var datosInv: Datos.invernaderos[invernadero - 1]
    readonly property var ruta: [
        { t: "Resumen", ir: function () { app.navegar("resumen", {}, false) } },
        { t: datosInv.nombre + " · " + datosInv.cultivo, ir: null }
    ]
    color: Tema.fondo

    // Sensores de ejemplo por invernadero. icono: símbolo monocromo
    readonly property var sensores: {
        var t = Datos.formato(Datos.temperatura(invernadero), 1) + " °C"
        var frio = invernadero === 2 && Datos.temp2 < 3
        if (invernadero === 2) return [
            { icono: "°", nombre: "Temperatura", valor: t, limites: "límite 3,0 · máx 30", extra: frio ? "↓ −0,8 °C/h" : "", critico: frio, fiable: true, evolucion: true },
            { icono: "%", nombre: "Humedad del aire", valor: "88 %", limites: "60–90 %", extra: "", critico: false, fiable: true, evolucion: true },
            { icono: "☼", nombre: "Radiación", valor: "0 W/m²", limites: "", extra: "", critico: false, fiable: true, evolucion: true },
            { icono: "▦", nombre: "Suelo · sector A", valor: "34 %", limites: "mín 25 %", extra: "", critico: false, fiable: true, evolucion: false },
            { icono: "▦", nombre: "Suelo · sector B", valor: "SIN DATOS", limites: "desde 05:40 · último 31 %", extra: "", critico: false, fiable: false, evolucion: false }
        ]
        return [
            { icono: "°", nombre: "Temperatura", valor: t, limites: "límite 3,0 · máx 30", extra: "", critico: false, fiable: true, evolucion: true },
            { icono: "%", nombre: "Humedad del aire", valor: datosInv.hr + " %", limites: "60–90 %", extra: "", critico: false, fiable: true, evolucion: true },
            { icono: "☼", nombre: "Radiación", valor: "0 W/m²", limites: "", extra: "", critico: false, fiable: true, evolucion: true },
            { icono: "▦", nombre: "Suelo · sector A", valor: "38 %", limites: "mín 30 %", extra: "", critico: false, fiable: true, evolucion: false },
            { icono: "▦", nombre: "Suelo · sector B", valor: "35 %", limites: "mín 30 %", extra: "", critico: false, fiable: true, evolucion: false }
        ]
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Boton { text: "‹ Volver"; onClicked: pantalla.app.volver() }
            Text {
                text: pantalla.datosInv.nombre + " · " + pantalla.datosInv.cultivo
                font.pixelSize: Tema.tTitulo
                font.bold: true
                color: Tema.texto
            }
            Etiqueta {
                visible: pantalla.invernadero === 2 && Datos.heladaVisible
                texto: "▲ HELADA · " + Datos.textoEstadoHelada().toLowerCase()
                tipo: "critica"
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pantalla.app.navegar("alarma", {}, true) }
            }
            Item { Layout.fillWidth: true }
            Text {
                visible: !!pantalla.app && !pantalla.app.puedeActuar
                text: pantalla.app ? pantalla.app.motivoSoloConsulta : ""
                font.pixelSize: Tema.tPeque
                color: Tema.textoSuave
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tema.margen

            // ------------------------------------------------ SENSORES
            Tarjeta {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 9
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 1.5
                    spacing: 0
                    CabeceraBloque { Layout.fillWidth: true; titulo: "SENSORES"; subtitulo: "lo que se mide" }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.margins: Tema.margen - 2
                        spacing: 0
                        Repeater {
                            model: pantalla.sensores
                            delegate: Rectangle {
                                id: filaSensor
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: Math.round(56 * Tema.escala)
                                color: "transparent"
                                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }
                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 10
                                    Rectangle {
                                        implicitWidth: Math.round(34 * Tema.escala)
                                        implicitHeight: implicitWidth
                                        radius: 6
                                        color: Tema.superficie
                                        border.color: Tema.borde
                                        border.width: 1.5
                                        Text { anchors.centerIn: parent; text: filaSensor.modelData.icono; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }
                                    }
                                    Column {
                                        Layout.preferredWidth: Math.round(120 * Tema.escala)
                                        Text { text: filaSensor.modelData.nombre; font.pixelSize: Tema.tPeque; color: Tema.textoSuave }
                                        Text {
                                            text: filaSensor.modelData.valor
                                            font.pixelSize: filaSensor.modelData.fiable ? Tema.tTitulo : Tema.tNormal
                                            font.bold: true
                                            color: filaSensor.modelData.critico ? Tema.critica : Tema.texto
                                        }
                                    }
                                    // Datos secundarios: se recortan con «…» si no caben
                                    Column {
                                        Layout.fillWidth: true
                                        Text { visible: filaSensor.modelData.extra !== ""; width: parent.width; elide: Text.ElideRight; text: filaSensor.modelData.extra; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.critica }
                                        Etiqueta { visible: !filaSensor.modelData.fiable; texto: "dato no fiable"; tipo: "sindatos" }
                                        Text { width: parent.width; elide: Text.ElideRight; text: filaSensor.modelData.limites; font.pixelSize: Tema.tPeque; color: Tema.textoSuave }
                                    }
                                    // Columna fija para el botón: nunca invade la de equipos
                                    Item {
                                        Layout.preferredWidth: Math.round(104 * Tema.escala)
                                        Layout.fillHeight: true
                                        Boton {
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width
                                            visible: filaSensor.modelData.evolucion
                                            compacto: true
                                            text: "Evolución"
                                            onClicked: pantalla.app.navegar("tendencias", {}, true)
                                        }
                                    }
                                }
                            }
                        }
                        Text {
                            text: "Exterior: " + Datos.exterior
                            font.pixelSize: Tema.tPeque
                            color: Tema.textoSuave
                            Layout.topMargin: 6
                        }
                        Item { Layout.fillHeight: true }
                    }
                }
            }

            // ------------------------------------------------ EQUIPOS
            Tarjeta {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 11
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 1.5
                    spacing: 0
                    CabeceraBloque { Layout.fillWidth: true; titulo: "EQUIPOS"; subtitulo: "lo que se puede accionar" }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.margins: Tema.margen - 2
                        spacing: 0
                        CabeceraEquipos { Layout.fillWidth: true; compacta: true }
                        Repeater {
                            model: Datos.equipos.filter(function (e) { return e.inv === pantalla.invernadero })
                            delegate: FilaEquipo {
                                required property var modelData
                                equipo: modelData
                                compacta: true
                                Layout.fillWidth: true
                            }
                        }
                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }
}
