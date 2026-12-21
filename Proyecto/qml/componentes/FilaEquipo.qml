import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Una fila de equipo: (invernadero), nombre y estado, FUNCIONAMIENTO (AUTO/MANUAL)
// y el botón con la acción exacta («Encender», «Abrir»...). Ya no hay «Accionar».
Rectangle {
    id: fila
    readonly property var app: ApplicationWindow.window
    property var equipo: null
    property bool mostrarInvernadero: false
    // compacta: para la columna estrecha del detalle; «⟳ A automático» va bajo la acción
    property bool compacta: false

    // Anchos de columna compartidos con la cabecera
    readonly property int anchoInv: Math.round(64 * Tema.escala)
    readonly property int anchoModo: Math.round((compacta ? 138 : 260) * Tema.escala)
    readonly property int anchoAccion: Math.round((compacta ? 140 : 118) * Tema.escala)
    readonly property bool enviando: equipo !== null && equipo.orden !== ""
    readonly property bool puede: !!app && app.puedeActuar && equipo !== null && !enviando

    implicitHeight: Math.round((compacta && equipo && equipo.manual ? 104 : 62) * Tema.escala)
    color: equipo && equipo.manual ? Tema.superficieGris : "transparent"

    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 10

        Text {
            visible: fila.mostrarInvernadero
            text: fila.equipo ? "Inv. " + fila.equipo.inv : ""
            font.pixelSize: Tema.tNormal
            color: Tema.textoSuave
            Layout.preferredWidth: fila.anchoInv; Layout.minimumWidth: fila.anchoInv; Layout.maximumWidth: fila.anchoInv
        }
        Column {
            Layout.fillWidth: true; Layout.preferredWidth: 1
            spacing: 2
            Text {
                width: parent.width
                elide: Text.ElideRight
                text: fila.equipo ? fila.equipo.nombre : ""
                font.pixelSize: Tema.tNormal
                font.bold: true
                color: Tema.texto
            }
            Text {
                width: parent.width
                elide: Text.ElideRight
                text: fila.equipo ? Datos.textoEstado(fila.equipo)
                                    + (fila.equipo.aviso !== "" && !fila.equipo.averiado ? " · " + fila.equipo.aviso.toUpperCase()
                                       : fila.equipo.manual && !fila.enviando ? " · desde " + fila.equipo.desde : "") : ""
                font.pixelSize: Tema.tNormal
                font.bold: fila.equipo !== null && fila.equipo.manual
                font.italic: fila.enviando
                color: fila.equipo && (fila.equipo.aviso !== "" || fila.equipo.averiado) ? Tema.alta
                       : fila.equipo && fila.equipo.manual ? Tema.texto : Tema.textoSuave
            }
        }
        // FUNCIONAMIENTO
        RowLayout {
            Layout.preferredWidth: fila.anchoModo; Layout.minimumWidth: fila.anchoModo; Layout.maximumWidth: fila.anchoModo
            spacing: 8
            Etiqueta {
                texto: fila.equipo && fila.equipo.manual ? "■ MANUAL" : "⟳ AUTO"
                tipo: fila.equipo && fila.equipo.manual ? "manual" : "auto"
            }
            Boton {
                visible: fila.equipo !== null && fila.equipo.manual && !fila.compacta
                compacto: true
                text: "⟳ A automático"
                enabled: fila.puede
                onClicked: fila.app.pedirAutomatico(fila.equipo.id)
            }
            Item { Layout.fillWidth: true }
        }
        // ACCIÓN: el verbo exacto según el estado
        ColumnLayout {
            Layout.preferredWidth: fila.anchoAccion; Layout.minimumWidth: fila.anchoAccion; Layout.maximumWidth: fila.anchoAccion
            spacing: 6
            Boton {
                Layout.fillWidth: true
                // Destacado si es la acción que propone una alarma abierta
                principal: fila.equipo !== null && !fila.equipo.activo
                           && Datos.alarmas.some(function (a) { return a.paso.equipo === fila.equipo.id && !a.paso.hecho })
                text: fila.enviando ? "Enviando…"
                      : fila.equipo ? (fila.equipo.activo ? Datos.verboDesactivar(fila.equipo.tipo) : Datos.verboActivar(fila.equipo.tipo)) : ""
                enabled: fila.puede
                onClicked: fila.app.pedirOrden(fila.equipo.id, !fila.equipo.activo)
            }
            Boton {
                Layout.fillWidth: true
                visible: fila.compacta && fila.equipo !== null && fila.equipo.manual
                compacto: true
                text: "⟳ A automático"
                enabled: fila.puede
                onClicked: fila.app.pedirAutomatico(fila.equipo.id)
            }
        }
    }
}
