# OBlender: Blender 5.3 para Android

Continuación no oficial de [dshawshank/APP-android_arm64](https://github.com/dshawshank/APP-android_arm64),
que se quedó en Blender 3.6 y sin cambios desde 2025.

*Unofficial Android build of Blender 5.3.1 (arm64, Android 10+, Vulkan). It continues
dshawshank's 3.6 port on top of Blender's own Android branch. APKs are under Releases.*

No está hecho ni respaldado por la Blender Foundation.

## Estado

El código se fusiona y los parches aplican. **Falta probar el APK en teléfonos reales.** Hasta que
eso pase, trata cada release como una versión de prueba y guarda copias de tus archivos.

## Qué necesita tu teléfono

- Android 10 o posterior, de 64 bits (arm64). No hay versión de 32 bits.
- Un controlador Vulkan. Con 1.1 basta en muchos casos; con 1.3 va mejor.
- 4 GB de RAM como mínimo; con menos de 6 GB la imagen se dibuja a media resolución.

La app se instala junto a la vieja: tiene otro identificador y otra firma, así que no la reemplaza ni
hereda sus archivos.

## De qué está hecho

El port original llevaba Blender 3.6 modificado a mano y bibliotecas compiladas aparte, con
rutas fijas de un disco `D:`. Aquí no se guarda una copia de Blender. `upstream.env` fija las versiones
y `scripts/prepare_source.sh` arma el código:

1. [simfeo/blender](https://github.com/simfeo/blender), rama `android`: interfaz táctil y soporte para
   Mali, PowerVR, Xclipse y Adreno antiguos.
2. La versión estable de [Blender](https://github.com/blender/blender), hoy 5.3.1.
3. La rama oficial `android` de Blender.
4. Los parches de `patches/`.

`rr-cache/` guarda cómo se resolvieron los conflictos entre esas partes, para que Git lo repita solo.

El proyecto original sigue completo en el historial y en la rama `legacy-3.6`.

## Qué añaden los parches

- Al tocar un campo de texto sale el teclado. En la base no salía ninguno.
- El teclado tiene una capa de acentos (tecla **áñ**), y botones para cambiar su altura (**⇕**) y su
  transparencia (**◐**).
- Mantener el dedo quieto medio segundo es clic derecho: menús contextuales y variantes de herramienta.
- Los renders con la ruta de salida por defecto se guardan en `Descargas/Blender`. Antes se perdían.
- Otras apps ya no pueden ejecutar Python dentro de Blender al abrirlo.
- Nombre, icono e identificador propios.

La relación con los errores reportados en el proyecto original está en [docs/ERRORES.md](docs/ERRORES.md).

## Releases automáticas

- **`release.yml`** compila, firma y publica cada vez que cambian la versión, los parches o los scripts en `main`.
- **`update.yml`** busca cada día versiones nuevas de Blender y de su rama de Android. Si se fusionan sin
  conflictos, guarda el cambio y publica. Si no, abre un issue.

La base comunitaria no se actualiza sola: es código de un tercero que saldría con la firma de este
repositorio. Para incluirla: **Actions > Buscar versiones nuevas > Run workflow** y marca la casilla.

### Configuración, una sola vez

1. En **Actions**, activa los flujos. GitHub los desactiva en los forks, y el diario se activa aparte.
2. En **Settings > General > Features**, activa **Issues** para recibir los avisos de conflictos.
3. En **Settings > Secrets and variables > Actions**, crea `KEYSTORE_BASE64` y `KEYSTORE_PASSWORD`.

Sin el paso 3 también se publica, pero como prueba y con una llave distinta cada vez: Android obliga a
desinstalar antes de cambiar de versión. Guarda una copia de la llave; si se pierde, nadie podrá actualizar.

GitHub apaga los flujos diarios tras 60 días sin cambios en el repositorio. Se reactivan en **Actions**.

## Compilar en tu equipo

Linux x86-64, git-lfs, ninja, GCC 14, JDK 21 y el NDK r30:

```bash
scripts/prepare_source.sh ../blender
OBLENDER_BUILD=1 scripts/build_apk.sh ../blender ../build ../out/unsigned.apk
```

## Créditos y licencia

Port original de epai (dshawshank). Rama oficial de Android: Jonas Holzman y Blender. Port comunitario:
simfeo, con trabajo de Wanderson Magalhaes y Toobe53. Los pasos para compilar en GitHub Actions se
aprendieron de [Blunter Pocket](https://github.com/Thuwarakan/Blunter_pocket).

Blender se distribuye bajo la GPL v3 y así se distribuyen los APK. Los scripts y parches de este
repositorio son GPL-2.0-or-later.
