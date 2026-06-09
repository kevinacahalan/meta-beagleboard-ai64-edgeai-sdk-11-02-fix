THIS META-LAYER DOES NOT FIX EDGEAI YET!


I let cursor auto go a little crazy. It may have done some useless or wrong changes. I need to do some cleanup and think things through.






Here is my meta-j721e-sk-edgeai-sdk-11-00-fix repo for reference https://github.com/kevinacahalan/meta-j721e-sk-edgeai-sdk-11-00-fix

------------

This meta layer will fixe the `tisdk-edgeai-image` build and runtime for BeagleBone AI-64 on TISDK 11.02 (Scarthgap).

## MarkusKrug build fixes (implemented)

From [forum post](https://forum.beagleboard.org/t/edgeai-flasher-images-not-working-on-ai-64/44004/8#p-168455-building-a-current-edgeai-image-for-the-beaglebone-ai-64-progress-one-remaining-blocker-1):

| Fix | Status in this layer |
|-----|---------------------|
| 1. Override `SRC_URI:edgeai` to `REL.PSDK.ANALYTICS.11.02.00.10` / `vision_apps_yocto.xml` | `ti-vision-apps.bbappend` |
| 2. `DEPENDS:append:edgeai = " nlohmann-json stb"` | `ti-vision-apps.bbappend` |
| 3. Bump `ti-edgeai-firmware` `SRCREV` + cleansstate reinstall of DSP `.out` files | `ti-edgeai-firmware.bbappend` |

Extra yocto-only helper (not in Markus's post, needed here): `do_compile:prepend:edgeai` patches the 3dsrv makefile to use `$(LINUX_SYSROOT_ARM)/usr/include` because the upstream `$(PSDK_PATH)/toolchain/sysroots/...` path is not valid during bitbake.

## Runtime fixes (validated on U-Boot boot path)

These are **not** in Markus's build-fix list but are confirmed working from a boot log of commit `8e67ee5` (U-Boot + `uEnv.txt`):

- **`k3-j721e-edgeai-apps.dtbo`** — ports TI EdgeAI reserved-memory / DMA heap nodes into linux-bb.org DT. Kernel log shows `vision_apps_shared-memories` and `Carveout Heap: Exported 512 MiB`.
- **`uEnv.txt`** — `name_overlays=ti/k3-j721e-edgeai-apps.dtbo` is honored on the U-Boot boot path (`Loaded env from uEnv.txt` → overlay applied).
- **R5 split-mode** (`ti,cluster-mode = <0>`) — in the DT overlay.

### Boot path note

Markus reported GRUB/EFI boot ignores `uEnv.txt` `name_overlays`. If your SD card boots via `EFI/BOOT/grub.cfg` instead of U-Boot, you must apply the DT overlay there (and may need `video=DP-1:1920x1080@60` for 4K display underflow). The serial-console boot log from `8e67ee5` used **U-Boot**, where the overlay works without GRUB changes.

### ti-rpmsg-char

Use the upstream SDK 11.02 recipe as-is — no bbappend in this layer.

`meta-ti/meta-ti-bsp/recipes-ti/ipc/ti-rpmsg-char.inc` pins **0.6.10** (`SRCREV = 057b1a2…`).
That is the version `ti-vision-apps` depends on for EdgeAI 11.02.  Custom sysfs patches were
removed; board `dmesg` showed the IPC failure is missing `rpmsg_chrdev` on virtio0/virtio2
(firmware never announces the channel), not userspace discovery of existing endpoints.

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
# Clean rebuild after manifest/firmware layer changes (run before overnight image build)
bitbake ti-vision-apps -c cleansstate
bitbake ti-edgeai-firmware -c cleansstate
bitbake ti-rpmsg-char -c cleansstate   # once, to drop any prior patched build
bitbake -k tisdk-edgeai-image
```

## Runtime fix in progress: DSP rpmsg IPC

Board symptom when running inference (`face_detection.yaml`, etc.):

```
_rpmsg_char_find_ctrldev: virtio0.rpmsg_chrdev.-1.13   # c6x_1 / C66_0
_rpmsg_char_find_ctrldev: virtio2.rpmsg_chrdev.-1.13   # c7x_1 / C71_0
IPC: ERROR: Unable to create TX channels for CPU [c6x_1] and [c7x_1]
```

`dmesg` shows virtio0/virtio2 come online but never log `creating channel rpmsg_chrdev`
(unlike virtio1/C66_1 and main R5F cores).  DT overlay and DMA heap are OK.

`ti-edgeai-firmware.bbappend` bumps `psdk_fw` SRCREV and pairs with the cleansstate
rebuild above so DSP `.out` files are reinstalled from git, not a stale workdir cache.

After flashing, verify on the board:

```bash
dmesg | grep -E 'virtio[0-2].*rpmsg_chrdev|creating channel rpmsg_chrdev'
ls /sys/bus/rpmsg/devices/ | grep chrdev
# Expect virtio0, virtio1, virtio2 (and R5F) rpmsg_chrdev entries
```

## References

- Meta layer for J721E-SK EdgeAI SDK 11.00: https://github.com/kevinacahalan/meta-j721e-sk-edgeai-sdk-11-00-fix
- processor-sdk-analytics-11.02.00-config.txt: https://git.ti.com/cgit/arago-project/oe-layersetup/tree/configs/processor-sdk-analytics/processor-sdk-analytics-11.02.00-config.txt
- meta-beagle beaglebone-ai64.conf: https://git.yoctoproject.org/meta-ti/tree/meta-beagle/conf/machine/beaglebone-ai64.conf
- MarkusKrug forum post: https://forum.beagleboard.org/t/edgeai-flasher-images-not-working-on-ai-64/44004/8#p-168455-building-a-current-edgeai-image-for-the-beaglebone-ai-64-progress-one-remaining-blocker-1
- lllia-Pikin TI Edge AI v10 on BBAI64: https://forum.beagleboard.org/t/ti-edge-ai-v10-00-00-08-sdk-on-bbai64/39852
