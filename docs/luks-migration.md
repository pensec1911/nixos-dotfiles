# In-Place LUKS-Verschlüsselung (nvme0n1p1)

Ausgangslage: BIOS/GRUB (MBR), eine ext4-Partition `nvme0n1p1` mit `/` und `/boot`.
Ziel: `p1` = LUKS2 mit ext4 als `/`, `p2` = ~2 GB unverschlüsselte ext4-Partition als `/boot`.

> **Vorher ein Backup machen!** `cryptsetup reencrypt` ist robust (bei einem Abbruch
> kann es weitermachen), aber Verkleinern und Partitionieren können bei Tippfehlern Daten zerstören.
> Mindestens `/home/user` auf eine externe Platte kopieren.
> Diese Anleitung aufs Handy oder einen anderen Stick kopieren, weil sie auf der Disk liegt, die verschlüsselt wird.

## 0. Vorbereitung (im laufenden System)

- Backup machen: `rsync -aHAX --info=progress2 /home/user/ /run/media/.../backup/`
- Dotfiles committen und pushen
- NixOS-Live-USB erstellen (Minimal-ISO reicht) und davon booten. Laptop **am Netzteil**.

## 1. Live-USB: prüfen

```sh
sudo -i
lsblk -f                    # nvme0n1p1 = ext4, nicht gemountet
parted /dev/nvme0n1 print   # Partition Table: msdos
```

## 2. Dateisystem verkleinern und Partition kürzen

```sh
e2fsck -f /dev/nvme0n1p1
resize2fs /dev/nvme0n1p1 100G          # vorübergehend; 46G sind belegt

parted /dev/nvme0n1 -- resizepart 1 120000MiB   # Rückfrage mit "Yes" bestätigen
parted /dev/nvme0n1 -- mkpart primary ext4 120000MiB 100%
parted /dev/nvme0n1 print              # p1 ~120G, p2 ~2G (Disk = 122104 MiB)
```

## 3. Verschlüsseln (dauert ca. 10 bis 30 Minuten)

```sh
loadkeys uk                            # dasselbe Layout wie später im initrd
cryptsetup reencrypt --encrypt --type luks2 --reduce-device-size 32M /dev/nvme0n1p1
# Ein gutes Passwort setzen
cryptsetup config /dev/nvme0n1p1 --label cryptroot
```

Bei einem Abbruch (Stromausfall o. Ä.) einfach denselben `reencrypt`-Befehl nochmal ausführen. Er macht dann dort weiter, wo er aufgehört hat.

## 4. Öffnen und Dateisystem wieder vergrößern

```sh
cryptsetup open /dev/nvme0n1p1 cryptroot
e2fsck -f /dev/mapper/cryptroot
resize2fs /dev/mapper/cryptroot        # füllt die Partition wieder ganz aus
```

## 5. Boot-Partition anlegen

```sh
mkfs.ext4 -L boot /dev/nvme0n1p2
mount /dev/mapper/cryptroot /mnt
rm -rf /mnt/boot/*                     # alte Kernel; nixos-install legt sie neu an
mount /dev/nvme0n1p2 /mnt/boot
```

## 6. Config aktivieren und neu installieren

In `/mnt/home/user/nixos-dotfiles/configuration.nix` bei `imports` diese Zeile ergänzen:

```nix
      ./modules/encryption.nix
```

```sh
nmtui                                  # WLAN verbinden (Flake-Inputs/Substitutes)
export NIX_CONFIG="experimental-features = nix-command flakes"
cd /mnt/home/user/nixos-dotfiles
# Repo gehört user (uid 1000), wir sind root -> sonst "not owned by current user"
git config --global --add safe.directory /mnt/home/user/nixos-dotfiles
git add modules/encryption.nix         # Flakes sehen nur Dateien, die git kennt
nixos-install --root /mnt --flake .#nix --no-root-passwd
```

Falls `git` auf dem Live-USB fehlt: `nix-shell -p git` und darin weitermachen.
Nach dem ersten Boot die Änderung an `configuration.nix` committen.

Dabei werden das initrd mit der Passwortabfrage gebaut und GRUB neu in den MBR geschrieben.

## 7. Neustart

```sh
umount -R /mnt
cryptsetup close cryptroot
reboot
```

Beim Booten fragt das initrd nach dem LUKS-Passwort. Danach im laufenden System prüfen:

```sh
lsblk -f                       # nvme0n1p1 crypto_LUKS -> cryptroot ext4 /
sudo cryptsetup luksDump /dev/nvme0n1p1 | head
```

## Hinweise

- **Tastaturlayout:** Die Config setzt `console.keyMap = "uk"`, also fragt das initrd mit UK-Layout ab.
  Das Live-USB startet aber mit US-Layout. Deshalb **vor Schritt 3 `loadkeys uk` ausführen**,
  sonst stimmen Sonderzeichen im Passwort beim Booten nicht.
- **Rettung:** Falls etwas schiefgeht, vom Live-USB `cryptsetup open` und `mount` ausführen,
  dann kommst du wieder an die Daten.
- **Backup-Keyslot (optional):** `cryptsetup luksAddKey /dev/nvme0n1p1` legt ein zweites Passwort an,
  das du sicher aufbewahrst. Zusätzlich `cryptsetup luksHeaderBackup /dev/nvme0n1p1 --header-backup-file luks-header.img`
  ausführen und die Datei **extern** speichern.
