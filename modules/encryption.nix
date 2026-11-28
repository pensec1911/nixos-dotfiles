# Full-disk encryption (LUKS2) for the root partition.
#
# Layout after migration (see docs/luks-migration.md):
#   nvme0n1p1  LUKS2, label "cryptroot"  -> /dev/mapper/cryptroot (ext4, /)
#   nvme0n1p2  ext4,  label "boot"       -> /boot (unencrypted: kernel + initrd only)
#
# Only import this module AFTER the partition has been encrypted,
# otherwise the initrd waits for a device that doesn't exist yet.
{ lib, ... }:

{
  boot.initrd.availableKernelModules = [ "aesni_intel" "cryptd" ];

  # Libreboot/coreboot hands over no framebuffer the kernel can use, so
  # without the GPU driver in the initrd the screen stays frozen on the
  # GRUB image and the LUKS prompt is invisible. Loading i915 early (KMS)
  # brings up the console before the password prompt.
  boot.initrd.kernelModules = [ "i915" ];

  # Password prompt in the initrd
  boot.initrd.luks.devices.cryptroot = {
    device = "/dev/disk/by-label/cryptroot";
    # TRIM on the SSD. Downside: an attacker can see which blocks are
    # in use (not their contents). Normal for a laptop.
    allowDiscards = true;
  };

  fileSystems."/" = lib.mkForce {
    device = "/dev/mapper/cryptroot";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/boot";
    fsType = "ext4";
  };
}
