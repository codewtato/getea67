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

## Dónde estamos

FPS reales, sin generación de cuadros, misma partida guardada, el log de cada corrida leído segundo a segundo.

| | Mediana | Cuadros de más de 0,5 s |
|---|:---:|:---:|
| Al empezar (26/11) | 0,9 | casi todos |
| Ruta y campo | 8 – 10 | pocos |
| Entrando y saliendo del pueblo | 6 – 7,5 | 8,5 % (antes 17 %) |
| Menús y videos | 30 (el tope del juego) | — |

Con la generación de cuadros FSR 3 2x (F1 en el juego) lo que se ve es el doble.

## Lo que aprendimos de esta PC

- **El que manda es la CPU, no la placa.** Preparar cada cuadro lleva 75–80 ms. La placa trabaja 5–20 ms y
  el resto del tiempo espera. Bajar la resolución casi no cambia nada.
- **16 GB de RAM no alcanzan para el juego más las copias.** El port guarda una copia de la memoria del
  juego para la placa: unos 3,5 GB en la RAM. En el pueblo la RAM libre baja a 200–300 MB, Windows manda
  memoria al disco y ahí están los tirones fuertes.
- **No todo lo que acelera una placa grande ayuda acá.** Varios cambios que en una RTX 4090 restan
  milisegundos, en esta PC no movieron nada o empeoraron. Por eso medimos todo.

## Qué cambiamos

Sobre trustno1 `32ecacf`:

| Cambio | De dónde | Qué ganó acá |
|---|---|---|
| La región de 174 MB de memoria gráfica del juego se lee en su lugar (`VICTORY_PORT_CONSTANTS=1`) | trustno1, apagado por defecto | mediana 8,2 → 9,6 |
| Las copias que iban a quedar en la RAM se leen en su lugar (`VICTORY_INPLACE=3`, `VICTORY_INPLACE_VIEW=2`) | PR #916 de trustno1 (sin mergear), traído a mano | ~740 MB de RAM; tirones de más de 0,5 s 17 % → 8,5 % |
| Buffers chicos cortados de bloques de 64 MB en vez de pedirle cada uno a Windows | trustno1 95509b9 | esperas por memoria nueva 92 → 38 s, la más larga 4,3 → 1 s |
| Los buffers de reserva se sueltan cuando falta RAM | PR #2015 de trustno1 | hasta 256 MB menos |
| Los logs se escriben desde un hilo propio | PR #1609 de trustno1 | medido por su autor: 52–57 → 47–49 ms por cuadro |
| Revisión rápida, sin locks, de las copias que no cambiaron | PR #2010 de trustno1 | responde el 98 % de las revisiones |
| Pool de decodificadores de audio hechos de antemano | nuestro | menos tirones al aparecer sonidos |
| Programas wave64 traducidos en placas de 32 lanes (`VICTORY_LDS_WRITE_ONLY_OK=1`) | trustno1 PR #1450 | vuelven los árboles y el pasto |
| Texturas hasta el 88 % de la placa, ninguna por encima | nuestro | sin quedarse sin memoria en 8 GB |
| Pantalla completa sin bordes | nuestro, en el launcher | sin composición del escritorio |

## Probado y descartado

No volver a probar sin una razón nueva:

- **Que la placa lea por PCIe también los buffers que entran en su memoria**: la placa pasa de 5–20 a
  180–210 ms por cuadro. Injugable.
- **Los commits del write watch de upstream** (f5bde6b, e29efec, 3055afd, 843f9de, 694b97d) sobre nuestra base:
  mediana 8,8 → 5,8.
- **Abrir los bloques escritos sin el lock** (`VICTORY_FAULT_UNLOCKED=1`): más memoria refrescada, menos FPS.
- **`VICTORY_PIPELINE_WAIT_MS=150`**: el juego se cierra solo al arrancar.
- **`VICTORY_GUARD_REST` / `VICTORY_GUARD_HOT`**: nada o se cae al cargar.

## Cómo usarlo

Hace falta [Rust](https://rustup.rs) (la versión la fija `rust-toolchain.toml`) y tu propia copia del juego.

```powershell
git clone -b trustno1-gama-media https://github.com/codewtato/getea67.git
cd getea67
cargo build --release -p victory
```

Después abrí **`Jugar-gama-media.cmd`**:

1. **Jugar.** La primera vez ofrece precargar los shaders: aceptá, así no hay tirones ni árboles que faltan.
2. **Precargar y jugar.** Después de actualizar, o si aparecen tirones nuevos.
3. **Manejo liviano.** El juego carga menos lejos; ayuda en auto.

En el primer arranque `victory.exe` puede preguntar si descarga los archivos de DLSS (de NVIDIA) o de
FSR 3 (de AMD) desde sus repositorios oficiales. El launcher no descarga nada por su cuenta.

> [!TIP]
> Antes de jugar cerrá lo que tengas de fondo (Discord, Spotify, el navegador, Wallpaper Engine, el overlay
> de NVIDIA). Con 16 GB cada GB libre se nota en los tirones.

## Lo que sigue

1. **Las ventanas con huecos.** Unos 2 GB de la memoria del juego llegan en pedacitos de 64 KB sueltos y
   todavía hay que copiarlos. Que se puedan leer en su lugar es lo grande que queda para 16 GB.
2. **La CPU.** trustno1 avanzó mucho desde `32ecacf` justo en esto (write watch partido, refrescos más
   baratos, copias chicas en paralelo). Estamos comparando su versión actual contra la nuestra.
3. Seguir leyendo los forks y los PRs antes de escribir código propio.

## Créditos

Todo esto se apoya en el trabajo de mucha gente:

- [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA), la base, y quienes
  mandaron los PRs que trajimos: CwWwWwW (#916), binarycleric (#2010), superhero-520 (#2015),
  icdmkg2 (#1609), adwen-007 y Nazzgy.
- [Marvisak/VIctory](https://github.com/Marvisak/VIctory), la capa original debajo de todo.
- Los forks que leímos y medimos para gama baja: Striker0420, LightYearZh/VIctory-NVIDIA-8GB,
  Leandroazc/Azc-Low-End, WASDeKeys, Gamination, Belobug/VIctory-Belobug-AMD.

## Licencia

GPL-3.0, como VIctory. Ver [LICENSE](LICENSE).
