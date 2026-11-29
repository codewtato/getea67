<div align="center">

# VIctory · Gama media

**VIctory optimizado para PCs de gama media con NVIDIA y 16 GB de RAM**

Basado en [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) `32ecacf` (2026-11-28) · Windows 10/11 · Perfil Series S

`~9 FPS reales manejando` · `picos de 15` · `30 en menús` · `de 0,9 a 8,8 FPS en esta PC`

</div>

---

## Contenido

1. [Inicio rápido](#inicio-rápido)
2. [Rendimiento medido](#rendimiento-medido)
3. [El launcher](#el-launcher)
4. [Configuración aplicada](#configuración-aplicada)
5. [Cambios sobre trustno1](#cambios-sobre-trustno1)
6. [Probado y descartado](#probado-y-descartado)
7. [Problemas conocidos](#problemas-conocidos)
8. [Reportar un problema](#reportar-un-problema)
9. [Créditos y licencia](#créditos-y-licencia)

---

## Inicio rápido

**Requisitos:** el juego (`game_scarlett_master.exe`), una placa compatible con D3D12 y, para compilar,
[Rust](https://rustup.rs). La versión de Rust la fija `rust-toolchain.toml`.

```powershell
git clone -b trustno1-gama-media https://github.com/codewtato/getea67.git
cd getea67
cargo build --release -p victory
```

Después abrí **`Jugar-gama-media.cmd`** y elegí **1. Jugar**.

> [!TIP]
> **La primera vez el launcher ofrece precargar los shaders.** Aceptá: son unos 4 minutos en un 5600G.
> Sin la precarga el juego traduce shaders mientras jugás, con tirones y árboles o pasto que faltan un rato.
> La oferta vuelve cada vez que cambia `victory.exe`.

> [!NOTE]
> En el primer arranque `victory.exe` puede preguntar si descarga los archivos de **DLSS** (NVIDIA) o de
> **FSR 3** (AMD) desde sus repositorios oficiales. Respondé `Y`. El launcher no descarga nada por su cuenta.

---

## Rendimiento medido

### Equipo de prueba

| Componente | Modelo |
|---|---|
| CPU | AMD Ryzen 5 5600G (6 núcleos / 12 hilos, Zen 3) |
| GPU | NVIDIA GeForce RTX 2060 SUPER, 8 GB (Turing) |
| RAM | 16 GB DDR4 2400 |
| Sistema | Windows 11 |

### Resultados

FPS reales (sin generación de cuadros), perfil Series S, opción **1. Jugar**.

| Escena | Mediana | 10 % peor | 10 % mejor | Cuadros > 0,5 s |
|---|:---:|:---:|:---:|:---:|
| Menús, intro, videos | **30** (tope del juego) | — | — | — |
| Pueblo, manejando rápido (5 min) | **8,8** | 3,6 | 11,9 · picos de 15 | 8,7 % de los segundos |
| Mundo abierto, caminando y manejando | **9,6** | — | 12,0 | — |
| Ciudad | **~6** | — | — | más tirones |

### Evolución en la misma PC

| Fecha | Versión | Mediana en mundo abierto |
|---|---|:---:|
| 2026-11-26 | Punto de partida | 0,9 |
| 2026-11-27 | Fork Belobug adaptado | 6–7 |
| 2026-11-28 | trustno1 `32ecacf` + renderer port #1 | 9,6 |
| 2026-11-29 | **Esta rama** (sin los commits del write watch) | **8,8 manejando rápido** |

> [!IMPORTANT]
> **El límite es la CPU, no la placa.** En un cuadro de ~90 ms la GPU trabaja unos 4 ms; el resto es la
> emulación de la memoria que la consola comparte entre CPU y GPU. Por eso bajar la resolución no sube los FPS.

**Generación de cuadros FSR 3 2x** (menú F1 › FRAME GENERATION): en pantalla se ven ~16–20 FPS, pero los
controles responden a la velocidad real. Mejora lo que se ve, no la respuesta del auto.

---

## El launcher

`Jugar-gama-media.cmd` abre un menú y llama a [`scripts/jugar-gama-media.ps1`](scripts/jugar-gama-media.ps1).

| Opción | Qué hace |
|---|---|
| **1. Jugar** | La configuración recomendada. La primera vez ofrece la precarga |
| **2. Precargar y jugar** | Traduce los shaders y arma los pipelines que usaron las partidas anteriores. Repetila después de recorrer zonas nuevas |
| **3. Jugar manejo liviano** | Baja solo para esa partida el detalle lejano, el pasto y las texturas nuevas por cuadro. Restaura `settings.xml` al cerrar |
| **4. Revisar** | Confirma que encontró `victory.exe` y el juego |
| **5. Logs** | Abre `%LOCALAPPDATA%\victory\logs` |

**Cómo encuentra los archivos**

- **`victory.exe`:** al lado del `.cmd` o en `target\release\`.
- **El juego:** en `VICTORY_GAME_DIR` o en las carpetas cercanas. Si no lo encuentra, pide la ruta una vez y la
  guarda en `jugar-gama-media.txt`.
- **La precarga:** se marca en `%LOCALAPPDATA%\victory\jugar-gama-media.precarga`, atada a la versión de `victory.exe`.

Cada opción también se puede correr directo:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\jugar-gama-media.ps1 -Action preload
```

`-Action` acepta `play`, `preload`, `litedrive`, `check` o `logs`. `-Game <ruta>` indica el juego a mano.

---

## Configuración aplicada

| Ajuste | Efecto |
|---|---|
| `--series-s --dlss off` | Perfil Series S (720p internos). DLSS y FSR 3 se activan desde F1, y lo que se guarda ahí tiene prioridad |
| `VICTORY_PORT_CONSTANTS=1` | La placa usa el heap gráfico de 32 bits del juego en su lugar, sin copiarlo (renderer port #1). **Mediana 8,2 → 9,6; p90 9,2 → 12,0** |
| `VICTORY_LDS_WRITE_ONLY_OK=1` | Traduce los programas wave64 también en placas NVIDIA de 32 hilos. **Vuelven los árboles y el pasto** |
| `VICTORY_SPANS_QUICK=1` | Las escrituras de descriptores que no son de texturas ubicadas evitan un lock (trustno1 #1937, Belobug `a284ca7`) |
| `VICTORY_TEXTURE_ROOM_PERCENT=88` | Las texturas usan hasta el 88 % del presupuesto de la placa |
| `VICTORY_TEXTURE_FIRST_UPLOAD_MB=0` | No entra ninguna textura por encima de ese tope. Sin esto, con 8 GB, se llenaba la VRAM (casas negras o error `0x8007000E`) |
| `VICTORY_PRELOAD_USED=1` | *Solo en la precarga:* arma únicamente los pipelines ya usados, en minutos en vez de 29 |
| `VICTORY_PLACED_ORDER=1` | *Solo en manejo liviano* |

<details>
<summary>Valores de <code>settings.xml</code> en el manejo liviano</summary>

| Clave | Valor |
|---|---|
| `lodScale` | 0.40 |
| `grassLod` | 0.20 |
| `smallCullThreshold` | 3 |
| `maxTexUpgradesPerFrame` | 2 |
| `decorationResolutionShift` | 2 |

El original se respalda como `settings.xml.litedrive-backup` y se restaura al cerrar el juego. Si se cerró la
consola antes, se restaura al abrir el launcher la próxima vez.

</details>

---

## Cambios sobre trustno1

| Cambio | Archivos | Para qué |
|---|---|---|
| **Reserva de decodificadores de audio** (`VICTORY_APU_SPARE`, 48 por defecto) | `victory-hle/src/modules/apu.rs` | Crear un decodificador Opus en el momento trababa el hilo del juego. Ahora un hilo de baja prioridad los prepara de antemano y se reusan |
| **Precarga de lo usado** (`VICTORY_PRELOAD_USED=1`) | `apps/victory/src/main.rs` | `victory preload` hace `warm --used` en vez de recorrer el recetario entero |
| **Perfilador en release** (`VICTORY_PROFILE`) | `victory-loader`, `victory-hle`, `victory-gpu/src/lib.rs`, `apps/victory/src/run.rs` | Captura pilas de hilos y marca los cuadros de más de 300 ms. Solo para diagnóstico |
| **Medición por segundo** (`VICTORY_MIRROR_PROF=1`) | `victory-gpu/src/descriptor.rs`, `descriptor/host.rs`, `shadow.rs`, `watch.rs` | Detalla el tiempo de la ronda de descriptores, los refrescos de memoria, el write watch y las faltas de escritura |

---

## Probado y descartado

| Prueba | Resultado en el equipo de prueba |
|---|---|
| trustno1 `main` más reciente (`d4b5d51`) | Fuga de memoria de video ([#1620](https://github.com/trustno1-coder/VIctory-NVIDIA/issues/1620)): se queda sin VRAM en minutos |
| Commits del write watch de trustno1 (`f5bde6b` `e29efec` `3055afd` `843f9de` `694b97d`) | Mismo recorrido: **5,8** de mediana con ellos y **8,8** sin ellos, con el doble de tirones |
| Fork Azc Low End | Mediana 6,9, con gráficos muy rebajados |
| `VICTORY_PIPELINE_WAIT_MS=150` | El juego se detiene en *Game Init* |
| `VICTORY_INPLACE=1` | Casi sin efecto: esa memoria es del page pool y no se puede mapear en su lugar |
| `VICTORY_PLACED_ORDER=1` solo | Sin cambio medible |
| `VICTORY_PROFILE` durante la partida | Puede colgar el juego (`RtlVirtualUnwind2`). El launcher no lo activa |

---

## Problemas conocidos

- **Tirones al manejar rápido.** Vienen de cuando el emulador le pregunta a Windows qué memoria cambió
  (~40 ms por cuadro). Es lo próximo en que se trabaja.
- **La ciudad rinde menos que el pueblo** (~6 FPS de mediana).
- **No cargues otra partida guardada desde el menú del juego.** Con 8 GB llena la memoria compartida con la
  placa y el juego se cierra. Elegí la partida antes de arrancar.
- **Para salir, cerrá la ventana del juego**, no la consola.

---

## Reportar un problema

Adjuntá el log de la partida (`%LOCALAPPDATA%\victory\logs\victory-nvidia-play-*.log`, el más nuevo) y
`%LOCALAPPDATA%\VIctory\data\7952987A\crashes.log` si existe. Indicá también tu CPU, GPU, RAM y la opción del
menú que usaste.

---

## Créditos y licencia

- **[trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA)** y su comunidad: la base
  de esta rama. Su documentación original está en [`README.trustno1.md`](README.trustno1.md).
- **Belobug, Striker0420, Vice-Tay (kakfluxer), Azc** y los demás forks, por las ideas y las mediciones.

Licencia: la del proyecto original, en [`LICENSE`](LICENSE).
