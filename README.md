# Supervisión de Invernaderos — Interfaces Humano Máquina (IHM)

---

## Descripción

Aplicación **Qt 6 (Qt Quick / QML + C++)** para la supervisión y el control de tres invernaderos (cultivos de pimiento y tomate), diseñada tanto para un panel táctil de la caseta de riego (`1024×600`) como para un puesto de oficina (`1920×1080`).

---

## Características principales

- **Control automático y manual:** regulación con histéresis de calefacción, ventanas cenitales, mallas de sombreo y bombas de riego. Confirmación de órdenes manuales con diálogo *Ahora → Después*, detección de falta de respuesta (`Sin respuesta`) y recordatorio para devolver equipos a automático tras resolverse una alarma.
- **Gestión de alarmas:** 5 tipos (*Helada*, *Temperatura alta*, *Bomba averiada*, *Corte de agua* y *Sensor sin datos*) con ciclo de vida completo, priorización por símbolo, color y texto, posible causa calculada y panel guiado *«Qué hacer ahora»*.
- **Riego programado y límites:** configuración de programas de riego por sector (con condición de humedad) y límites editables por cultivo para el rol **Experto**.
- **Tendencias e histórico persistente:** gráficas en `Canvas` (1 h, 6 h, 24 h y 3 días) con exportación a **CSV**z y registro de eventos en `historico.jsonl` que se conserva entre ejecuciones.
- **Accesibilidad:** modo de alto contraste (`F6`), vista de oficina (`F5`) y codificación redundante (símbolo + texto + color).
- **Panel del facilitador:** control de velocidad de simulación y provocación de fallos en tiempo real (`F8` o `--facilitador`).

---

## Estructura del repositorio

- `main.cpp` — Arranque de la aplicación, simulación inicial de 4 horas y registro de objetos en QML.
- `prototipo_invernadero.pro` — Archivo de proyecto Qt 6.
- `qml.qrc` — Archivo de recursos QML.
- `src/` — Lógica y simulador en **C++**.
  - `simulador.h` / `simulador.cpp` — Modelo de clima, invernaderos, actuadores y fallos (registrado como singleton `<<Invernadero>>`).
  - `sistema.h` / `sistema.cpp` — Control automático, órdenes manuales, alarmas, riego, límites, histórico (`historico.jsonl`), tendencias, exportación CSV y gestión de sesión (`QSettings`).
- `qml/` — Interfaz en **Qt Quick (QML)**.
  - `Main.qml`, `Tema.qml`, `Datos.qml`, `qmldir` — Ventana principal, tema/alto contraste y adaptador de datos para la interfaz.
  - `pantallas/` — Las 11 vistas: `PantallaLogin.qml`, `PantallaResumen.qml`, `PantallaEquipos.qml`, `PantallaDetalle.qml`, `PantallaAlarmas.qml`, `PantallaAlarma.qml`, `PantallaTendencias.qml`, `PantallaRiego.qml`, `PantallaEditorPrograma.qml`, `PantallaLimites.qml`, `PantallaMas.qml`.
  - `componentes/` — Componentes reutilizables (`BannerAlarmas.qml`, `BarraNavegacion.qml`, `BarraRuta.qml`, `BarraSuperior.qml`, `Boton.qml`, `CabeceraBloque.qml`, `CabeceraEquipos.qml`, `CasillaVerificacion.qml`, `DialogoConfirmacion.qml`, `Etiqueta.qml`, `FilaEquipo.qml`, `PanelSimulador.qml`, `SimboloPrioridad.qml`, `Tarjeta.qml`).

---

## Compilación y ejecución

### Desde Qt Creator
1. Abrir el archivo `prototipo_invernadero.pro` con **Qt Creator** (`Archivo -> Abrir archivo o proyecto`).
2. Seleccionar el kit **Desktop Qt 6** instalado en el laboratorio.
3. Pulsar **Configurar proyecto** y **Ejecutar**.

---

## Usuarios de demostración

| Usuario | Rol | Permisos |
|---|---|---|
| `amparo` | Operario | Ver todo, reconocer alarmas y accionar equipos |
| `rafael` | Experto | Todo lo del operario + editar programas de riego y límites |
| `lucia` | Investigador/Estudiante | Solo consulta (resumen, tendencias e histórico) |

---

## Uso del panel del facilitador (Demostración)

Pensado para probar la aplicación y provocar los fallos del enunciado durante la demostración:

| Tecla | Acción |
|---|---|
| `F8` | Abrir / cerrar el panel del simulador |
| `F2` | Provocar helada (la temperatura exterior baja ~10 °C en ~30 min simulados) |
| `F3` | Quitar todos los fallos |
| `F4` | Reiniciar al escenario inicial (`03:30`, sin fallos, calefacción del inv. 2 apagada en manual) |
| `F5` | Alternar vista de oficina |
| `F6` | Alternar tema de alto contraste |

Desde el panel `F8` también se puede ajustar la velocidad del tiempo simulado (`Tiempo real`, `1 s = 1 min`, `1 s = 5 min`, `Pausa`) y provocar los fallos de **corte de agua**, **bomba averiada** y **sensor de humedad sin datos**.

---

## Documentación adicional

En este repositorio se incluye el **Manual de usuario** (`Manual_de_usuario_IHM.pdf`), donde se ofrece una explicación más detallada y guiada con capturas de pantalla sobre el uso de la aplicación:

- Inicio de sesión y permisos según el rol (*Operario*, *Experto* e *Investigador/Estudiante*).
- Navegación por la pantalla principal, resumen de invernaderos y detalle de sensores y actuadores.
- Gestión paso a paso de alarmas, confirmaciones de órdenes manuales y recordatorios de vuelta a automático.
- Uso de tendencias, exportación de datos a CSV, programación de riego y edición de límites.
- Accesibilidad (modo de alto contraste y vista de oficina), panel del facilitador y solución a problemas frecuentes.
---

## Autores

- **Javier Baena Martín**
- **Adriana Baghdasaryan Hovnatanyan**
- **María F. Cebriá Fernández**
