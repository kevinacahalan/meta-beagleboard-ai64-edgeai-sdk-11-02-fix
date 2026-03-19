FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

DEPENDS:append = " nlohmann-json stb"
DEPENDS:remove:am62axx = " nlohmann-json stb"

do_compile[depends] += "nlohmann-json:do_populate_sysroot stb:do_populate_sysroot"

do_compile:prepend() {
    makefile="${WORKDIR}/repo/vision_apps/kernels/srv/gpu/3dsrv/concerto.mak"
    grep -q '\$(LINUX_SYSROOT_ARM)/usr/include' "$makefile" || \
        sed -i '/toolchain\/sysroots\/aarch64-oe-linux\/usr\/include/a IDIRS       += $(LINUX_SYSROOT_ARM)/usr/include' "$makefile"
}