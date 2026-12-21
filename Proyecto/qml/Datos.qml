pragma Singleton
import QtQuick
import Invernadero

// Adaptador entre las pantallas y la lógica en C++ (Entrega 5).
// Los datos vienen del singleton «Sistema» (src/sistema.cpp), que a su vez
// lee el simulador. Aquí solo quedan funciones de presentación (textos,
// verbos, formato de números) para que las pantallas no cambien.
QtObject {
    id: datos

    // ---------------------------------------------------------------- datos del sistema
    readonly property var invernaderos: Sistema.invernaderos
    readonly property var equipos: Sistema.equipos
    readonly property var alarmas: Sistema.alarmas
    readonly property var programas: Sistema.programas
    readonly property var limites: Sistema.limites
    readonly property var historico: Sistema.historico
    readonly property var recordatorio: Sistema.recordatorio
    readonly property string exterior: Sistema.exterior.texto
    readonly property int numCriticas: Sistema.numCriticas
    readonly property int numAltas: Sistema.numAltas
    readonly property int numMedias: Sistema.numMedias
    readonly property string hora: Sistema.hora

    // Usuario recordado en este puesto (se guarda con QSettings)
    property string usuarioRecordado: Sistema.usuarioRecordado
    onUsuarioRecordadoChanged: if (Sistema.usuarioRecordado !== usuarioRecordado) Sistema.usuarioRecordado = usuarioRecordado

    function temperatura(inv) { return invernaderos.length >= inv ? invernaderos[inv - 1].temp : 0 }
    function formato(valor, decimales) {
        var s = Number(valor).toFixed(decimales).replace(".", ",")
        return s.charAt(0) === "-" ? "−" + s.substring(1) : s
    }
    function horaActual() { return Sistema.hora }

    // ---------------------------------------------------------------- alarmas
    readonly property var primeraSinReconocer: {
        for (var i = 0; i < alarmas.length; i++)
            if (alarmas[i].sinReconocer) return alarmas[i]
        return null
    }
    function alarma(id) {
        for (var i = 0; i < alarmas.length; i++)
            if (alarmas[i].id === id) return alarmas[i]
        return null
    }
    function alarmasDe(inv) {
        return alarmas.filter(function (a) { return a.inv === inv || a.tipo === "agua" })
    }
    function reconocer(id, usuario) { Sistema.reconocer(id, usuario) }

    // ---------------------------------------------------------------- equipos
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
        case "bomba": return e.averiado ? "Averiada" : (e.activo ? "En marcha" : "Parada")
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
        return textoEstado(Object.assign({}, e, { activo: activar, orden: "", averiado: false }))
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
            l.push(activar ? "Se regarán todos los sectores del invernadero hasta que la pare."
                           : "Se cortará el agua de todos los sectores; los riegos programados no podrán hacerse.")
            if (activar && e.averiado) l.push("Atención: el variador indica avería; es probable que no arranque.")
        }
        l.push("Pasará a MANUAL: el control automático no lo moverá.")
        var conAlarma = alarmasDe(e.inv).some(function (a) { return a.tipo === "helada" || a.tipo === "calor" })
        if (conAlarma)
            l.push("Cuando se resuelva la alarma, el sistema le recordará devolverlo a automático.")
        else
            l.push("Para devolverlo, pulse «⟳ A automático».")
        return l
    }

    function ordenarEquipo(id, activar, usuario) { Sistema.ordenar(id, activar, usuario) }
    function devolverAutomatico(id, usuario) { Sistema.devolverAutomatico(id, usuario) }
    function descartarRecordatorio() { Sistema.descartarRecordatorio() }
    function equiposEnManual() {
        return equipos.filter(function (e) { return e.manual }).length
    }

    // ---------------------------------------------------------------- riego
    // Duración habitual de un riego según el cultivo (para avisar de valores raros)
    function duracionHabitual(inv) {
        return invernaderos[inv - 1].cultivo === "Tomate" ? "6–12 min" : "5–10 min"
    }
    function duracionAtipica(p) { return p.duracion > 20 }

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
    function guardarPrograma(inv, sector, cambios, usuario) { Sistema.guardarPrograma(inv, sector, cambios, usuario) }

    // ---------------------------------------------------------------- límites y consignas
    function limitesCultivo(cultivo) { return Sistema.limitesCultivo(cultivo) }
    function guardarLimites(inv, valores, usuario) { Sistema.guardarLimites(inv, valores, usuario) }

    // ---------------------------------------------------------------- histórico
    function registrar(texto, usuario) { Sistema.registrar(texto, usuario, "Acción", 0) }

    // Para textos con formato (StyledText), donde «<» abriría una etiqueta
    function escapar(t) {
        return t.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }
}
