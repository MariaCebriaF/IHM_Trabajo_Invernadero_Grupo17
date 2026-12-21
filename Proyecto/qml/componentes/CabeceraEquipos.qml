import QtQuick
import QtQuick.Layouts

// Cabecera de la tabla de equipos (mismos anchos que FilaEquipo)
RowLayout {
    id: cab
    property bool mostrarInvernadero: false
    property bool compacta: false
    spacing: 10
    implicitHeight: Math.round(30 * Tema.escala)
    Text { visible: cab.mostrarInvernadero; text: "INV."; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round(64 * Tema.escala); Layout.leftMargin: 8; elide: Text.ElideRight }
    Text { text: cab.compacta ? "EQUIPO" : "EQUIPO · ESTADO ACTUAL"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.leftMargin: cab.mostrarInvernadero ? 0 : 8 }
    Text { text: "FUNCIONAMIENTO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round((cab.compacta ? 138 : 260) * Tema.escala); elide: Text.ElideRight }
    Text { text: "ACCIÓN"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: Math.round((cab.compacta ? 140 : 118) * Tema.escala); Layout.rightMargin: 8; horizontalAlignment: Text.AlignHCenter }
}
