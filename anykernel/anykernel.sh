### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers
#
# vnhqd2402 kernel (ACK 6.1.175 + BakaSU) for POCO F6 / Redmi Turbo 3 (peridot).
# Kernel Image is UNSIGNED (no AVB footer): only flash with an unlocked
# bootloader and after backing up boot / init_boot / vendor_boot.
# do.devicecheck=0 on purpose: ColorOS-port ROMs may report another device name.

### AnyKernel setup
# global properties
properties() { '
kernel.string=vnhqd2402 kernel (ACK 6.1.175 + BakaSU) for peridot
do.devicecheck=0
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=peridot
device.name2=peridot_global
supported.versions=
supported.patchlevels=
'; } # end properties


### AnyKernel install
## boot shell variables
block=boot
is_slot_device=auto
ramdisk_compression=auto
patch_vbmeta_flag=auto
no_magisk_check=1

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh

ui_print " "
ui_print "=============================================="
ui_print "   vnhqd2402 kernel  //  peridot  //  ACK 6.1.175"
ui_print "   Root: BakaSU (tracepoint hook)"
ui_print "=============================================="
ui_print " "

split_boot
ui_print ">> Flashing vnhqd2402 kernel..."
flash_boot
ui_print " "
ui_print "[DONE] Reboot the device. Keep a backup of your old boot image."
ui_print " "
