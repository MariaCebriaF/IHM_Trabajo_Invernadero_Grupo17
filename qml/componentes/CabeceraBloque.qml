import QtQuick
import QtQuick.Layouts

// Cabecera de un bloque: título en mayúsculas y subtítulo que explica qué hay
// dentro (p. ej. «SENSORES · lo que se mide»). Fondo gris para separar bloques.
Rectangle {
    id: cabecera
    property string titulo: ""
    property string subtitulo: ""
    property string icono: ""
    implicitHeight: Math.round(44 * Tema.escala)
    color: Tema.superficieGris
    radius: 10

    // Esquinas inferiores rectas
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: parent.radius; color: parent.color }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tema.margen
        anchors.rightMargin: Tema.margen
        spacing: 8
        Text { visible: cabecera.icono !== ""; text: cabecera.icono; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }
        Text { text: cabecera.titulo; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }
        Text { visible: cabecera.subtitulo !== ""; text: "· " + cabecera.subtitulo; font.pixelSize: Tema.tNormal; color: Tema.textoSuave; Layout.fillWidth: true; elide: Text.ElideRight }
        Item { visible: cabecera.subtitulo === ""; Layout.fillWidth: true }
    }
}
