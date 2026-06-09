This meta layer fixes the `tisdk-edgeai-image` build and runtime for BeagleBone AI-64 on TISDK 11.02 (Scarthgap).

## MarkusKrug build fixes (implemented)

From [forum post](https://forum.beagleboard.org/t/edgeai-flasher-images-not-working-on-ai-64/44004/8#p-168455-building-a-current-edgeai-image-for-the-beaglebone-ai-64-progress-one-remaining-blocker-1):

| Fix | Status in this layer |
|-----|---------------------|
| 1. Override `SRC_URI:edgeai` to `REL.PSDK.ANALYTICS.11.02.00.10` / `vision_apps_yocto.xml` | `ti-vision-apps.bbappend` |
| 2. `DEPENDS:append:edgeai = " nlohmann-json stb"` | `ti-vision-apps.bbappend` |

Extra yocto-only helper (not in Markus's post, needed here): `do_compile:prepend:edgeai` patches the 3dsrv makefile to use `$(LINUX_SYSROOT_ARM)/usr/include` because the upstream `$(PSDK_PATH)/toolchain/sysroots/...` path is not valid during bitbake.

## Runtime fixes (validated on U-Boot boot path)

These are **not** in Markus's build-fix list but are confirmed working from a boot log of commit `8e67ee5` (U-Boot + `uEnv.txt`):

- **`k3-j721e-edgeai-apps.dtbo`** — ports TI EdgeAI reserved-memory / DMA heap nodes into linux-bb.org DT. Kernel log shows `vision_apps_shared-memories` and `Carveout Heap: Exported 512 MiB`.
- **`uEnv.txt`** — `name_overlays=ti/k3-j721e-edgeai-apps.dtbo` is honored on the U-Boot boot path (`Loaded env from uEnv.txt` → overlay applied).
- **R5 split-mode** (`ti,cluster-mode = <0>`) — in the DT overlay.

### Boot path note

Markus reported GRUB/EFI boot ignores `uEnv.txt` `name_overlays`. If your SD card boots via `EFI/BOOT/grub.cfg` instead of U-Boot, you must apply the DT overlay there (and may need `video=DP-1:1920x1080@60` for 4K display underflow). The serial-console boot log from `8e67ee5` used **U-Boot**, where the overlay works without GRUB changes.

### Unverified extras

- **ti-rpmsg-char patches** (`c536137`) — sysfs fixes for linux-bb.org 6.12; keep unless rpmsg causes problems.

## Yocto build instructions for BBAI64

Start with the normal TI Scarthgap-based Yocto setup described here [Setup dev container and so on](https://github.com/TexasInstruments/ti-docker-images?tab=readme-ov-file#steps-to-run-yocto-scarthgap-based-builds-inside-a-container)

Inside your TI build container:

```bash
git clone https://git.ti.com/git/arago-project/oe-layersetup.git tisdk
cd tisdk
./oe-layertool-setup.sh -f configs/processor-sdk-analytics/processor-sdk-analytics-11.02.00-config.txt

cd build
. conf/setenv

echo 'ARAGO_BRAND = "edgeai"' >> conf/local.conf
echo 'MACHINE = "beaglebone-ai64"' >> conf/local.conf
```

Build the default tisdk image:

```bash
bitbake -k tisdk-default-image   # no EdgeAI
```

Build the Edge AI image:

```bash
# Required after changing ti-vision-apps manifest (fetches different source tree)
bitbake ti-vision-apps -c cleansstate
bitbake -k tisdk-edgeai-image
```

## References

- Meta layer for J721E-SK EdgeAI SDK 11.00: https://github.com/kevinacahalan/meta-j721e-sk-edgeai-sdk-11-00-fix
- processor-sdk-analytics-11.02.00-config.txt: https://git.ti.com/cgit/arago-project/oe-layersetup/tree/configs/processor-sdk-analytics/processor-sdk-analytics-11.02.00-config.txt
- meta-beagle beaglebone-ai64.conf: https://git.yoctoproject.org/meta-ti/tree/meta-beagle/conf/machine/beaglebone-ai64.conf
- MarkusKrug forum post: https://forum.beagleboard.org/t/edgeai-flasher-images-not-working-on-ai-64/44004/8#p-168455-building-a-current-edgeai-image-for-the-beaglebone-ai-64-progress-one-remaining-blocker-1
- lllia-Pikin TI Edge AI v10 on BBAI64: https://forum.beagleboard.org/t/ti-edge-ai-v10-00-00-08-sdk-on-bbai64/39852
