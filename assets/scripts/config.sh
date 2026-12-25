#!/usr/bin/env bash
# A rebuild script that commits on a successful build

pushd ~/mysystem
nvim -p home.nix configuration.nix flake.nix
alejandra . &>/dev/null
echo "NixOS Rebuilding..."
sudo nixos-rebuild test --flake path:.#nixos
popd
notify-send -e "NixOS Rebuilt OK!" --icon=software-update-available
