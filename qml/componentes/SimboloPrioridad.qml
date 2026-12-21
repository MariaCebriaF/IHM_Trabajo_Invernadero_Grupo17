import QtQuick

// Símbolo de prioridad: nunca depende solo del color (RNF-03).
// critica: triángulo · alta: círculo · media: rombo · info: «i»
Text {
    id: simbolo
    property string prioridad: "critica"
    property bool parpadea: false
    property bool encendido: true

    text: prioridad === "critica" ? "▲" : prioridad === "alta" ? "●"
          : prioridad === "media" ? "◆" : "ⓘ"
    color: prioridad === "critica" ? Tema.critica : prioridad === "alta" ? Tema.alta
           : prioridad === "media" ? Tema.media : Tema.info
    font.pixelSize: Tema.tMedio
    font.bold: true
    opacity: (!parpadea || encendido) ? 1.0 : 0.3

    // Parpadeo lento (una vez por segundo) solo mientras no está reconocida
    Timer {
        interval: 500
        repeat: true
        running: simbolo.parpadea
        onTriggered: simbolo.encendido = !simbolo.encendido
        onRunningChanged: if (!running) simbolo.encendido = true
    }
}
