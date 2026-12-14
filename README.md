<h1 align="center">
  <img loading="lazy" src="readme-res/banner.png"/>
</h1>
<p align="center">
  <a href="https://github.com/TheBizarreAbhishek/BizarreOS/blob/android-17/LICENSE"><img loading="lazy" src="https://img.shields.io/github/license/TheBizarreAbhishek/BizarreOS?style=for-the-badge&logo=github"/></a>
  <a href="https://github.com/TheBizarreAbhishek/BizarreOS/commits/android-17"><img loading="lazy" src="https://img.shields.io/github/last-commit/TheBizarreAbhishek/BizarreOS/android-17?style=for-the-badge"/></a>
  <a href="https://github.com/TheBizarreAbhishek/BizarreOS/stargazers"><img loading="lazy" src="https://img.shields.io/github/stars/TheBizarreAbhishek/BizarreOS?style=for-the-badge"/></a>
</p>
<p align="center">BizarreOS is a custom One UI 9 (Android 17) firmware for Samsung Galaxy M35 5G (<code>m35x</code>), built upon the <a href="https://github.com/salvogiangri/UN1CA">UN1CA</a> build system.</p>

# What is BizarreOS?
BizarreOS is a custom firmware for Samsung Galaxy devices (currently targeting **Galaxy M35 5G / `SM-M356B`**, with more devices planned), designed to deliver a smooth, debloated, and feature-rich **One UI 9 (Android 17)** experience based on Galaxy S24 (`SM-S921B`) firmware.

It builds on top of the [UN1CA](https://github.com/salvogiangri/UN1CA) build system and adds device-specific One UI 9 fixes, **M35x-Camera-Pro** enhancements, and **BizarreKernel Clean**.

# Features
### Core features:
- Based on Galaxy S24 One UI 9 (`Android 17`) firmware
- EROFS powered
- Galaxy S25/S26 wallpapers & sounds included
- Galaxy AI & One UI 9 high-end animations
- Native/live blur support
- Adaptive 120Hz refresh rate & Extra brightness support
- **[M35x-Camera-Pro](https://github.com/TheBizarreAbhishek/M35x-Camera-Pro)** integrated (4K60, RAW/Pro controls, LOG video + 3D LUT, Exynos C2 4K encoder/decoder)
- **[BizarreKernel Clean](https://github.com/TheBizarreAbhishek/android_kernel_samsung_s5e8835)** (`5.15.227`) baked in
- Working Side Fingerprint Unlock, Camera, Dual SIM + 5G, Wi-Fi, Audio & Bluetooth
- Multi-user support, Dual Messenger for all apps, Auto PIN confirm
- [BluetoothLibraryPatcher](https://github.com/3arthur6/BluetoothLibraryPatcher) & [KnoxPatch](https://github.com/salvogiangri/KnoxPatch) integrated
- Extra CSC features (Call recording, Network speed in status bar, Hiya)

### BizarreOS Settings features:
- Integrated BizarreOS Updates app
- Native/live blur toggle & One UI Home animation options
- Vulkan renderer toggle & Force max refresh rate
- Key attestation spoof ([TrickyStore](https://github.com/5ec1cff/TrickyStore)) options*
- Play Integrity Fix with one-tap **Fetch new fingerprint**
- Hide installed apps ([Hide My Applist](https://github.com/Dr-TSNG/Hide-My-Applist)) & Hide developer options
- App downgrade & old targetSdk bypass toggles
- Secure screenshot & capture detection toggles
- Unlimited backup storage on Google Photos
- Games FPS unlock toggle

\* Requires a valid keybox

# Supported Devices
| Device | Codename | Model | One UI / Android | Status |
| :--- | :---: | :---: | :---: | :---: |
| Samsung Galaxy M35 5G | `m35x` | `SM-M356B` | One UI 9 / Android 17 | Active (v1.0.0) |

> *Galaxy A35 5G (`a35x`) support planned.*

# Installation (OrangeFox Recovery)
1. Unlock bootloader & flash **OrangeFox Recovery** + patched `vbmeta`.
2. Reboot to OrangeFox Recovery.
3. Flash `BizarreOS_1.0.0-..._m35x.zip`.
4. **Format Data** (if coming from stock or another ROM; dirty flash supported between BizarreOS builds).
5. Reboot to System and enjoy!

# Building
```bash
git clone --recurse-submodules https://github.com/TheBizarreAbhishek/BizarreOS.git
cd BizarreOS
source buildenv.sh m35x
./scripts/make_rom.sh --build-rom-zip
```

# Licensing
This project is licensed under the terms of the [GNU General Public License v3.0](LICENSE). External dependencies might be distributed under a different license, such as:
- [android-tools](https://github.com/nmeum/android-tools), licensed under the [Apache License 2.0](https://github.com/nmeum/android-tools/blob/master/LICENSE)
- [apktool](https://github.com/iBotPeaches/Apktool), licensed under the [Apache License 2.0](https://github.com/iBotPeaches/Apktool/blob/master/LICENSE.md)
- [erofs-utils](https://github.com/sekaiacg/erofs-utils/), dual license ([GPL-2.0](https://github.com/sekaiacg/erofs-utils/blob/dev/LICENSES/GPL-2.0), [Apache-2.0](https://github.com/sekaiacg/erofs-utils/blob/dev/LICENSES/Apache-2.0))
- [img2sdat](https://github.com/xpirt/img2sdat), licensed under the [MIT License](https://github.com/xpirt/img2sdat/blob/master/LICENSE)
- [platform_build](https://android.googlesource.com/platform/build/) (ext4_utils, f2fs_utils, signapk), licensed under the [Apache License 2.0](https://source.android.com/docs/setup/about/licenses)

# Credits
Huge thanks to the original **UN1CA** creator and contributors whose work makes BizarreOS possible:
- **[TheBizarreAbhishek](https://github.com/TheBizarreAbhishek)** — Creator & lead developer of **BizarreOS**
- **[salvogiangri](https://github.com/salvogiangri)** — Creator & lead developer of **[UN1CA](https://github.com/salvogiangri/UN1CA)**, the core build system, mods, and One UI patches
- **[ShaDisNX255](https://github.com/ShaDisNX255)** for his help, time and for his [NcX ROM](https://github.com/ShaDisNX255/NcX_Stock)
- **[DavidArsene](https://github.com/DavidArsene)** for his help and time
- **[paulowesll](https://github.com/paulowesll)** for his help and support
- **[Simon1511](https://github.com/Simon1511)** for his support and device-specific patches
- **[ananjaser1211](https://github.com/ananjaser1211)** for troubleshooting and his time
- **[Fede2782](https://github.com/Fede2782)** for his contributions and help with Exynos/MTK support
- **[iDrinkCoffee](https://github.com/iDrinkCoffee-TG)** and **[RisenID](https://github.com/RisenID)** for their support
- **[LineageOS Team](https://www.lineageos.org/)** for their original [OTA updater implementation](https://github.com/LineageOS/android_packages_apps_Updater)
- *All BizarreOS contributors, testers and users ❤️*
