import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C10 · Editor de programa y C11 · Revisión antes de guardar (CU-04)
// v2: muestra el valor anterior y el habitual; la revisión compara Antes / Después.
Rectangle {
    id: pantalla
    property string nombrePantalla: "editor"
    property int invernadero: 3
    property string sector: "B"
    readonly property var app: ApplicationWindow.window
    readonly property var original: Datos.buscarPrograma(invernadero, sector)
    readonly property var ruta: [
        { t: "Riego", ir: function () { app.volver() } },
        { t: "Invernadero " + invernadero, ir: function () { app.volver() } },
        { t: "Sector " + sector, ir: null },
        { t: "Editar programa", ir: null }
    ]
    color: Tema.fondo

    // Valores propuestos para el escenario E4 (8 min a las 07:00 y 15:00, < 35 %)
    property int duracion: 8
    property string hora1: "07:00"
    property string hora2: "15:00"
    property string dias: "Todos los días"
    property bool condicion: true
    property int umbral: 35

    readonly property bool atipica: duracion > 20
    readonly property string horas: hora2 !== "" ? hora1 + " y " + hora2 : hora1
    readonly property string cultivo: Datos.invernaderos[invernadero - 1].cultivo.toLowerCase()

    function revisar() {
        var o = original
        var t = "Invernadero " + invernadero + " · Sector " + sector + ": regar " + duracion + " min a las "
                + horas + ", " + dias.toLowerCase() + (condicion ? ", solo si la humedad del suelo es menor que " + umbral + " %" : "") + "."
        app.confirmar({
            titulo: "Revisar antes de guardar",
            texto: t,
            tabla: [
                ["Duración", o.duracion + " min", duracion + " min"],
                ["Horas", o.horas, horas],
                ["Días", o.dias, dias],
                ["Condición", o.condicion ? "humedad < " + o.umbral + " %" : "—", condicion ? "humedad < " + umbral + " %" : "—"],
                ["Estado", o.estado, "Activo"]
            ],
            detalle: "Próximo riego: hoy " + (hora2 !== "" ? hora2 : hora1) + (condicion ? " (si la humedad sigue por debajo de " + umbral + " %)" : "")
                     + ".<br>El cambio quedará registrado a su nombre.",
            aviso: atipica ? duracion + " min es mucho más de lo habitual para " + cultivo + " (" + Datos.duracionHabitual(invernadero) + ")." : "",
            textoCancelar: "Volver a editar",
            boton: "Confirmar y activar",
            paso: "Revisar",
            alAceptar: function () {
                Datos.guardarPrograma(invernadero, sector,
                                      { duracion: duracion, horas: horas, dias: dias, condicion: condicion,
                                        umbral: umbral, estado: "Activo", proximo: "Hoy " + (hora2 !== "" ? hora2 : hora1) },
                                      app.usuario)
                app.volver()
            }
        })
    }

    component Etiquetilla: Text { font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10

        RowLayout {
            spacing: 12
            Boton { text: "‹ Volver"; onClicked: pantalla.app.volver() }
            Text { text: "Programa del sector " + pantalla.sector + " · Invernadero " + pantalla.invernadero; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tema.margen

            Tarjeta {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Tema.margen
                    spacing: 8
                    Etiquetilla { text: "DURACIÓN DE CADA RIEGO" }
                    RowLayout {
                        Layout.fillWidth: true
                        Boton { text: "−"; grande: true; onClicked: pantalla.duracion = Math.max(1, pantalla.duracion - 1) }
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Math.round(Tema.alturaBoton * 1.2)
                            radius: Tema.radio
                            color: pantalla.atipica ? Tema.altaFondo : Tema.superficie
                            border.color: pantalla.atipica ? Tema.alta : Tema.borde
                            border.width: 2
                            Text { anchors.centerIn: parent; text: pantalla.duracion + " min"; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto }
                        }
                        Boton { text: "+"; grande: true; onClicked: pantalla.duracion = Math.min(90, pantalla.duracion + 1) }
                    }
                    Text {
                        text: (pantalla.atipica ? "● Fuera de lo habitual. " : "")
                              + "Antes: " + (pantalla.original ? pantalla.original.duracion : "—") + " min · habitual para "
                              + pantalla.cultivo + ": " + Datos.duracionHabitual(pantalla.invernadero)
                        font.pixelSize: Tema.tPeque
                        font.bold: pantalla.atipica
                        color: pantalla.atipica ? Tema.alta : Tema.textoSuave
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                    Etiquetilla { text: "DÍAS"; Layout.topMargin: 8 }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        Repeater {
                            model: ["Todos los días", "Cada 2 días", "Días concretos"]
                            delegate: Boton {
                                required property string modelData
                                text: modelData
                                seleccionado: pantalla.dias === modelData
                                onClicked: pantalla.dias = modelData
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }
            }

            Tarjeta {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Tema.margen
                    spacing: 8
                    Etiquetilla { text: "HORAS DE INICIO" }
                    RowLayout {
                        Layout.fillWidth: true
                        TextField {
                            id: campoHora1
                            Layout.fillWidth: true
                            implicitHeight: Tema.alturaBoton
                            font.pixelSize: Tema.tMedio
                            font.bold: true
                            color: Tema.texto
                            horizontalAlignment: Text.AlignHCenter
                            text: pantalla.hora1
                            inputMask: "99:99"
                            onEditingFinished: pantalla.hora1 = text
                            background: Rectangle { radius: Tema.radio; color: Tema.superficie; border.color: campoHora1.activeFocus ? Tema.foco : Tema.borde; border.width: campoHora1.activeFocus ? 3 : 2 }
                        }
                        TextField {
                            id: campoHora2
                            Layout.fillWidth: true
                            implicitHeight: Tema.alturaBoton
                            font.pixelSize: Tema.tMedio
                            font.bold: true
                            color: Tema.texto
                            horizontalAlignment: Text.AlignHCenter
                            text: pantalla.hora2
                            placeholderText: "(opcional)"
                            placeholderTextColor: Tema.textoSuave
                            onEditingFinished: pantalla.hora2 = text
                            background: Rectangle { radius: Tema.radio; color: Tema.superficie; border.color: campoHora2.activeFocus ? Tema.foco : Tema.borde; border.width: campoHora2.activeFocus ? 3 : 2 }
                        }
                    }
                    Etiquetilla { text: "CONDICIÓN"; Layout.topMargin: 8 }
                    CasillaVerificacion {
                        text: "Regar solo si la humedad del suelo es menor que:"
                        checked: pantalla.condicion
                        onToggled: pantalla.condicion = checked
                        Layout.fillWidth: true
                    }
                    RowLayout {
                        enabled: pantalla.condicion
                        Boton { text: "−"; onClicked: pantalla.umbral = Math.max(5, pantalla.umbral - 1) }
                        Text { text: pantalla.umbral + " %"; font.pixelSize: Tema.tMedio; font.bold: true; color: pantalla.condicion ? Tema.texto : Tema.deshabilitado; Layout.preferredWidth: Math.round(70 * Tema.escala); horizontalAlignment: Text.AlignHCenter }
                        Boton { text: "+"; onClicked: pantalla.umbral = Math.min(90, pantalla.umbral + 1) }
                    }
                    Text {
                        visible: pantalla.condicion && pantalla.original && pantalla.original.hum >= 0
                        text: pantalla.original ? "Hoy la humedad es " + pantalla.original.hum + " %: "
                                                  + (pantalla.original.hum < pantalla.umbral ? "el riego se haría." : "el riego no se haría.") : ""
                        font.pixelSize: Tema.tPeque
                        color: Tema.textoSuave
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }
                    Item { Layout.fillHeight: true }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Boton { text: "Cancelar"; grande: true; Layout.fillWidth: true; onClicked: pantalla.app.volver() }
                        Boton { text: "Revisar y guardar"; grande: true; principal: true; Layout.fillWidth: true; onClicked: pantalla.revisar() }
                    }
                }
            }
        }
    }
}
