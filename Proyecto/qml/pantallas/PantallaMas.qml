import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Invernadero

// «Más»: C13 Registro de acciones, C14 Campañas, C15 Configuración, C16 Usuarios.
// v2: cuadrícula de 2 × 2 tarjetas iguales, con icono, descripción y los roles
// que pueden usarlas. Solo el registro tiene contenido en el prototipo.
Rectangle {
    id: pantalla
    property string nombrePantalla: "mas"
    property int vista: -1          // -1 = cuadrícula; 0 = registro de acciones
    readonly property var app: ApplicationWindow.window
    readonly property var ruta: vista < 0 ? [ { t: "Más opciones", ir: null } ]
                                          : [ { t: "Más opciones", ir: function () { pantalla.vista = -1 } },
                                              { t: opciones[vista].t, ir: null } ]
    color: Tema.fondo

    readonly property var opciones: [
        { t: "Registro de acciones", icono: "☰", d: "Quién hizo qué y cuándo. Filtrar y exportar.", roles: "Todos", ok: true },
        { t: "Campañas y producción", icono: "✿", d: "Kilos cosechados y comparación entre campañas.", roles: "Todos", ok: true },
        { t: "Configuración de la instalación", icono: "✱", d: "Invernaderos, sectores y equipos conectados.", roles: "Experto y Operario", ok: !!app && app.puedeActuar },
        { t: "Usuarios y roles", icono: "◐", d: "Dar o cambiar el rol de cada cuenta.", roles: "Solo Experto", ok: !!app && app.esExperto }
    ]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10
        visible: pantalla.vista < 0

        Text { text: "Más opciones"; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto }
        Text { text: "Tareas de administración y consulta que no se usan a diario."; font.pixelSize: Tema.tNormal; color: Tema.textoSuave }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 2
            rowSpacing: Tema.margen
            columnSpacing: Tema.margen
            Repeater {
                model: pantalla.opciones
                delegate: Tarjeta {
                    id: opcion
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Tema.margen + 4
                        spacing: 14
                        Rectangle {
                            Layout.alignment: Qt.AlignTop
                            implicitWidth: Math.round(56 * Tema.escala)
                            implicitHeight: implicitWidth
                            radius: 10
                            color: Tema.superficieGris
                            border.color: Tema.borde
                            border.width: 2
                            Text { anchors.centerIn: parent; text: opcion.modelData.icono; font.pixelSize: Tema.tTitulo + 4; color: Tema.texto }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 6
                            Text { text: opcion.modelData.t; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                            Text { text: opcion.modelData.d; font.pixelSize: Tema.tNormal; color: Tema.textoSuave; Layout.fillWidth: true; wrapMode: Text.WordWrap }
                            Etiqueta { texto: opcion.modelData.roles; tipo: "neutra" }
                            Item { Layout.fillHeight: true }
                            Boton {
                                Layout.alignment: Qt.AlignRight
                                text: opcion.modelData.ok ? "Abrir ›" : "Sin permiso"
                                enabled: opcion.modelData.ok
                                onClicked: {
                                    if (opcion.index === 0) pantalla.vista = 0
                                    else pantalla.app.avisar("«" + opcion.modelData.t + "» está pendiente de diseñar. No forma parte de las tareas evaluadas.")
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Registro de acciones (C13)
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10
        visible: pantalla.vista === 0

        RowLayout {
            spacing: 12
            Boton { text: "‹ Más opciones"; onClicked: pantalla.vista = -1 }
            Text { text: "Registro de acciones"; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto }
            Text { text: "· no se puede editar"; font.pixelSize: Tema.tNormal; color: Tema.textoSuave }
        }
        Text {
            Layout.fillWidth: true
            elide: Text.ElideMiddle
            text: "Se guarda en: " + Sistema.ficheroHistorico
            font.pixelSize: Tema.tPeque
            color: Tema.textoSuave
        }
        Tarjeta {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ListView {
                anchors.fill: parent
                anchors.margins: Tema.margen
                clip: true
                model: Datos.historico.filter(function (h) { return h.usuario !== "sistema" && h.usuario !== "facilitador" })
                header: RowLayout {
                    width: ListView.view ? ListView.view.width : 0
                    height: Math.round(34 * Tema.escala)
                    Text { text: "HORA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(90 * Tema.escala) }
                    Text { text: "USUARIO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(110 * Tema.escala) }
                    Text { text: "ACCIÓN"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.fillWidth: true }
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
                        Text { text: modelData.usuario; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.preferredWidth: Math.round(110 * Tema.escala) }
                        Text { text: modelData.texto; font.pixelSize: Tema.tNormal; color: Tema.texto; Layout.fillWidth: true; elide: Text.ElideRight }
                    }
                }
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            }
        }
    }
}
