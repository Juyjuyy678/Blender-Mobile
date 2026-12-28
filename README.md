# OBlender: Blender 5.3 for Android

An unofficial continuation of [dshawshank/APP-android_arm64](https://github.com/dshawshank/APP-android_arm64),
which stayed on Blender 3.6 and has had no code changes since 2025.

It is not made or endorsed by the Blender Foundation.

## Status

The sources merge and the patches apply. **The APK still has to be tested on real phones.** Until then,
treat every release as a test build and keep copies of your files.

## Requirements

- Android 10 or later, 64-bit (arm64). There is no 32-bit version.
- A Vulkan driver. Vulkan 1.1 is enough on many devices; 1.3 works better.
- At least 4 GB of RAM. Below 6 GB, the image is drawn at half resolution.

The app installs next to the old one. It has a different ID and signature, so it does not replace the old
app or take over its files.

## How it is put together

The original port carried a hand-modified Blender 3.6 and separately built libraries, with paths fixed to
a `D:` drive. This repository does not store a copy of Blender. `upstream.env` pins the versions and
`scripts/prepare_source.sh` assembles the source:

1. [simfeo/blender](https://github.com/simfeo/blender), `android` branch: touch interface and support for
   Mali, PowerVR, Xclipse and older Adreno GPUs.
2. The stable [Blender](https://github.com/blender/blender) release, currently 5.3.1.
3. Blender's official `android` branch.
4. The patches in `patches/`.

`rr-cache/` records how the conflicts between them were resolved, so Git can repeat it by itself.

The original project is still here in full, in the history and in the `legacy-3.6` branch.

## What the patches add

- Tapping a text field opens a keyboard. In the base, nothing opened.
- The keyboard has a layer of accented letters (**áñ** key) and buttons for its height (**⇕**) and
  transparency (**◐**).
- Holding a finger still for half a second is a right click: context menus and tool variants.
- Renders that use the default output path are saved to `Download/Blender`. They used to be lost.
- Other apps can no longer run Python inside Blender by launching it.
- Its own name, icon and app ID.

[docs/ISSUES.md](docs/ISSUES.md) goes through the bugs reported in the original project.

## Automatic releases

- **`release.yml`** builds, signs and publishes whenever the version, patches or scripts change on `main`.
- **`update.yml`** looks for new versions of Blender and of its Android branch every day. If they merge
  cleanly, it saves the change and publishes. If not, it opens an issue.

The community base is not updated automatically, because it is third-party code that would go out under
this repository's signature. To include it, go to **Actions > Check for new versions > Run workflow** and
tick the box.

### One-time setup

1. In **Actions**, enable the workflows. GitHub disables them in forks, and the daily one is enabled separately.
2. In **Settings > General > Features**, enable **Issues** to be told about conflicts.
3. In **Settings > Secrets and variables > Actions**, create `KEYSTORE_BASE64` and `KEYSTORE_PASSWORD`.

Without step 3, releases are still published, but as pre-releases signed with a different key each time, and
Android then requires uninstalling before changing version. Keep a copy of the key: if it is lost, nobody
can update.

GitHub turns off daily workflows after 60 days without changes to the repository. Turn them back on in **Actions**.

## Building it yourself

You need Linux x86-64, git-lfs, ninja, GCC 14, JDK 21 and NDK r30, with `ANDROID_HOME`,
`ANDROID_NDK_ROOT` and `JAVA_HOME` set:

```bash
scripts/prepare_source.sh ../blender
OBLENDER_BUILD=1 scripts/build_apk.sh ../blender ../build ../out/unsigned.apk
```

## Credits and license

Original port by epai (dshawshank). Official Android branch by Jonas Holzman and Blender. Community port by
simfeo, with work from Wanderson Magalhaes and Toobe53. The steps for building on GitHub Actions were learned
from [Blunter Pocket](https://github.com/Thuwarakan/Blunter_pocket).

Blender is distributed under the GPL v3, and so are the APKs. The scripts and patches in this repository are
GPL-2.0-or-later.
