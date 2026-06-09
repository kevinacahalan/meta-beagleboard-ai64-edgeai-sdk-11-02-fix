This meta layer is to fix the tisdk-edgeai-image build for the Beaglebone-ai64 using TISDK 11.02.





#### Yocto build instructions for BBAI64
Start with the normal TI Scarthgap-based Yocto setup described here [Setup dev container and so on](https://github.com/TexasInstruments/ti-docker-images?tab=readme-ov-file#steps-to-run-yocto-scarthgap-based-builds-inside-a-container)

Inside your TI build container, do the following steps.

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
bitbake -k tisdk-default-image # NO TI EdgeAI!
```

Build the Edge AI image:

```bash
bitbake -k tisdk-edgeai-image #currently broken for BBAI64
```



### References of use.

- Meta layer to fix the tisdk 11.00 edgeai build fir the J721e-sk eval board
https://github.com/kevinacahalan/meta-j721e-sk-edgeai-sdk-11-00-fix

- processor-sdk-analytics-11.02.00-config.txt https://git.ti.com/cgit/arago-project/oe-layersetup/tree/configs/processor-sdk-analytics/processor-sdk-analytics-11.02.00-config.txt


- meta-beagle/conf/machine/beaglebone-ai64.conf https://git.yoctoproject.org/meta-ti/tree/meta-beagle/conf/machine/beaglebone-ai64.conf

- MarkusKrug's progress and finding from with tisdk 11.02 yocto build for the BeagleboneAI64 https://forum.beagleboard.org/t/edgeai-flasher-images-not-working-on-ai-64/44004/8#p-168455-building-a-current-edgeai-image-for-the-beaglebone-ai-64-progress-one-remaining-blocker-1

- lllia-Pikin TI Edge AI v10_00_00_08 sdk on BBAI64 https://forum.beagleboard.org/t/ti-edge-ai-v10-00-00-08-sdk-on-bbai64/39852


