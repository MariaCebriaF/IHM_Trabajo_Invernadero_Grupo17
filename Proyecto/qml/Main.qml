import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Invernadero

// Ventana principal: barra superior, banner de alarmas, barra de navegación,
// ruta de navegación y una pila de pantallas (contenedores C1 a C16).
// Entrega 5: conectada al simulador a través de la lógica en C++ (Sistema).
// El panel del facilitador (F8) provoca los fallos de la demostración.
ApplicationWindow {
    id: ventana

    property bool modoOficina: false
    property bool panelFacilitador: false
    width: modoOficina ? 1920 : 1024
    height: modoOficina ? 1080 : 600
    minimumWidth: 1024
    minimumHeight: 600
    visible: true
    title: "Invernaderos · supervisión"
    color: Tema.fondo

    // Colores de los controles estándar (campos, casillas) según el tema
    palette.window: Tema.fondo
    palette.windowText: Tema.texto
    palette.base: Tema.superficie
    palette.text: Tema.texto
    palette.button: Tema.superficie
    palette.buttonText: Tema.texto
    palette.highlight: Tema.primario
    palette.highlightedText: Tema.sobrePrimario
    palette.placeholderText: Tema.textoSuave
    palette.mid: Tema.borde
    palette.dark: Tema.borde

    // ---------------------------------------------------------------- sesión
    property string usuario: ""
    property string rol: ""        // "Experto" | "Operario" | "Investigador/Estudiante"
    readonly property bool sesionIniciada: usuario !== ""
    readonly property bool esExperto: rol === "Experto"
    readonly property bool puedeActuar: rol === "Experto" || rol === "Operario"
    readonly property bool esInvestigador: rol === "Investigador/Estudiante"
    readonly property string motivoSoloConsulta: "Su rol solo permite consultar"
    readonly property string puesto: modoOficina ? "Oficina" : "Caseta de riego"

    onModoOficinaChanged: Tema.escala = modoOficina ? 1.25 : 1.0
    Component.onCompleted: Tema.escala = modoOficina ? 1.25 : 1.0

    // Devuelve { ok, error }. Los usuarios y roles los comprueba Sistema (C++).
    function iniciarSesion(nombreUsuario, clave, recordar) {
        var r = Sistema.iniciarSesion(nombreUsuario, clave)
        if (!r.ok) return r
        usuario = r.nombre
        rol = r.rol
        // Solo se recuerda el usuario, nunca la contraseña: el panel es compartido
        Datos.usuarioRecordado = recordar ? nombreUsuario.trim() : ""
        navegar("resumen", {}, false)
        return r
    }

    function cerrarSesion() {
        Sistema.cerrarSesion(usuario)
        usuario = ""
        rol = ""
        pila.clear()
    }

    // ---------------------------------------------------------------- navegación
    property string pantallaActual: "resumen"
    readonly property var archivos: ({
        "resumen": "PantallaResumen.qml",
        "detalle": "PantallaDetalle.qml",
        "equipos": "PantallaEquipos.qml",
        "alarma": "PantallaAlarma.qml",
        "alarmas": "PantallaAlarmas.qml",
        "tendencias": "PantallaTendencias.qml",
        "riego": "PantallaRiego.qml",
        "editor": "PantallaEditorPrograma.qml",
        "limites": "PantallaLimites.qml",
        "mas": "PantallaMas.qml"
    })
    // Entrada de la barra de navegación que se marca para cada pantalla
    readonly property var seccion: ({
        "resumen": "resumen", "detalle": "resumen", "equipos": "equipos",
        "alarma": "alarmas", "alarmas": "alarmas", "tendencias": "tendencias",
        "riego": "riego", "editor": "riego", "limites": "limites", "mas": "mas"
    })

    // apilar = true: se puede volver con «‹ Volver»; false: se empieza de cero
    function navegar(nombre, propiedades, apilar) {
        var url = Qt.resolvedUrl(archivos[nombre])
        if (!apilar) pila.clear()
        pila.push(url, propiedades || {})
        pantallaActual = nombre
    }
    function volver() {
        if (pila.depth > 1) {
            pila.pop()
            pantallaActual = pila.currentItem && pila.currentItem.nombrePantalla
                             ? pila.currentItem.nombrePantalla : "resumen"
        } else {
            navegar("resumen", {}, false)
        }
    }

    // Ruta de navegación: la define cada pantalla (propiedad «ruta») y se le
    // añade el diálogo abierto. Cada elemento: { t: texto, ir: acción o null }.
    property string pasoDialogo: ""
    readonly property var ruta: {
        var r = pila.currentItem && pila.currentItem.ruta ? pila.currentItem.ruta.slice() : []
        if (pasoDialogo !== "") r.push({ t: pasoDialogo, ir: null })
        return r
    }

    // ---------------------------------------------------------------- órdenes y diálogos
    // opciones: { titulo, texto, detalle, ahora, despues, puntos[], tabla[[campo, antes, después]],
    //             aviso, boton, paso (texto para la ruta), alAceptar }
    function confirmar(opciones) {
        dialogoConfirmacion.abrir(opciones)
    }

    // Orden manual sobre un equipo (CU-02): confirmación con «Ahora → Después»
    function pedirOrden(idEquipo, activar) {
        var e = Datos.equipo(idEquipo)
        var verbo = activar ? Datos.verboActivar(e.tipo) : Datos.verboDesactivar(e.tipo)
        var objeto = (e.tipo === "calefaccion" ? "la calefacción" : e.tipo === "ventana" ? "las ventanas cenitales"
                      : e.tipo === "malla" ? "las mallas de sombreo" : e.nombre.toLowerCase())
        confirmar({
            titulo: "Confirmar orden",
            texto: verbo + " " + objeto + " del invernadero " + e.inv,
            ahora: Datos.textoEstado(e) + (e.manual ? " · MANUAL" : " · AUTO"),
            despues: Datos.estadoTras(e, activar) + " · MANUAL",
            puntos: Datos.consecuencias(e, activar),
            boton: verbo + " " + objeto.replace(/^(la|las|el|los) /, ""),
            paso: "Confirmar",
            alAceptar: function () { Datos.ordenarEquipo(e.id, activar, ventana.usuario) }
        })
    }
    function pedirAutomatico(idEquipo) {
        var e = Datos.equipo(idEquipo)
        confirmar({
            titulo: "Confirmar cambio de modo",
            texto: e.nombre + " del invernadero " + e.inv + ": volver a automático",
            ahora: Datos.textoEstado(e) + " · MANUAL",
            despues: "Lo decide el sistema · AUTO",
            puntos: ["El control automático volverá a actuar según las consignas del invernadero.",
                     "Puede que cambie de estado en unos segundos."],
            boton: "⟳ Volver a automático",
            paso: "Confirmar",
            alAceptar: function () { Datos.devolverAutomatico(e.id, ventana.usuario) }
        })
    }
    function avisar(texto) {
        aviso.texto = texto
        aviso.open()
    }

    // ---------------------------------------------------------------- interfaz
    PantallaLogin {
        anchors.fill: parent
        visible: !ventana.sesionIniciada
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        visible: ventana.sesionIniciada

        BarraSuperior { Layout.fillWidth: true }

        // El Investigador/Estudiante no ve el banner (matriz T4, Entrega 3 §5.5)
        BannerAlarmas {
            Layout.fillWidth: true
            visible: !ventana.esInvestigador
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            BarraNavegacion { Layout.fillHeight: true }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                BarraRuta { Layout.fillWidth: true; elementos: ventana.ruta }

                StackView {
                    id: pila
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    pushEnter: null
                    pushExit: null
                    popEnter: null
                    popExit: null
                    replaceEnter: null
                    replaceExit: null
                }
            }
        }
    }

    DialogoConfirmacion {
        id: dialogoConfirmacion
        onOpened: ventana.pasoDialogo = paso
        onClosed: ventana.pasoDialogo = ""
    }

    Popup {
        id: aviso
        property string texto: ""
        anchors.centerIn: Overlay.overlay
        modal: true
        padding: 20
        Overlay.modal: Rectangle { color: Tema.velo }
        background: Rectangle { radius: 10; color: Tema.superficie; border.color: Tema.primario; border.width: 2 }
        contentItem: ColumnLayout {
            spacing: 14
            Text {
                text: aviso.texto
                font.pixelSize: Tema.tNormal
                color: Tema.texto
                wrapMode: Text.WordWrap
                Layout.preferredWidth: Math.round(440 * Tema.escala)
            }
            Boton {
                text: "Entendido"
                principal: true
                Layout.alignment: Qt.AlignRight
                onClicked: aviso.close()
            }
        }
    }

    // ---------------------------------------------------------------- facilitador de la demostración
    // Panel del simulador: provoca y retira fallos, cambia la velocidad.
    PanelSimulador {
        id: panelSimulador
        visible: ventana.panelFacilitador
        onCerrar: ventana.panelFacilitador = false
    }
    Shortcut { sequence: "F8"; onActivated: ventana.panelFacilitador = !ventana.panelFacilitador }
    Shortcut { sequence: "F2"; onActivated: Sistema.provocarFallo("helada", 0, "") }
    Shortcut { sequence: "F3"; onActivated: Sistema.quitarFallos() }
    Shortcut { sequence: "F4"; onActivated: Sistema.reiniciarEscenario() }
    Shortcut { sequence: "F5"; onActivated: ventana.modoOficina = !ventana.modoOficina }
    Shortcut { sequence: "F6"; onActivated: Tema.altoContraste = !Tema.altoContraste }
}
