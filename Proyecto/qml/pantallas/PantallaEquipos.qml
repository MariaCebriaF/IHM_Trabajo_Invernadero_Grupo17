import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C3 · Estado y control de equipos de todos los invernaderos
// v2: columna FUNCIONAMIENTO con leyenda, «⟳ A automático», acción exacta en
// cada botón y el filtro «Solo en MANUAL» como casilla, separado de las pestañas.
Rectangle {
    id: pantalla
    property string nombrePantalla: "equipos"
    property int filtroInvernadero: 0      // 0 = todos
    property bool soloManual: false
    readonly property var app: ApplicationWindow.window
    readonly property var ruta: [
        { t: "Equipos", ir: function () { pantalla.filtroInvernadero = 0; pantalla.soloManual = false } },
        { t: (filtroInvernadero === 0 ? "Todos los invernaderos" : "Invernadero " + filtroInvernadero)
             + (soloManual ? " · solo en MANUAL" : ""), ir: null }
    ]
    color: Tema.fondo

    readonly property var lista: Datos.equipos.filter(function (e) {
        return (filtroInvernadero === 0 || e.inv === filtroInvernadero) && (!soloManual || e.manual)
    })

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Text { text: "Invernadero:"; font.pixelSize: Tema.tNormal; color: Tema.textoSuave }
            Repeater {
                model: [ { v: 0, t: "Todos" }, { v: 1, t: "Inv. 1" }, { v: 2, t: "Inv. 2" }, { v: 3, t: "Inv. 3" } ]
                delegate: Boton {
                    required property var modelData
                    text: modelData.t
                    seleccionado: pantalla.filtroInvernadero === modelData.v
                    onClicked: pantalla.filtroInvernadero = modelData.v
                }
            }
            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: Tema.alturaBoton; Layout.leftMargin: 8; Layout.rightMargin: 8; color: Tema.bordeSuave }
            CasillaVerificacion {
                text: "Solo en MANUAL (" + Datos.equiposEnManual() + ")"
                checked: pantalla.soloManual
                onToggled: pantalla.soloManual = checked
            }
            Item { Layout.fillWidth: true }
            Text {
                visible: !!pantalla.app && !pantalla.app.puedeActuar
                text: pantalla.app ? pantalla.app.motivoSoloConsulta : ""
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
                CabeceraEquipos { Layout.fillWidth: true; mostrarInvernadero: true }
                Rectangle { Layout.fillWidth: true; height: 2; color: Tema.texto }
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: pantalla.lista
                    delegate: FilaEquipo {
                        required property var modelData
                        width: ListView.view.width
                        equipo: modelData
                        mostrarInvernadero: true
                    }
                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                }
                Text {
                    text: "FUNCIONAMIENTO:  ⟳ AUTO = lo controla el sistema  ·  ■ MANUAL = lo controla una persona; el automático no lo mueve"
                    font.pixelSize: Tema.tPeque
                    color: Tema.textoSuave
                    Layout.fillWidth: true
                    Layout.topMargin: 6
                    elide: Text.ElideRight
                }
            }
        }
    }
}
