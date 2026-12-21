# Invernaderos · supervisión (Entrega 5)

Aplicación Qt Quick de supervisión de tres invernaderos (tema A del proyecto de IHM), **conectada a un simulador**. La interfaz está en QML y la lógica en C++.

- Parte del prototipo navegable v2 de la Entrega 4 (mismas pantallas, paleta accesible y cambios tras la evaluación).
- Los datos ya no son de ejemplo: los produce el simulador (`src/simulador.*`) y los procesa la lógica (`src/sistema.*`).
- El histórico de alarmas y eventos se guarda en un fichero y se conserva entre ejecuciones.
- Un **panel del facilitador** (F8) provoca los fallos del enunciado durante la demostración: helada, bomba averiada, sensor sin datos y corte de agua.

## Requisitos

- Qt 6.5 o posterior (probado el QML con Qt 6.12), con los módulos **Qt Quick** y **Qt Quick Controls 2**. No hace falta Qt Charts ni Qt Graphs.
- qmake (incluido con Qt) y un compilador C++17 (GCC, Clang, MinGW o MSVC).

## Compilar y ejecutar en el laboratorio

Con Qt Creator: *Archivo › Abrir archivo o proyecto…* › `prototipo_invernadero.pro` › elegir el kit *Desktop Qt 6.x* › *Ejecutar* (Ctrl+R).

Argumentos útiles (*Proyectos › Ejecutar › Argumentos de la línea de órdenes*):

| Argumento | Efecto |
|---|---|
| `--oficina` | Ventana de 1920 × 1080 (ordenador de la oficina) en lugar de 1024 × 600 (panel de la caseta) |
| `--facilitador` | Abre el panel del simulador al arrancar |

Desde la terminal (Linux o macOS):

```bash
mkdir build && cd build
qmake6 ../prototipo_invernadero.pro     # o la ruta completa: /ruta/a/Qt/6.x/gcc_64/bin/qmake
make -j4
./invernaderos                          # panel de la caseta, 1024 x 600
./invernaderos --oficina --facilitador  # oficina, con el panel del simulador abierto
```

En Windows con MinGW, `mingw32-make` en lugar de `make`; el ejecutable queda en `release\invernaderos.exe` o `debug\invernaderos.exe`. En macOS, `invernaderos.app/Contents/MacOS/invernaderos`.

## Usuarios

| Usuario (cualquier contraseña no vacía) | Rol | Puede |
|---|---|---|
| `amparo` | Operario | Reconocer alarmas y accionar equipos |
| `rafael` | Experto | Lo anterior y cambiar programas de riego y límites |
| `lucia` | Investigador/Estudiante | Solo consultar (sin banner de alarmas) |

## Demostración con fallos

Panel del facilitador: **F8** (o `--facilitador`). Permite cambiar la velocidad de la simulación (tiempo real, 1 s = 1 min, 1 s = 5 min, pausa) y provocar o quitar cada fallo. Atajos:

| Tecla | Efecto |
|---|---|
| F8 | Abre o cierra el panel del simulador |
| F2 | Provoca una helada (la temperatura exterior baja unos 10 °C) |
| F3 | Quita todos los fallos |
| F4 | Reinicia el escenario (03:30, sin fallos, calefacción del invernadero 2 apagada en manual) |
| F5 | Cambia entre panel (1024 × 600) y oficina (1920 × 1080) |
| F6 | Tema de alto contraste |

Guion recomendado (con 1 s = 1 min): entrar como `amparo` → F2 → en unos 40 s salta la alarma crítica de helada del invernadero 2 → abrir la alarma, reconocerla y encender la calefacción → F3 → la alarma se cierra sola y aparece el aviso de devolver la calefacción a automático. Después, desde el panel: bomba 1 averiada, sensor del sector C del invernadero 3 y corte de agua (el manual de usuario tiene el guion completo).

## Arquitectura

```
main.cpp                 crea Simulador y Sistema y los registra para QML (import Invernadero)
src/simulador.h/.cpp     Simulador: 3 invernaderos, clima, actuadores y fallos
src/sistema.h/.cpp       Sistema: control automático, órdenes, alarmas, riego, límites,
                         histórico (fichero), tendencias, CSV y sesión
qml/Datos.qml            adaptador: lee Sistema y da textos y formatos a las pantallas
qml/Main.qml             ventana, sesión, navegación, diálogos y atajos
qml/Tema.qml             paleta accesible y tamaños (singleton)
qml/componentes/         piezas reutilizables (+ PanelSimulador, nuevo)
qml/pantallas/           una pantalla por contenedor de la Entrega 3
```

**El simulador solo se usa a través de su interfaz pública** (propiedades, métodos `Q_INVOKABLE` y señales `minutoSimulado()` y `actualizado()`), y solo lo usa `Sistema`. Para cambiarlo por el del profesor basta con adaptar las llamadas de `src/sistema.cpp` (métodos `estadoReal`, `enviar`, `revisarAlarmas`, `ejecutarRiego` y `alMinuto`); las pantallas no cambian.

Cada lista de `Sistema` (invernaderos, equipos, alarmas, programas, límites) avisa con su propia señal y solo cuando cambia de verdad, para que las vistas QML no se rehagan cada segundo.

### Datos del simulador

| Dato | Detalle |
|---|---|
| Temperatura y humedad interior | Por invernadero; dependen del exterior, la calefacción, el sol, las ventanas y las mallas |
| Temperatura, humedad y radiación exterior | Ciclo diario (mínimo hacia las 05:00, máximo hacia las 17:00) |
| Humedad del suelo | Por sector (A–B en los invernaderos 1 y 2; A–D en el 3); baja con el tiempo y sube al regar |
| Actuadores | Calefacción, ventanas (%), mallas de sombreo, bomba y válvula de cada sector |
| Fallos | `helada`, `bomba` (por invernadero), `sensor` (por invernadero y sector), `agua` |

### Alarmas

| Alarma | Prioridad | Salta cuando | Se resuelve cuando |
|---|---|---|---|
| Helada | ▲ Crítica | Temperatura interior < límite de helada | Supera el límite + 1 °C durante 5 min |
| Temperatura alta | ● Alta | Temperatura interior > máxima | Baja de la máxima − 1 °C durante 5 min |
| Bomba averiada | ● Alta | El variador indica fallo | El variador deja de indicarlo |
| Corte de agua | ● Alta | No hay presión en la red | Vuelve la presión |
| Sensor sin datos | ◆ Media | Un sensor de humedad del suelo no envía datos | Vuelve a enviar datos |

Ciclo de vida (Entrega 3, §5.4): *sin reconocer* → reconocer → *reconocida (causa activa)* → se cierra sola al resolverse. Si se resuelve antes de reconocerla queda *resuelta · sin reconocer* hasta que alguien la reconoce. Al resolverse, si quedan equipos del invernadero en manual, aparece el recordatorio para devolverlos a automático (RF-30).

### Persistencia

| Qué | Dónde |
|---|---|
| Histórico de alarmas y eventos | `historico.jsonl` (una línea JSON por evento) en la carpeta de datos de la aplicación (`QStandardPaths::AppDataLocation`; la ruta exacta se ve en *Más › Registro de acciones*) |
| Usuario recordado | `QSettings` (nunca la contraseña) |
| Exportación CSV | Carpeta *Documentos* del usuario, `invernaderos_temperatura_AAAA-MM-DD_hhmm.csv` |

En `qml.qrc` cada archivo lleva un alias con su nombre, de modo que en el recurso todos quedan en la raíz (`qrc:/`). **Al añadir un QML nuevo** hay que añadirlo a `qml.qrc` con su alias.

## Versión entregada

La versión de la Entrega 5 lleva la etiqueta `entrega5` en el repositorio:

```bash
git add -A && git commit -m "Entrega 5: aplicación conectada al simulador"
git tag -a entrega5 -m "Entrega 5"
git push && git push --tags
```

## Uso de herramientas de IA

Herramienta: **Claude (Anthropic)**. Partes del código generadas con ella y revisadas por el grupo:

- `src/simulador.*` y `src/sistema.*` (simulador propio y lógica completa) y `main.cpp`.
- Adaptación del QML de la Entrega 4 a los datos reales: `Datos.qml`, `BannerAlarmas`, `FilaEquipo`, `PantallaAlarma`, `PantallaAlarmas`, `PantallaResumen`, `PantallaDetalle`, `PantallaRiego`, `PantallaTendencias`, `PantallaMas`, `Main.qml` y el nuevo `PanelSimulador`.
- Este README y el borrador del manual de usuario.

El grupo es responsable de revisarlo, entenderlo y probarlo antes de entregarlo, como exigen las normas de entrega.
