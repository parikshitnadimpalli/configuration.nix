# nixos

Modular, declarative NixOS flake configuration for a bare-metal **Framework Laptop 13 (AMD Ryzen AI 7 350, 32 GB RAM, single NVMe SSD)** running the **Ryoku desktop**, **Lanzaboote Secure Boot**, and a full **Bazzite-parity** virtualization, container, and developer ecosystem.

## Repository Layout

```text
.
├── flake.nix                   # Flake inputs, host wiring, exported modules, devShell, formatter
├── configuration.nix           # Minimal host entrypoint (identity, locale, user, toggles)
├── disko.nix                   # NVMe GPT + 2G ESP + LUKS2 + Btrfs subvolumes + 36G swapfile
├── hardware-configuration.nix  # Framework 13 AMD initrd/kernel modules (Disko owns filesystems)
├── Justfile                    # Bazzite-style helper commands (`just switch`, `just sb-status`, etc.)
└── modules/
    ├── default.nix             # Aggregates all module groups
    ├── core/
    │   ├── default.nix         # `my.*` options schema
    │   ├── boot.nix            # Latest kernel, Plymouth (BGRT), Lanzaboote Secure Boot, zram, hibernation
    │   ├── nix.nix             # Flakes, unfree, nh, weekly GC, nix-output-monitor, nvd
    │   └── system.nix          # User account, NetworkManager, printing, Avahi, core CLI tools
    ├── hardware/
    │   └── framework13.nix     # Framework 13 Ryzen AI 300 (nixos-hardware, TPM2, AMD GPU/CPU, fwupd, fprintd)
    ├── desktop/
    │   └── ryoku.nix           # Ryoku desktop (Hyprland/niri/MangoWM, SDDM, PipeWire, optionalApps)
    ├── bazzite/
    │   ├── default.nix         # Aggregates Bazzite-parity modules
    │   ├── homebrew.nix        # Linuxbrew (/home/linuxbrew) FHS wrapper, auto-bootstrap, nix-ld, PATH
    │   ├── appimage.nix        # Gear Lever + transparent AppImage binfmt execution
    │   ├── flatpak.nix         # Declarative Flathub (nix-flatpak) + Bazaar, Flatseal, Warehouse
    │   ├── gaming.nix          # Steam, Proton-GE, Gamescope, GameMode, Lutris, Heroic, ProtonPlus/Up-Qt
    │   └── utilities.nix       # Tailscale, just, topgrade, Mission Center, nvtop, ripgrep, jq, yq, tmux
    ├── virtualisation/
    │   ├── default.nix
    │   ├── libvirt.nix         # KVM/QEMU, libvirtd, virt-manager, swtpm (TPM 2.0), virtiofsd, SPICE USB, QuickGUI
    │   └── waydroid.nix        # Waydroid Android container runtime
    └── dev/
        ├── default.nix
        ├── antigravity.nix     # Antigravity CLI (agy), Desktop Hub, IDE, ACP server, bubblewrap, Chromium
        ├── containers.nix      # Docker (active on boot), Compose, lazydocker, devcontainer, Podman, Distrobox + DistroShelf/BoxBuddy
        └── tools.nix           # direnv + nix-direnv, devenv, nil, nixfmt, deadnix, git-lfs
```

## Bare-Metal Installation (Framework Laptop 13)

### 1. Boot the NixOS Minimal Live ISO

1. Disable Secure Boot temporarily in the Framework UEFI menu (`F2` at boot -> **Administer Secure Boot** -> disable **Enforce Secure Boot**) so the unsigned NixOS live ISO can boot.
2. Boot the NixOS minimal ISO, connect to Wi-Fi (`nmtui` or `nmcli device wifi connect <SSID> password <PASS>`), and switch to root (`sudo -i`).

### 2. Clone the Flake & Partition `/dev/nvme0n1` with Disko

> **Warning:** This wipes `/dev/nvme0n1` completely. Confirm your NVMe device with `lsblk` first.

```bash
nix-shell -p git --run "git clone https://github.com/parikshitnadimpalli/nixos.git /tmp/nixos"

# Partition, format LUKS2 + Btrfs + 36G swapfile, and mount everything under /mnt
nix --experimental-features "nix-command flakes" run github:nix-community/disko -- \
  --mode destroy,format,mount /tmp/nixos/disko.nix
```

### 3. Copy the Flake to `/mnt/etc/nixos` & Install NixOS

```bash
mkdir -p /mnt/etc/nixos
cp -a /tmp/nixos/. /mnt/etc/nixos/

# Optional: refresh hardware-configuration.nix without filesystems (Disko owns mounts/swap)
# nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > /mnt/etc/nixos/hardware-configuration.nix

nixos-install --flake /mnt/etc/nixos#nixos
```

Set a password for your user before rebooting:

```bash
nixos-enter --root /mnt -c 'passwd parikshit'
reboot
```

### 4. First Boot: Materialize Ryoku & Enable Hibernation Offset

Log in as `parikshit` and materialize Ryoku's user configuration:

```bash
just ryoku-materialize
```

Compute your NVMe Btrfs swapfile offset for hibernation:

```bash
just swap-offset
```

Put that integer into `my.boot.resumeOffset` in `configuration.nix`, then apply:

```bash
just switch
```

### 5. Enable Secure Boot on Framework Laptop 13 (Lanzaboote)

On first boot, Lanzaboote automatically generates your keys in `/var/lib/sbctl`, exports signed enrollment files with Microsoft + Framework firmware keys (`--microsoft --firmware-builtin`), and signs all UKIs on `/boot`.

1. Verify keys were generated and signed:
   ```bash
   just sb-status
   ```
2. Reboot into Framework UEFI Setup (`systemctl reboot --firmware-setup`).
3. Enter **Secure Boot Setup Mode** on Framework:
   - Go to **Administer Secure Boot**.
   - **Do NOT** use *"Erase all Secure Boot Settings"* (Framework firmware bug).
   - Instead, open **PK Options**, **KEK Options**, and **DB Options** individually, select **Delete \***, and delete each listed signature.
   - Save and exit (`F10`).
4. On the next boot, `systemd-boot` automatically enrolls your keys (or run `just sb-enroll` once booted into NixOS).
5. Reboot into UEFI Setup once more -> **Administer Secure Boot** -> enable **Enforce Secure Boot** -> save and exit (`F10`).
6. Confirm Secure Boot is active:
   ```bash
   bootctl status
   ```

## Day-to-Day Usage

- **Switch config:** `just switch` (or `nh os switch /etc/nixos`)
- **Update flake & rebuild:** `just update`
- **Update everything (NixOS + Flatpak + Brew + Distrobox):** `just update-all`
- **Homebrew:** `brew install <pkg>` works out of the box inside `/home/linuxbrew/.linuxbrew`
- **AppImages:** Launch directly or manage with **Gear Lever**
- **Flatpaks:** Browse/install via **Bazaar**, manage permissions with **Flatseal** and cleanup with **Warehouse**
- **Virtual Machines:** Use **Virt-Manager** (`qemu:///system`, TPM 2.0 + virtiofs + SPICE USB ready) or **Quickemu / QuickGUI**
- **Containers & Dev Environments:** **Docker** is active on boot (`docker`, `docker-compose`, `lazydocker`, `devcontainer`), alongside **Podman**, **Distrobox** (**DistroShelf** / **BoxBuddy**), and **direnv / nix-direnv**
