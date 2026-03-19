FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:beaglebone-ai64 = " \
	file://k3-j721e-edgeai-apps.dtso \
	file://k3-j721e-rtos-memory-map.dtsi \
"

KERNEL_DEVICETREE:append:beaglebone-ai64:bsp-bb_org-6_12 = " ti/k3-j721e-edgeai-apps.dtbo"

do_configure:append:beaglebone-ai64() {
	dt_dir="${S}/arch/arm64/boot/dts/ti"

	install -m 0644 "${WORKDIR}/k3-j721e-edgeai-apps.dtso" "$dt_dir/"
	install -m 0644 "${WORKDIR}/k3-j721e-rtos-memory-map.dtsi" "$dt_dir/"

	grep -q 'k3-j721e-edgeai-apps.dtbo' "$dt_dir/Makefile" || \
		sed -i '/k3-j721e-sk-fpdlink-fusion.dtbo/a dtb-$(CONFIG_ARCH_K3) += k3-j721e-edgeai-apps.dtbo' "$dt_dir/Makefile"
}