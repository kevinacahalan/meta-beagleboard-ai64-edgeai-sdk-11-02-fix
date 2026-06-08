FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append = " file://0001-ti-rpmsg-char-tolerate-sysfs-dirent-types-on-newer-kernels.patch"
SRC_URI:append = " file://0002-ti-rpmsg-char-fallback-to-global-rpmsg-scan.patch"