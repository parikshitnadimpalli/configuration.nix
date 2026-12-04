# Bazzite-style task runner (`just <recipe>`) for this NixOS flake

default:
    @just --list

# Rebuild and switch the active NixOS configuration
switch:
    nh os switch .

# Test configuration without adding a boot entry
test:
    nh os test .

# Update all flake inputs (nixpkgs, ryoku, lanzaboote, disko, etc.) and rebuild
update:
    nix flake update
    nh os switch .

# Update everything (NixOS, Flatpak, Homebrew, Distrobox) via topgrade
update-all:
    topgrade

# Clean old NixOS generations and optimize the Nix store
clean:
    nh clean all --keep-since 7d --keep 5
    nix store optimise

# Format all Nix files in this repository
fmt:
    nix fmt

# Validate flake syntax and evaluation
check:
    nix flake check

# Check Secure Boot and Lanzaboote signing status
sb-status:
    sudo sbctl status
    sudo sbctl verify
    bootctl status

# Manually enroll Secure Boot keys on Framework 13 (includes Microsoft + Framework firmware keys)
sb-enroll:
    sudo sbctl enroll-keys --microsoft --firmware-builtin

# Print the Btrfs swapfile physical offset for configuration.nix -> my.boot.resumeOffset
swap-offset:
    sudo btrfs inspect-internal map-swapfile -r /swap/swapfile

# Materialize Ryoku desktop user configuration
ryoku-materialize:
    nix run github:Ryoku-dev/Ryoku-on-NixOS/main#ryoku-materialize
