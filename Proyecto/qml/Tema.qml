pragma Singleton
import QtQuick

// Paleta accesible (sistema de diseño «Invernaderos · Paleta accesible»).
// - Gris por defecto; el color solo aparece para lo que hay que atender.
// - Ningún estado depende solo del color: siempre va con símbolo y texto.
// - Texto >= 4,5:1 y bordes, iconos y líneas >= 3:1 en los dos temas.
// altoContraste cambia todos los colores a la vez (tecla F6 o botón «◐»).
QtObject {
    // 1.0 en el panel de 1024 x 600; mayor en la oficina (1920 x 1080)
    property real escala: 1.0
    property bool altoContraste: false

    function c(claro, oscuro) { return altoContraste ? oscuro : claro }

    // ---------------------------------------------------------------- base
    readonly property color fondo: c("#F4F5F5", "#141414")          // fondo de la pantalla
    readonly property color superficie: c("#FFFFFF", "#1F1F1F")     // tarjetas y diálogos
    readonly property color superficieGris: c("#EEF0F0", "#2A2A2A") // cabeceras y zonas agrupadas
    readonly property color borde: c("#767676", "#BDBDBD")          // borde de controles (>= 3:1)
    readonly property color bordeSuave: c("#D5DADA", "#3D3D3D")     // separadores decorativos
    readonly property color texto: c("#1A1A1A", "#FFFFFF")
    readonly property color textoSuave: c("#4D5756", "#C8CFCE")     // 7,5:1 (antes #8A8A8A, 3,5:1)
    readonly property color deshabilitado: c("#8A8A8A", "#8A8A8A")
    readonly property color primario: c("#194A46", "#7FD1C7")
    readonly property color sobrePrimario: c("#FFFFFF", "#000000")
    readonly property color seleccion: c("#DCE9E4", "#2A3F3C")      // elemento activo del menú
    readonly property color foco: c("#1D5FBF", "#8EC5FF")
    readonly property color velo: c("#73000000", "#B3000000")       // detrás de los diálogos

    // ---------------------------------------------------------------- prioridades
    readonly property color critica: c("#A3131B", "#FF7A7A")
    readonly property color sobreCritica: c("#FFFFFF", "#000000")
    readonly property color criticaFondo: c("#FDECEC", "#3B0A0C")
    readonly property color alta: c("#9A4A00", "#FFA53D")
    readonly property color altaRelleno: c("#F08C00", "#FFA53D")
    readonly property color sobreAlta: c("#1A1A1A", "#000000")
    readonly property color altaFondo: c("#FFF1DB", "#3A2200")
    readonly property color media: c("#7A5A00", "#FFE066")
    readonly property color mediaRelleno: c("#FFD84D", "#FFE066")
    readonly property color sobreMedia: c("#1A1A1A", "#000000")
    readonly property color mediaFondo: c("#FFF8D6", "#332B00")
    readonly property color info: c("#1D5FBF", "#8EC5FF")
    readonly property color sobreInfo: c("#FFFFFF", "#000000")
    readonly property color infoFondo: c("#E8F0FC", "#0B2240")
    readonly property color manual: c("#1A1A1A", "#FFFFFF")
    readonly property color sobreManual: c("#FFFFFF", "#000000")

    // ---------------------------------------------------------------- gráficas
    readonly property color serie1: c("#1D5FBF", "#8EC5FF")        // continua
    readonly property color serie2: c("#996600", "#E6B85C")        // discontinua larga
    readonly property color serie3: c("#EE3377", "#FF8FB8")        // punteada
    readonly property color serieExterior: c("#1A1A1A", "#FFFFFF") // raya-punto
    readonly property color rejilla: c("#E2E5E5", "#333333")

    // ---------------------------------------------------------------- tipografía
    // Mínimos para baja visión: 16 px el texto normal y 14 px en negrita las etiquetas
    readonly property int tPeque: Math.round(14 * escala)
    readonly property int tNormal: Math.round(16 * escala)
    readonly property int tMedio: Math.round(18 * escala)
    readonly property int tTitulo: Math.round(22 * escala)
    readonly property int tGrande: Math.round(40 * escala)

    // Zonas táctiles grandes para usar el panel con guantes (RNF-01 de la Entrega 2)
    readonly property int alturaBoton: Math.round(48 * escala)
    readonly property int radio: 8
    readonly property int margen: Math.round(12 * escala)
}
