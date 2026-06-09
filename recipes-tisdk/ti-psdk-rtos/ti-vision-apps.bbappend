FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# MarkusKrug build fix #1: ARAGO_BRAND = "edgeai" otherwise selects the stale
# NONSAFETY 11.01 manifest, breaking ti-tidl link and imaging test builds.
SRC_URI:edgeai = "repo://git.ti.com/git/processor-sdk/psdk_repo_manifests.git;protocol=https;branch=refs/tags/REL.PSDK.ANALYTICS.11.02.00.10;manifest=vision_apps_yocto.xml"

# MarkusKrug build fix #2: 11.02 manifest SRV GPU 3D demo needs these headers.
DEPENDS:append:edgeai = " nlohmann-json stb"

do_compile[depends] += "nlohmann-json:do_populate_sysroot stb:do_populate_sysroot"

# Yocto-specific: upstream 3dsrv makefile uses $(PSDK_PATH)/toolchain/sysroots/...
# which is not set during bitbake; point at LINUX_SYSROOT_ARM instead.
do_compile:prepend:edgeai() {
    makefile="${WORKDIR}/repo/vision_apps/kernels/srv/gpu/3dsrv/concerto.mak"
    grep -q '\$(LINUX_SYSROOT_ARM)/usr/include' "$makefile" || \
        sed -i '/toolchain\/sysroots\/aarch64-oe-linux\/usr\/include/a IDIRS       += $(LINUX_SYSROOT_ARM)/usr/include' "$makefile"
}