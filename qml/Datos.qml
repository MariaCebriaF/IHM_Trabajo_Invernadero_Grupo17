pragma Singleton
import QtQuick

// Datos de ejemplo del prototipo (escenarios E2 y E4 de la Entrega 2).
// No hay simulador: los cambios de estado los provoca el usuario o el
// facilitador de la prueba con las teclas F2 a F5 (ver Main.qml).
QtObject {
    id: datos

    // Usuario recordado en este puesto (casilla «Recordar» del inicio de sesión).
    // En el prototipo solo dura mientras la aplicación está abierta.
    property string usuarioRecordado: ""

    // ---------------------------------------------------------------- invernaderos
    readonly property var invernaderos: [
        { id: 1, nombre: "Invernadero 1", cultivo: "Pimiento", hr: 71 },
        { id: 2, nombre: "Invernadero 2", cultivo: "Tomate", hr: 88 },
        { id: 3, nombre: "Invernadero 3", cultivo: "Tomate", hr: 80 }
    ]
    property real temp1: 9.8
    property real temp2: 1.2
    property real temp3: 6.9
    readonly property string exterior: "−2,4 °C · 93 % HR · 0 W/m²"

    function temperatura(inv) {
        return inv === 1 ? temp1 : (inv === 2 ? temp2 : temp3)
    }
    function formato(valor, decimales) {
        return valor.toFixed(decimales).replace(".", ",")
    }

    // ---------------------------------------------------------------- alarma de helada
    // "ninguna" | "activa" (sin reconocer) | "reconocida" (causa activa)
    // | "resuelta" (sin reconocer). Estados de la sección 5.4 de la Entrega 3.
    property string estadoHelada: "activa"
    property string reconocidaPor: ""
    property string horaReconocida: ""

    readonly property bool heladaVisible: estadoHelada !== "ninguna"
    readonly property bool heladaSinReconocer: estadoHelada === "activa" || estadoHelada === "resuelta"
    readonly property int numCriticas: heladaVisible ? 1 : 0
    readonly property int numAltas: 0
    readonly property int numMedias: 1   // sensor sin datos (sector B, reconocida)

    function textoEstadoHelada() {
        if (estadoHelada === "activa") return "Sin reconocer"
        if (estadoHelada === "reconocida") return "Reconocida · causa activa"
        if (estadoHelada === "resuelta") return "Resuelta · sin reconocer"
        return "Cerrada"
    }

    function reconocerHelada(usuario) {
        reconocidaPor = usuario
        horaReconocida = horaActual()
        registrar("Alarma de helada del invernadero 2 reconocida", usuario)
        estadoHelada = (estadoHelada === "resuelta") ? "ninguna" : "reconocida"
    }

    // Teclas del facilitador
    function lanzarHelada() {
        temp2 = 1.2
        estadoHelada = "activa"
        reconocidaPor = ""
        registrar("Alarma de helada del invernadero 2 (1,2 °C)", "sistema")
    }
    function resolverHelada() {
        temp2 = 4.5
        if (estadoHelada === "activa") estadoHelada = "resuelta"
        else if (estadoHelada === "reconocida") estadoHelada = "ninguna"
        registrar("Helada del invernadero 2 resuelta (4,5 °C)", "sistema")
        recordatorioManual = equipos.some(function (e) { return e.inv === 2 && e.manual })
    }
    function reiniciar() {
        estadoHelada = "activa"
        reconocidaPor = ""
        temp2 = 1.2
        equipos = equiposIniciales()
        programas = programasIniciales()
        limites = limitesIniciales()
        historico = historicoInicial()
        recordatorioManual = false
    }

    // Aviso de equipos que siguen en manual al resolverse la alarma (RF-30)
    property bool recordatorioManual: false

    // ---------------------------------------------------------------- equipos
    property var equipos: equiposIniciales()

    function equiposIniciales() {
        return [
            { id: "i1-bomba", inv: 1, nombre: "Bomba 1", tipo: "bomba", activo: false, manual: false, desde: "", orden: "" },
            { id: "i1-cal", inv: 1, nombre: "Calefacción", tipo: "calefaccion", activo: true, manual: false, desde: "", orden: "" },
            { id: "i1-ven", inv: 1, nombre: "Ventanas cenitales", tipo: "ventana", activo: false, manual: false, desde: "", orden: "" },
            { id: "i2-cal", inv: 2, nombre: "Calefacción", tipo: "calefaccion", activo: false, manual: true, desde: "ayer 17:40", orden: "" },
            { id: "i2-ven", inv: 2, nombre: "Ventanas cenitales", tipo: "ventana", activo: false, manual: false, desde: "", orden: "" },
            { id: "i2-mal", inv: 2, nombre: "Mallas de sombreo", tipo: "malla", activo: false, manual: false, desde: "", orden: "" },
            { id: "i2-vA", inv: 2, nombre: "Válvula sector A", tipo: "valvula", activo: false, manual: false, desde: "", orden: "" },
            { id: "i3-cal", inv: 3, nombre: "Calefacción", tipo: "calefaccion", activo: true, manual: false, desde: "", orden: "" },
            { id: "i3-bomba", inv: 3, nombre: "Bomba 2", tipo: "bomba", activo: false, manual: false, desde: "", orden: "" },
            { id: "i3-ven", inv: 3, nombre: "Ventanas cenitales", tipo: "ventana", activo: false, manual: false, desde: "", orden: "" }
        ]
    }

    function equipo(id) {
        for (var i = 0; i < equipos.length; i++)
            if (equipos[i].id === id) return equipos[i]
        return null
    }

    function textoEstado(e) {
        if (e.orden !== "") return e.orden
        switch (e.tipo) {
        case "calefaccion": return e.activo ? "Encendida" : "Apagada"
        case "ventana": return e.activo ? "Abiertas 100 %" : "Cerradas 0 %"
        case "malla": return e.activo ? "Extendidas" : "Recogidas"
        case "bomba": return e.activo ? "En marcha" : "Parada"
        default: return e.activo ? "Abierta" : "Cerrada"
        }
    }
    function verboActivar(tipo) {
        switch (tipo) {
        case "calefaccion": return "Encender"
        case "malla": return "Extender"
        case "bomba": return "Arrancar"
        default: return "Abrir"
        }
    }
    function verboDesactivar(tipo) {
        switch (tipo) {
        case "calefaccion": return "Apagar"
        case "malla": return "Recoger"
        case "bomba": return "Parar"
        default: return "Cerrar"
        }
    }

    // Estado que tendrá el equipo tras la orden (para «Ahora → Después»)
    function estadoTras(e, activar) {
        return textoEstado(Object.assign({}, e, { activo: activar, orden: "" }))
    }
    // «Qué va a pasar» en el diálogo de confirmación
    function consecuencias(e, activar) {
        var l = []
        switch (e.tipo) {
        case "calefaccion":
            l.push(activar ? "La temperatura empezará a subir en unos minutos."
                           : "La temperatura bajará; no se encenderá sola mientras esté en manual.")
            break
        case "ventana":
            l.push(activar ? "Entrará aire de fuera: la temperatura y la humedad bajarán."
                           : "Se retendrá el calor y subirá la humedad.")
            break
        case "malla":
            l.push(activar ? "Bajará la radiación y la temperatura dentro del invernadero."
                           : "Entrará más luz y subirá la temperatura con el sol.")
            break
        default:
            l.push(activar ? "Empezará a circular agua por el sector." : "Se cortará el agua del sector.")
        }
        l.push("Pasará a MANUAL: el control automático no lo moverá.")
        if (e.id === "i2-cal" && heladaVisible)
            l.push("Cuando pase la helada, el sistema le recordará devolverla a automático.")
        else
            l.push("Para devolverlo, pulse «⟳ A automático».")
        return l
    }

    function cambiarEquipo(id, cambios) {
        var copia = []
        for (var i = 0; i < equipos.length; i++) {
            var e = Object.assign({}, equipos[i])
            if (e.id === id) Object.assign(e, cambios)
            copia.push(e)
        }
        equipos = copia
    }

    // Orden manual: "Enviada" -> "Confirmada hh:mm" tras un segundo (RF-29)
    property var ordenPendiente: null
    property Timer temporizadorOrden: Timer {
        interval: 1200
        onTriggered: {
            var p = datos.ordenPendiente
            if (!p) return
            datos.cambiarEquipo(p.id, { activo: p.activo, orden: "" })
            datos.ordenPendiente = null
            if (p.id === "i2-cal" && p.activo) datos.temp2 = 1.4
        }
    }
    function ordenarEquipo(id, activar, usuario) {
        var e = equipo(id)
        cambiarEquipo(id, { manual: true, desde: horaActual(), orden: "Orden enviada…" })
        ordenPendiente = { id: id, activo: activar }
        temporizadorOrden.restart()
        registrar(e.nombre + " del invernadero " + e.inv + " → "
                  + (activar ? verboActivar(e.tipo) : verboDesactivar(e.tipo)).toLowerCase()
                  + " en manual", usuario)
    }
    function devolverAutomatico(id, usuario) {
        var e = equipo(id)
        cambiarEquipo(id, { manual: false, desde: "", orden: "" })
        registrar(e.nombre + " del invernadero " + e.inv + " → automático", usuario)
        if (!equipos.some(function (x) { return x.inv === 2 && x.manual }))
            recordatorioManual = false
    }
    function equiposEnManual() {
        return equipos.filter(function (e) { return e.manual }).length
    }

    // ---------------------------------------------------------------- riego
    property var programas: programasIniciales()

    function programasIniciales() {
        return [
            // hum: humedad del suelo actual (-1 = sin datos); minimo: por debajo, conviene regar
            { inv: 3, sector: "A", hum: 41, minimo: 30, sinDatosDesde: "", duracion: 10, horas: "08:00", dias: "Todos los días", condicion: false, umbral: 30, estado: "Activo", proximo: "Hoy 08:00" },
            { inv: 3, sector: "B", hum: 33, minimo: 30, sinDatosDesde: "", duracion: 80, horas: "07:00", dias: "Todos los días", condicion: false, umbral: 35, estado: "Suspendido", proximo: "—" },
            { inv: 3, sector: "C", hum: -1, minimo: 30, sinDatosDesde: "05:40", duracion: 8, horas: "09:00", dias: "Todos los días", condicion: false, umbral: 30, estado: "Activo", proximo: "Hoy 09:00" },
            { inv: 3, sector: "D", hum: 36, minimo: 30, sinDatosDesde: "", duracion: 6, horas: "15:00", dias: "Todos los días", condicion: false, umbral: 30, estado: "Sin activar", proximo: "—" },
            { inv: 1, sector: "A", hum: 38, minimo: 30, sinDatosDesde: "", duracion: 8, horas: "08:30", dias: "Cada 2 días", condicion: true, umbral: 32, estado: "Activo", proximo: "Mañana 08:30" },
            { inv: 2, sector: "A", hum: 34, minimo: 25, sinDatosDesde: "", duracion: 6, horas: "08:00", dias: "Cada 2 días", condicion: true, umbral: 25, estado: "Activo", proximo: "Hoy 08:00" },
            { inv: 2, sector: "B", hum: -1, minimo: 25, sinDatosDesde: "05:40", duracion: 8, horas: "09:00", dias: "Todos los días", condicion: false, umbral: 30, estado: "Activo", proximo: "Hoy 09:00" }
        ]
    }

    // Duración habitual de un riego según el cultivo (para avisar de valores raros)
    function duracionHabitual(inv) {
        return invernaderos[inv - 1].cultivo === "Tomate" ? "6–12 min" : "5–10 min"
    }
    function duracionAtipica(p) { return p.duracion > 20 }

    // ---------------------------------------------------------------- límites y consignas
    // Valores recomendados por cultivo; «Restaurar valores» vuelve a ellos.
    function limitesCultivo(cultivo) {
        var tomate = cultivo === "Tomate"
        return [
            { id: "helada", nombre: "Límite de helada (alarma crítica)", unidad: "°C", valor: 3.0, dec: 1, min: 2, max: 5,
              efecto: "La alarma de helada saltará por debajo de" },
            { id: "tmax", nombre: "Temperatura máxima (alarma alta)", unidad: "°C", valor: tomate ? 30.0 : 32.0, dec: 1, min: tomate ? 28 : 30, max: tomate ? 32 : 34,
              efecto: "La alarma de calor saltará por encima de" },
            { id: "hsuelo", nombre: "Humedad del suelo mínima", unidad: "%", valor: tomate ? 30 : 28, dec: 0, min: 25, max: 35,
              efecto: "Los sectores se marcarán «por regar» por debajo de" },
            { id: "calef", nombre: "Encender calefacción por debajo de", unidad: "°C", valor: 5.0, dec: 1, min: 4, max: 8,
              efecto: "La calefacción automática se encenderá por debajo de" },
            { id: "vent", nombre: "Abrir ventanas por encima de", unidad: "°C", valor: 26.0, dec: 1, min: 24, max: 28,
              efecto: "Las ventanas automáticas se abrirán por encima de" },
            { id: "mallas", nombre: "Extender mallas por encima de", unidad: "W/m²", valor: 700, dec: 0, min: 600, max: 800,
              efecto: "Las mallas se extenderán con una radiación mayor de" }
        ]
    }
    property var limites: limitesIniciales()
    function limitesIniciales() {
        return [ limitesCultivo(invernaderos[0].cultivo),
                 limitesCultivo(invernaderos[1].cultivo),
                 limitesCultivo(invernaderos[2].cultivo) ]
    }
    function guardarLimites(inv, valores, usuario) {
        var copia = limites.slice()
        var lista = copia[inv - 1].map(function (l) { return Object.assign({}, l) })
        for (var i = 0; i < lista.length; i++)
            if (valores[lista[i].id] !== undefined) lista[i].valor = valores[lista[i].id]
        copia[inv - 1] = lista
        limites = copia
        registrar("Límites y consignas del invernadero " + inv + " modificados", usuario)
    }

    function textoPrograma(p) {
        var t = p.duracion + " min · " + p.dias.toLowerCase() + " · " + p.horas
        if (p.condicion) t += " · si humedad < " + p.umbral + " %"
        return t
    }
    function buscarPrograma(inv, sector) {
        for (var i = 0; i < programas.length; i++)
            if (programas[i].inv === inv && programas[i].sector === sector) return programas[i]
        return null
    }
    function guardarPrograma(inv, sector, cambios, usuario) {
        var copia = []
        for (var i = 0; i < programas.length; i++) {
            var p = Object.assign({}, programas[i])
            if (p.inv === inv && p.sector === sector) Object.assign(p, cambios)
            copia.push(p)
        }
        programas = copia
        registrar("Programa del sector " + sector + " (invernadero " + inv + ") modificado", usuario)
    }

    // ---------------------------------------------------------------- histórico y registro
    property var historico: historicoInicial()

    function historicoInicial() {
        return [
            { hora: "04:56", tipo: "Notificación", texto: "Ventanas del invernadero 2 cerradas (automático)", usuario: "sistema" },
            { hora: "04:55", tipo: "Alarma", texto: "Helada en el invernadero 2 (1,2 °C, límite 3,0 °C)", usuario: "sistema" },
            { hora: "03:50", tipo: "Sugerencia", texto: "La temperatura del invernadero 2 se acerca al límite de helada", usuario: "sistema" },
            { hora: "ayer 17:40", tipo: "Acción", texto: "Calefacción del invernadero 2 → apagar en manual", usuario: "instalador" }
        ]
    }

    function registrar(texto, usuario) {
        var copia = historico.slice()
        copia.unshift({ hora: horaActual(), tipo: usuario === "sistema" ? "Evento" : "Acción", texto: texto, usuario: usuario })
        historico = copia
    }

    // Para textos con formato (StyledText), donde «<» abriría una etiqueta
    function escapar(t) {
        return t.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }

    function horaActual() {
        return Qt.formatTime(new Date(), "hh:mm")
    }
}
