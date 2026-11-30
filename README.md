<div align="center">

<img src="docs/getea67.svg" alt="GETEA67" width="100%">

**VIctory en una PC de gama media: RTX 2060 SUPER 8 GB, Ryzen 5 5600G y 16 GB de RAM.**

Sin comprar nada: todo se arregla en el software.

`Windows 11` · `perfil Series S` · `basado en trustno1-coder/VIctory-NVIDIA` · `GPL-3.0`

</div>

---

> [!NOTE]
> **El trabajo actual está en la rama [`trustno1-gama-media`](https://github.com/codewtato/getea67/tree/trustno1-gama-media).** `main` guarda la base vieja (Belobug / 7900 XTX) y no se actualiza.

## Qué es esto

[VIctory](https://github.com/trustno1-coder/VIctory-NVIDIA) es una capa de compatibilidad que corre
ejecutables de Xbox Series en una PC con Direct3D 12. Los forks grandes se miden en placas de 12 a 32 GB y
con 32 GB de RAM. Acá hacemos lo contrario: **tomamos una PC común y tratamos de que el juego sea jugable en
ella**, midiendo cada cambio antes de quedárnoslo.

La meta: **15 FPS reales**, y **10 FPS firmes manejando**.

> [!IMPORTANT]
> Este repositorio **no trae ningún archivo de ningún juego**: ni ejecutables, ni datos, ni claves.
> Cada uno usa su propia copia, sacada de su propia consola.

## La PC

| | |
|---|---|
| CPU | AMD Ryzen 5 5600G (6 núcleos / 12 hilos) |
| Placa | NVIDIA GeForce RTX 2060 SUPER, 8 GB |
| RAM | 16 GB DDR4 |
| Sistema | Windows 11 |

## Cómo probarlo (5 pasos)

1. **Instalá [Rust](https://rustup.rs)** (una sola vez; la versión la elige el repo solo).
2. **Bajá y compilá** en una consola (PowerShell):
   ```powershell
   git clone -b trustno1-gama-media https://github.com/codewtato/getea67.git
   cd getea67
   cargo build --release -p victory
   ```
   Tarda unos minutos (el programa se optimiza como una sola unidad).
3. **Abrí `Jugar-gama-media.cmd`** (doble clic). La primera vez te pide dónde está `game_scarlett_master.exe`
   de **tu** copia del juego y lo recuerda.
4. **Elegí `2. Precargar y jugar`** la primera vez. Prepara los shaders y los pipelines antes de entrar al mundo:
   **es larga (hasta ~30 minutos en un 5600G)**, pero sin ella el mundo se ve invisible un buen rato y una PC de
   16 GB se puede quedar sin memoria. Después, `1. Jugar`.
5. **Antes de jugar cerrá todo lo de fondo** (Discord, Spotify, el navegador, Wallpaper Engine, el overlay de
   NVIDIA con Alt+Z). Con 16 GB cada GB libre se nota en los tirones.

En el primer arranque `victory.exe` puede preguntar si descarga los archivos de DLSS (de NVIDIA) o de FSR 3 (de AMD)
desde sus repositorios oficiales: respondé `Y`. Si pregunta por **MFG Unlocker**, respondé `N` (no lo probamos).

En el juego: **F1** = menú (DLSS, generación de cuadros FSR 3 2x), **F3** = estadísticas. **Shift** corre.
Para salir, cerrá la ventana del juego, no la consola.

> [!TIP]
> **Para reportar** cómo te anda: opción `3` del launcher abre la carpeta de logs. Abrí un issue con tu CPU, placa,
> RAM, dónde estabas y el último `victory-nvidia-play-*.log`.

## Dónde estamos

FPS reales, sin generación de cuadros, la misma partida, el log de cada vuelta leído segundo a segundo.
Medido el 30/11 **manejando rápido hacia mapa nuevo** (lo más difícil para esta PC):

| | Antes de hoy | **Ahora** |
|---|:---:|:---:|
| FPS (mediana) | 5,4 | **7,2** |
| El 10 % más lento | 0,8 | **3,4** |
| Cuadros de más de 1 segundo | 9,7 % | **3,3 %** |

Al empezar (26/11) eran 0,9 fps. Caminando y en el campo anda a 8–10, con picos de 15; en menús y videos, 30 (el tope
del juego). Con FSR 3 2x (F1) lo que se ve es el doble.

## Lo que aprendimos de esta PC

- **El que manda es la CPU, no la placa.** Preparar cada cuadro lleva 50–80 ms; la placa trabaja 5–20 ms y espera.
  Bajar la resolución casi no cambia nada.
- **16 GB de RAM no alcanzan para el juego más las copias.** El port copia memoria del juego para la placa (unos 3 GB
  en la RAM). En el pueblo la RAM libre baja a 200–300 MB y Windows manda memoria al disco.
- **Los tirones al cargar mapa no eran el disco.** Un registro de cada lectura mostró que leer y descomprimir lleva
  5 ms, pero en los tirones cada pedido esperaba **746 ms** a que un hilo lo empezara: los hilos de lectura corrían
  con prioridad baja y en 6 núcleos ocupados no conseguían turno.
- **No todo lo que acelera una placa grande ayuda acá.** Por eso medimos todo, de a un cambio por vez.

## Qué cambiamos

Sobre trustno1 `32ecacf`:

| Cambio | De dónde | Qué ganó acá |
|---|---|---|
| **Lecturas rápidas**: 4 hilos de DirectStorage con prioridad alta en vez de 12 con prioridad baja | nuestro, medido con el registro de lecturas | mediana 5,4 → 7,2; cuadros de más de 1 s 9,7 → 3,3 % |
| La región de 174 MB de memoria gráfica del juego se lee en su lugar (`VICTORY_PORT_CONSTANTS=1`) | trustno1, apagado por defecto | mediana 8,2 → 9,6 |
| Las copias que iban a quedar en la RAM se leen en su lugar (`VICTORY_INPLACE=3`, `VICTORY_INPLACE_VIEW=2`) | PR #916 de trustno1 (sin mergear), traído a mano | ~740 MB de RAM; tirones de más de 0,5 s 17 % → 8,5 % |
| Arreglo al #916: la región de 174 MB no hace esperar a la CPU | nuestro (`port::writes_undeclared`) | la placa 82 → 7 ms por cuadro; mediana 5,3 → 6,9 |
| Texturas: el atraso de una escena se pone al día, el pase temprano 40 ms, las subidas 80 ms | LightYearZh/VIctory-NVIDIA-8GB y didgori/VIctory-Lite | texturas que cargan sólidas; los menos tirones medidos hasta ahí |
| El programa optimizado como una sola unidad (LTO) | PR #128 de trustno1 | CPU (el autor no lo midió; acá ~1 fps al arrancar) |
| Buffers chicos cortados de bloques de 64 MB | trustno1 95509b9 | esperas por memoria nueva 92 → 38 s |
| Buffers de reserva soltados cuando falta RAM; logs en un hilo propio; revisión rápida de copias | PRs #2015, #1609, #2010 de trustno1 | menos RAM y menos trabajo por cuadro |
| Pool de decodificadores de audio hechos de antemano | nuestro | menos tirones al aparecer sonidos |
| Programas wave64 en placas de 32 lanes (`VICTORY_LDS_WRITE_ONLY_OK=1`) | trustno1 PR #1450 | vuelven los árboles y el pasto |
| Texturas hasta el 88 % de la placa, ninguna por encima | nuestro | sin quedarse sin memoria en 8 GB |
| Shift para correr; pantalla completa sin bordes | nuestro | — |

## Probado y descartado

No volver a probar sin una razón nueva:

- **Texturas al 80 %** (otro fork midió +15 % así): acá igual de rápido pero el doble de tirones largos.
- **Sin el pool de texturas**: 4,6 fps y 19 % de cuadros de más de 1 s.
- **Sin el pase de texturas de 80 ms**: igual o peor.
- **Que la placa lea por PCIe también los buffers que entran en su memoria**: la placa pasa a 180–210 ms. Injugable.
- **La versión actual de trustno1 (main 41adb55)**: 26 % de tirones contra 8,5 %, y deja texturas sin cargar.
- **Los commits del write watch de upstream** sobre nuestra base: mediana 8,8 → 5,8.
- **`VICTORY_FAULT_UNLOCKED=1`**, **`VICTORY_PIPELINE_WAIT_MS=150`** (se cierra al arrancar),
  **`VICTORY_GUARD_REST` / `VICTORY_GUARD_HOT`**.

## Lo que sigue

1. **Probar VIctory-Hydra** (otra línea, cool_fox): 21,7 fps en un 5600X porque el juego dibuja 34–42 % menos objetos.
   Si en esta PC gana, pasa a ser la base; si no, le traemos esa idea.
2. **Que el juego se entere antes de que una lectura terminó** (en los tirones todavía tarda 1,5 s).
3. **Las ventanas con huecos**: unos 2 GB de la memoria del juego que todavía hay que copiar.

## Créditos

Todo esto se apoya en el trabajo de mucha gente:

- [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA), la base, y quienes
  mandaron los PRs que trajimos: CwWwWwW (#916), binarycleric (#2010), superhero-520 (#2015),
  icdmkg2 (#1609), adwen-007, Nazzgy y 1mosce (#128).
- [Marvisak/VIctory](https://github.com/Marvisak/VIctory), la capa original debajo de todo.
- Los forks que leímos y medimos para gama baja: Striker0420, LightYearZh/VIctory-NVIDIA-8GB, didgori/VIctory-Lite,
  ToLIManl/VIctory-Hydra, Wallsy19/scorpion-emu, real69xaros/victory-lowend-guide,
  Leandroazc/Azc-Low-End, WASDeKeys, Gamination, Belobug/VIctory-Belobug-AMD.

## Licencia

GPL-3.0, como VIctory. Ver [LICENSE](LICENSE).
