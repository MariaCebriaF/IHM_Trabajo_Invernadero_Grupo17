import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C12 · Límites y consignas. Solo el Experto modifica; el resto consulta.
// v2: columnas Actual · Nuevo · Recomendado · Qué pasa si lo cambia, aviso de
// valores fuera de lo recomendado, contador de cambios, revisión Antes/Después
// y «Restaurar valores del cultivo» que funciona (con confirmación).
Rectangle {
    id: pantalla
    property string nombrePantalla: "limites"
    property int invernadero: 2
    readonly property var app: ApplicationWindow.window
    readonly property bool puedeEditar: !!app && app.esExperto
    readonly property string cultivo: Datos.invernaderos[invernadero - 1].cultivo
    readonly property var ruta: [
        { t: "Límites", ir: null },
        { t: "Invernadero " + invernadero + " · " + cultivo, ir: null }
    ]
    color: Tema.fondo

    readonly property var actuales: Datos.limites[invernadero - 1]
    // Valores nuevos que se están editando (id -> valor). Vacío = sin cambios.
    property var nuevos: ({})
    onInvernaderoChanged: nuevos = ({})

    function valorDe(l) { return nuevos[l.id] !== undefined ? nuevos[l.id] : l.valor }
    function cambiado(l) { return nuevos[l.id] !== undefined && nuevos[l.id] !== l.valor }
    function fuera(l) { var v = valorDe(l); return v < l.min || v > l.max }
    function paso(l) { return l.unidad === "W/m²" ? 50 : (l.dec > 0 ? 0.5 : 1) }
    function texto(l, v) { return Datos.formato(v, l.dec) + " " + l.unidad }
    readonly property int numCambios: actuales.filter(function (l) { return pantalla.cambiado(l) }).length

    function cambiar(l, signo) {
        var v = Math.round((valorDe(l) + signo * paso(l)) * 10) / 10
        var copia = Object.assign({}, nuevos)
        copia[l.id] = v
        nuevos = copia
    }

    function revisar() {
        var tabla = [], avisos = []
        actuales.forEach(function (l) {
            if (!pantalla.cambiado(l)) return
            tabla.push([l.nombre, pantalla.texto(l, l.valor), pantalla.texto(l, pantalla.valorDe(l))])
            if (pantalla.fuera(l)) avisos.push(l.nombre.toLowerCase() + " (recomendado " + Datos.formato(l.min, 0) + "–" + Datos.formato(l.max, 0) + " " + l.unidad + ")")
        })
        app.confirmar({
            titulo: "Revisar antes de guardar",
            texto: "Invernadero " + invernadero + " · " + numCambios + (numCambios === 1 ? " valor cambiado" : " valores cambiados"),
            tabla: tabla,
            detalle: "El control automático usará los valores nuevos en cuanto los confirme. El cambio quedará registrado a su nombre.",
            aviso: avisos.length ? "Fuera de lo recomendado para " + cultivo.toLowerCase() + ": " + avisos.join("; ") + "." : "",
            textoCancelar: "Volver a editar",
            boton: "Confirmar y aplicar",
            paso: "Revisar",
            alAceptar: function () {
                var v = {}
                pantalla.actuales.forEach(function (l) { if (pantalla.cambiado(l)) v[l.id] = pantalla.valorDe(l) })
                Datos.guardarLimites(pantalla.invernadero, v, pantalla.app.usuario)
                pantalla.nuevos = ({})
            }
        })
    }

    function restaurar() {
        var rec = Datos.limitesCultivo(cultivo)
        var tabla = []
        for (var i = 0; i < rec.length; i++) {
            var l = actuales[i]
            if (pantalla.valorDe(l) !== rec[i].valor)
                tabla.push([l.nombre, pantalla.texto(l, pantalla.valorDe(l)), pantalla.texto(l, rec[i].valor)])
        }
        if (tabla.length === 0) {
            app.avisar("Todos los valores ya son los recomendados para " + cultivo.toLowerCase() + ".")
            return
        }
        app.confirmar({
            titulo: "Restaurar valores del cultivo",
            texto: "Volver a los valores recomendados para " + cultivo.toLowerCase(),
            tabla: tabla,
            detalle: "Los valores restaurados se ven en la columna «Nuevo». No se aplican hasta que pulse «Revisar y guardar».",
            boton: "↺ Restaurar",
            paso: "Restaurar",
            alAceptar: function () {
                var copia = {}
                for (var j = 0; j < rec.length; j++) copia[rec[j].id] = rec[j].valor
                pantalla.nuevos = copia
            }
        })
    }

    readonly property int cActual: Math.round(80 * Tema.escala)
    readonly property int cNuevo: Math.round(190 * Tema.escala)
    readonly property int cRec: Math.round(108 * Tema.escala)
    readonly property int cEfecto: Math.round(220 * Tema.escala)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tema.margen
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: [1, 2, 3]
                delegate: Boton {
                    required property int modelData
                    text: "Inv. " + modelData
                    seleccionado: pantalla.invernadero === modelData
                    onClicked: pantalla.invernadero = modelData
                }
            }
            Text { text: "Cultivo: " + pantalla.cultivo.toLowerCase(); font.pixelSize: Tema.tNormal; color: Tema.textoSuave; Layout.leftMargin: 8 }
            Item { Layout.fillWidth: true }
            Text {
                visible: !pantalla.puedeEditar
                text: "Solo el Experto puede modificar estos valores"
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
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Text { text: "VALOR"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.fillWidth: true; Layout.preferredWidth: 1 }
                    Text { text: "ACTUAL"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cActual; Layout.minimumWidth: pantalla.cActual; Layout.maximumWidth: pantalla.cActual }
                    Text { text: "NUEVO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cNuevo; Layout.minimumWidth: pantalla.cNuevo; Layout.maximumWidth: pantalla.cNuevo; horizontalAlignment: Text.AlignHCenter }
                    Text { text: "RECOMENDADO"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cRec; Layout.minimumWidth: pantalla.cRec; Layout.maximumWidth: pantalla.cRec }
                    Text { text: "QUÉ PASA SI LO CAMBIA"; font.pixelSize: Tema.tPeque; font.bold: true; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cEfecto; Layout.minimumWidth: pantalla.cEfecto; Layout.maximumWidth: pantalla.cEfecto }
                }
                Rectangle { Layout.fillWidth: true; Layout.topMargin: 4; height: 2; color: Tema.texto }
                Repeater {
                    model: pantalla.actuales
                    delegate: Rectangle {
                        id: filaLimite
                        required property var modelData
                        readonly property bool camb: pantalla.cambiado(modelData)
                        readonly property bool fueraRango: pantalla.fuera(modelData)
                        Layout.fillWidth: true
                        implicitHeight: Math.round(46 * Tema.escala)
                        color: camb ? Tema.superficieGris : "transparent"
                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Tema.bordeSuave }
                        RowLayout {
                            anchors.fill: parent
                            spacing: 10
                            Text { text: filaLimite.modelData.nombre; font.pixelSize: Tema.tPeque + 1; font.bold: filaLimite.camb; color: Tema.texto; Layout.fillWidth: true; Layout.preferredWidth: 1; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight }
                            Text { text: pantalla.texto(filaLimite.modelData, filaLimite.modelData.valor); font.pixelSize: Tema.tNormal; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cActual; Layout.minimumWidth: pantalla.cActual; Layout.maximumWidth: pantalla.cActual }
                            RowLayout {
                                Layout.preferredWidth: pantalla.cNuevo; Layout.minimumWidth: pantalla.cNuevo; Layout.maximumWidth: pantalla.cNuevo
                                spacing: 4
                                Boton { compacto: true; text: "−"; Layout.preferredWidth: Math.round(44 * Tema.escala); enabled: pantalla.puedeEditar; onClicked: pantalla.cambiar(filaLimite.modelData, -1) }
                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: Math.round(Tema.alturaBoton * 0.8)
                                    radius: Tema.radio
                                    color: filaLimite.fueraRango ? Tema.altaFondo : Tema.superficie
                                    border.color: filaLimite.fueraRango ? Tema.alta : (filaLimite.camb ? Tema.texto : Tema.borde)
                                    border.width: 2
                                    Text {
                                        anchors.centerIn: parent
                                        text: pantalla.texto(filaLimite.modelData, pantalla.valorDe(filaLimite.modelData))
                                        font.pixelSize: Tema.tNormal
                                        font.bold: filaLimite.camb
                                        color: Tema.texto
                                    }
                                }
                                Boton { compacto: true; text: "+"; Layout.preferredWidth: Math.round(44 * Tema.escala); enabled: pantalla.puedeEditar; onClicked: pantalla.cambiar(filaLimite.modelData, 1) }
                            }
                            Text {
                                text: Datos.formato(filaLimite.modelData.min, 0) + "–" + Datos.formato(filaLimite.modelData.max, 0) + " " + filaLimite.modelData.unidad
                                font.pixelSize: Tema.tPeque; color: Tema.textoSuave; Layout.preferredWidth: pantalla.cRec; Layout.minimumWidth: pantalla.cRec; Layout.maximumWidth: pantalla.cRec
                            }
                            Text {
                                Layout.preferredWidth: pantalla.cEfecto; Layout.minimumWidth: pantalla.cEfecto; Layout.maximumWidth: pantalla.cEfecto
                                text: !filaLimite.camb ? "—"
                                      : (filaLimite.fueraRango ? "● Fuera de lo recomendado. " : "")
                                        + filaLimite.modelData.efecto + " " + pantalla.texto(filaLimite.modelData, pantalla.valorDe(filaLimite.modelData)) + "."
                                font.pixelSize: Tema.tPeque
                                font.bold: filaLimite.camb
                                color: filaLimite.fueraRango ? Tema.alta : Tema.texto
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
                Item { Layout.fillHeight: true }
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    spacing: 10
                    Boton {
                        text: "↺ Restaurar valores del " + pantalla.cultivo.toLowerCase()
                        enabled: pantalla.puedeEditar
                        onClicked: pantalla.restaurar()
                    }
                    Text {
                        Layout.fillWidth: true
                        text: pantalla.numCambios === 0 ? "Sin cambios."
                              : pantalla.numCambios + (pantalla.numCambios === 1 ? " valor cambiado" : " valores cambiados") + ". Nada se aplica hasta que confirme."
                        font.pixelSize: Tema.tNormal
                        font.bold: pantalla.numCambios > 0
                        color: Tema.texto
                        wrapMode: Text.WordWrap
                    }
                    Boton {
                        text: "Descartar"
                        visible: pantalla.numCambios > 0
                        onClicked: pantalla.nuevos = ({})
                    }
                    Boton {
                        text: "Revisar y guardar" + (pantalla.numCambios > 0 ? " (" + pantalla.numCambios + ")" : "")
                        principal: true
                        enabled: pantalla.puedeEditar && pantalla.numCambios > 0
                        onClicked: pantalla.revisar()
                    }
                }
            }
        }
    }
}
