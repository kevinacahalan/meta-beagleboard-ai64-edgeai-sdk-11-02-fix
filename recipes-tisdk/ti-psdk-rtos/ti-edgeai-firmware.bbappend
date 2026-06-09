# DSP RTOS images ship from psdk_fw.git (ti-edgeai-firmware.bb).  After moving
# ti-vision-apps to the 11.02 manifest, force a re-fetch/reinstall of firmware so
# the image does not keep a stale workdir snapshot from an older SRCREV.
#
# j721e/vision_apps_eaik/*.out blobs are unchanged from acdb1854 (11.02 RC4) through
# 579af7d (current main); this bump mainly invalidates sstate on cleansstate rebuilds.
SRCREV = "579af7d6c4b0172d4824faf16972adbdcd13902b"
