import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C1 · Resumen de invernaderos (contenedor principal)
// v2: tarjetas más compactas, estado con etiquetas de símbolo, botón explícito
// «Ver detalles del invernadero N» y carrusel deslizable para más invernaderos.
Rectangle {
    id: pantalla
    property string nombrePantalla: "resumen"
    readonly property var app: ApplicationWindow.window
    readonly property var ruta: [ { t: "Resumen de invernaderos", ir: null } ]
    color: Tema.fondo

    function manualesEn(inv) {
        return Datos.equipos.filter(function (e) { return e.inv === inv && e.manual }).length
    }
    function equipoDe(inv, tipo) {
        var l = Datos.equipos.filter(function (e) { return e.inv === inv && e.tipo === tipo })
        return l.length ? l[0] : null
    }
    // Línea de riego de la tarjeta: sensor sin datos > regando > próximo riego
    function textoRiego(d) {
        for (var i = 0; i < d.sectores.length; i++)
            if (d.sectores[i].hum < 0) return "Sensor suelo " + d.sectores[i].sector + ": sin datos"
        var regando = d.sectores.filter(function (s) { return s.regando }).map(function (s) { return s.sector })
        if (regando.length) return "Regando sector " + regando.join(", ")
        var l = Datos.programas.filter(function (p) { return p.inv === d.id && p.proximo !== "—" })
        l.sort(function (a, b) { return (a.proximo.indexOf("Hoy") === 0 ? 0 : 1) - (b.proximo.indexOf("Hoy") === 0 ? 0 : 1) || a.horas.localeCompare(b.horas) })
        return "Riego: próximo " + (l.length ? l[0].proximo.replace("Hoy ", "").replace("Mañana", "mañana") : "ninguno")
    }

    // 3 invernaderos + la tarjeta para añadir otro. Es fija: cada tarjeta lee
    // sus datos de Datos.invernaderos, así el carrusel no se rehace al cambiar
    readonly property var tarjetas: [{ id: 1 }, { id: 2 }, { id: 3 }, { id: 0 }]

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: Tema.margen

        ListView {
            id: carrusel
            Layout.fillWidth: true
            Layout.fillHeight: true
            orientation: ListView.Horizontal
            spacing: Tema.margen
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: pantalla.tarjetas
            readonly property real anchoTarjeta: (width - 2 * spacing) / 3

            ScrollBar.horizontal: barraCarrusel

            delegate: Loader {
                required property var modelData
                width: carrusel.anchoTarjeta
                height: carrusel.height
                sourceComponent: modelData.id === 0 ? tarjetaNueva : tarjetaInvernadero
                property var inv: modelData
            }
        }

        // Barra para deslizar el carrusel (más invernaderos a la derecha)
        ScrollBar {
            id: barraCarrusel
            Layout.fillWidth: true
            orientation: Qt.Horizontal
            policy: ScrollBar.AlwaysOn
            implicitHeight: Math.round(12 * Tema.escala)
            contentItem: Rectangle { implicitHeight: 10; radius: 5; color: Tema.textoSuave }
            background: Rectangle { radius: 5; color: Tema.bordeSuave }
        }

        Tarjeta {
            Layout.fillWidth: true
            implicitHeight: Math.round(46 * Tema.escala)
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Tema.margen
                anchors.rightMargin: Tema.margen
                spacing: 24
                Text { text: "EXTERIOR"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
                Text { text: Datos.exterior; font.pixelSize: Tema.tNormal; color: Tema.texto }
                Item { Layout.fillWidth: true }
                Text { text: "Datos del simulador · " + Datos.hora; font.pixelSize: Tema.tPeque; color: Tema.textoSuave }
            }
        }
    }

    Component {
        id: tarjetaInvernadero
        Tarjeta {
            id: tarjeta
            readonly property int numero: parent && parent.inv ? parent.inv.id : 1
            // Datos actuales del invernadero (el modelo del carrusel no cambia)
            readonly property var d: Datos.invernaderos.length >= numero ? Datos.invernaderos[numero - 1] : null
            readonly property var alarma: d && d.alarma.id !== undefined ? d.alarma : null
            readonly property bool conAlarma: alarma !== null && alarma.prioridad !== "media"
            readonly property bool frio: alarma !== null && alarma.tipo === "helada"
            readonly property int manuales: pantalla.manualesEn(numero)
            readonly property var calef: pantalla.equipoDe(numero, "calefaccion")
            readonly property var vent: pantalla.equipoDe(numero, "ventana")
            destacada: conAlarma && alarma.sinReconocer

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tema.margen
                spacing: 2

                RowLayout {
                    spacing: 8
                    Text { text: tarjeta.d ? tarjeta.d.nombre : ""; font.pixelSize: Tema.tTitulo; font.bold: true; color: Tema.texto }
                    Text { text: tarjeta.d ? tarjeta.d.cultivo : ""; font.pixelSize: Tema.tNormal; color: Tema.textoSuave }
                }
                Flow {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    spacing: 4
                    Etiqueta {
                        texto: tarjeta.manuales > 0 ? "■ " + tarjeta.manuales + (tarjeta.manuales === 1 ? " equipo en MANUAL" : " equipos en MANUAL") : "⟳ Automático"
                        tipo: tarjeta.manuales > 0 ? "manual" : "auto"
                    }
                    Etiqueta {
                        texto: tarjeta.conAlarma ? tarjeta.alarma.etiqueta.substring(0, 2) + tarjeta.alarma.que.toUpperCase() + " · " + tarjeta.alarma.textoEstado.split(" · ")[0].toLowerCase()
                               : (tarjeta.d && tarjeta.d.numMedias > 0 ? "◆ " + tarjeta.d.numMedias + (tarjeta.d.numMedias === 1 ? " aviso medio" : " avisos medios") : "✓ Sin alarmas")
                        tipo: tarjeta.conAlarma ? tarjeta.alarma.prioridad : (tarjeta.d && tarjeta.d.numMedias > 0 ? "media" : "neutra")
                    }
                }
                RowLayout {
                    Layout.topMargin: 2
                    spacing: 8
                    Text {
                        text: (tarjeta.d ? Datos.formato(tarjeta.d.temp, 1) : "—") + " °C"
                              + (tarjeta.d && tarjeta.d.tendencia < -0.3 ? " ↓" : tarjeta.d && tarjeta.d.tendencia > 0.3 ? " ↑" : "")
                        font.pixelSize: Tema.tGrande
                        font.bold: true
                        color: tarjeta.frio && tarjeta.d.temp < tarjeta.d.limiteHelada ? Tema.critica : Tema.texto
                    }
                    Text { text: "temperatura\ninterior"; font.pixelSize: Tema.tPeque; color: Tema.textoSuave; lineHeight: 0.9 }
                }
                RowLayout {
                    spacing: 6
                    Text { text: (tarjeta.d ? tarjeta.d.hr : 0) + " %"; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto }
                    Text { text: "humedad del aire"; font.pixelSize: Tema.tNormal; color: Tema.textoSuave }
                }
                Rectangle { Layout.fillWidth: true; Layout.topMargin: 2; Layout.bottomMargin: 2; height: 1; color: Tema.bordeSuave }
                Text {
                    text: "Calefacción: " + (tarjeta.calef ? Datos.textoEstado(tarjeta.calef).toLowerCase() + (tarjeta.calef.manual ? " (manual)" : "") : "—")
                    font.pixelSize: Tema.tNormal
                    font.bold: tarjeta.calef !== null && tarjeta.calef.manual
                    color: Tema.texto
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Text {
                    text: "Ventanas: " + (tarjeta.vent ? Datos.textoEstado(tarjeta.vent).toLowerCase() : "—")
                    font.pixelSize: Tema.tNormal
                    color: Tema.texto
                }
                Text {
                    readonly property string riego: tarjeta.d ? pantalla.textoRiego(tarjeta.d) : ""
                    text: riego
                    font.pixelSize: Tema.tNormal
                    font.bold: riego.indexOf("sin datos") >= 0
                    color: Tema.texto
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
                Item { Layout.fillHeight: true }
                Boton {
                    text: "Ver detalles del invernadero " + tarjeta.numero + " ›"
                    principal: tarjeta.conAlarma
                    Layout.fillWidth: true
                    onClicked: pantalla.app.navegar("detalle", { invernadero: tarjeta.numero }, true)
                }
            }
        }
    }

    Component {
        id: tarjetaNueva
        Rectangle {
            radius: 10
            color: Tema.superficie
            border.color: Tema.borde
            border.width: 2
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8
                Text { text: "+"; font.pixelSize: Math.round(56 * Tema.escala); color: Tema.textoSuave; Layout.alignment: Qt.AlignHCenter }
                Text { text: "Añadir invernadero"; font.pixelSize: Tema.tMedio; font.bold: true; color: Tema.texto; Layout.alignment: Qt.AlignHCenter }
                Text { text: "Solo Experto · Configuración"; font.pixelSize: Tema.tPeque; color: Tema.textoSuave; Layout.alignment: Qt.AlignHCenter }
                Boton {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 8
                    text: "Añadir…"
                    enabled: !!pantalla.app && pantalla.app.esExperto
                    onClicked: pantalla.app.avisar("En la aplicación final se añadiría desde «Más › Configuración de la instalación». No forma parte de las tareas de esta prueba.")
                }
            }
        }
    }
}
