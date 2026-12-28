# NixOS Dotfiles

Personal NixOS configuration using **Nix Flakes** and **Home Manager**.

It configures two machines: my laptop (`larptop`, a ThinkPad X1 Carbon Gen 9 running niri, purple/mauve theme) and my desktop (`desktop`, Hyprland, green/blue theme, AMD GPU, set up for gaming, streaming, recording and video editing).

## Overview

* **OS:** NixOS (using `nixos-unstable`)

* **Window Manager:** [Niri](https://github.com/YaLTeR/niri) on the laptop, [Hyprland](https://hypr.land) (Lua config, UWSM session) on the desktop

* **Shell & Bar:** [Noctalia](https://github.com/noctalia-dev/noctalia) shell

* **Display Manager / Greeter:** `greetd` with `tuigreet`

* **Locale & Keyboard Layout:** English and French locales, French keyboard layout, French and English dictionaries

* **Terminal:** Alacritty

* **Shell:** Zsh (with Oh My Zsh, autosuggestions, syntax highlighting, Fastfetch, and [nix-index-database](https://github.com/nix-community/nix-index-database): unknown commands suggest the package that provides them, `, foo` runs `foo` without installing it)

* **App Launcher:** Fuzzel (themed from the host's palette)

* **Editors:** Neovim (basic config with Catppuccin Mocha theme, hybrid line numbers, Lualine), VS Code, IntelliJ IDEA, WebStorm, Kate

* **Development:** Git + GitHub CLI + lazygit, direnv, Python + uv (uv only uses the Nix Python), JDK 25 + Maven, Node.js, GCC, Docker, Claude Code, Claude Desktop, opencode, antigravity-cli

* **Apps:** Firefox (old UI pinned), Spotify, Vesktop (with two Vencord plugins, see below), LibreOffice, Okular, VLC, PeaZip, [PhotoCraft](https://github.com/storytold/photocraft)

* **Flatpak:** declarative through [nix-flatpak](https://github.com/gmodena/nix-flatpak) (Sober, Vinegar). Flatpaks installed by hand are removed on the next rebuild, so `services/flatpak.nix` is the source of truth

* **Gaming:** Steam (with Proton-GE), GameMode, Gamescope, MangoHud, ProtonPlus, Prism Launcher

* **Desktop only:** AMD GPU (amdgpu in initrd, ROCm OpenCL, latest kernel), OBS Studio (virtual camera, PipeWire audio capture, Vulkan game capture, background removal), GPU Screen Recorder, [Iriun Webcam](https://iriun.com) (phone as webcam), Kdenlive, Audacity, ffmpeg, zram swap

* **Laptop only:** TLP, thermald, Intel VA-API video decoding, fwupd firmware updates, Docker started on demand

* **Both:** udev rule so the browser can configure my SayoDevice O3C keypad

### Vesktop plugins

Vesktop runs nixpkgs' Vencord build with two userplugins baked in (`programs/_gdAutoDeafen`, `programs/_muteOwnStreamAudio`):

* **GDAutoDeafen** ([source](https://github.com/snytex/AutoDeafen-Linux)): listens on `127.0.0.1:8787`, where the Geode mod in Geometry Dash connects to deafen and undeafen me. It has to be enabled once in Vencord → Plugins.
* **MuteOwnStreamAudio** (on by default): stops Discord from briefly playing my own stream's audio back to me when I start a stream or (un)deafen.

## Repository Structure

The config follows the [dendritic pattern](https://github.com/mightyiam/dendritic): every `.nix` file under `modules/` is a [flake-parts](https://flake.parts) module, loaded automatically by [import-tree](https://github.com/vic/import-tree). File paths carry no meaning to Nix, they only exist for organisation, so files can be moved or renamed freely. Paths containing a `/_` segment (`_hardware-configuration.nix`, `_gdAutoDeafen/`, `packages/_*.nix`) are ignored by import-tree and imported explicitly instead.

Each file defines one *feature*, as `flake.modules.nixos.<name>` (system side) and/or `flake.modules.homeManager.<name>` (home-manager side). Features with actual configuration get their own file whereas plain package lists and one-liners are folded into the bundle that uses them. Several files can still contribute to the same feature (e.g. `hosts/larptop/home.nix` appends monitor outputs to the niri config).

```
.
├── flake.nix                 # Inputs + `mkFlake (import-tree ./modules)`, nothing else
├── statix.toml               # Lint settings
├── .github/workflows/        # Weekly lock updates, host builds + binary cache, lint
└── modules/
    ├── flake/                # Flake plumbing: systems, `configurations.nixos` -> nixosConfigurations, checks, VM apps, `nix fmt`
    ├── system/               # base (nix, boot, firmware, core packages), locale, networking, home-manager, auto-upgrade,
    │                         # laptop stuff, spellcheck, v4l2loopback (virtual webcams), vm
    ├── services/             # audio, docker, flatpak
    ├── desktop/              # desktop (bundle + fonts, portals, file manager...), niri, hyprland, greetd, noctalia, fuzzel, alacritty
    ├── theme/                # palette (mauve, lagoon), gtk/qt dark theme
    ├── hardware/             # amd-gpu for desktop, sayodevice udev rule
    ├── programs/             # shell (zsh, direnv, fastfetch...), neovim, editors, git, dev, apps, vesktop (+ its plugins)
    ├── packages/             # Packages not in nixpkgs (Iriun Webcam, PhotoCraft)
    ├── gaming.nix            # Steam, gamemode, gamescope, mangohud
    ├── streaming.nix         # OBS, gpu-screen-recorder
    ├── video-editing.nix     # Kdenlive, Audacity, ffmpeg
    ├── iriun.nix             # Iriun Webcam + its virtual camera and firewall port
    ├── photocraft.nix        # PhotoCraft image editor
    ├── users/
    │   └── mrepis.nix        # My user account, git identity and home-manager feature list
    └── hosts/
        ├── larptop/
        │   ├── default.nix                 # Which features the laptop uses
        │   ├── hardware.nix                # Hardware additions (VA-API driver, fwupd)
        │   ├── _hardware-configuration.nix # nixos-generate-config output, untouched
        │   └── home.nix                    # Laptop-only home-manager bits (monitor outputs, kbd backlight aliases)
        └── desktop/
            ├── default.nix                 # Which features the desktop uses (module name `desktop-pc`, hostname `desktop`), kernel, zram
            ├── hardware.nix                # Extra disks (games, data)
            ├── _hardware-configuration.nix # nixos-generate-config output, untouched
            └── home.nix                    # Monitors, workspaces, VRR, tearing for games
```

### How features reach a machine

* A **host** (`hosts/<name>/default.nix`) declares `configurations.nixos.<name>` and imports NixOS features/bundles (`base`, `desktop`, `gaming`, `laptop`, ...) plus a user (`mrepis`).
* A **user** (`users/mrepis.nix`) creates the account and imports the home-manager features they want on every machine (`shell`, `editors`, `dev`, `apps`).
* The **desktop** bundle imports the system side of the graphical session *and* adds its home-manager side (noctalia, fuzzel, theme...) to every home-manager user of the host via `home-manager.sharedModules`. The compositor (`niri` or `hyprland`) is imported separately by the host and wires itself the same way, including the greetd session and its desktop portal.
* The **palette** is picked per host by adding `mauve` or `lagoon` to `home-manager.sharedModules`. Fuzzel, fastfetch, the zsh prompt, lazygit and the compositor borders read their colors from it.
* Host-specific home-manager config (monitor layout, hardware quirks) lives in `hosts/<name>/home.nix` and is added the same way.
* **Packages not in nixpkgs** live in `packages/_<name>.nix` as regular `callPackage` functions. An overlay makes them `pkgs.<name>` on every host, and `nix build .#<name>` builds one on its own.
* **Virtual webcams** are declared with `v4l2loopback.devices."<label>".number = N;` (OBS uses `/dev/video1`, Iriun `/dev/video2`), and `system/v4l2loopback.nix` loads the kernel module with all of them.

### Hardware configs

Each host keeps `nixos-generate-config`'s output untouched in `_hardware-configuration.nix`, so it can be replaced with fresh output (`nixos-generate-config --show-hardware-config`). Anything added by hand (extra disks, drivers) goes in `hardware.nix` next to it. The generated files are skipped by the formatter and linters.

## Updates & CI

* Every Sunday, a GitHub Action updates `flake.lock` in a PR, builds both hosts, pushes the results to the [epis-nixos](https://epis-nixos.cachix.org) Cachix cache and merges the PR once both builds succeed. Pushes to `main` are built and cached the same way.
* To get an update without waiting for Sunday, run that workflow by hand with `nup`, for some inputs (`nup claude-desktop noctalia`) or all of them (`nup`). Once it has merged, `nrgh` switches to it right away (both are in `programs/shell.nix`).
* Each machine checks GitHub daily (`system/auto-upgrade.nix`) and builds `main`, mostly downloading from the cache. The new system is only made the boot default, so it becomes active on the next reboot.
* That also means a local change that was switched to with `nrsw` (`sudo nixos-rebuild switch` on this repo) but not pushed gets replaced on the next reboot after the daily upgrade, so push changes before rebooting.
* A lint workflow checks formatting (`nix fmt`, nixfmt) and runs statix and deadnix on every push and PR. Run `nix fmt` before committing.

## Testing a host in a VM

```sh
nix run .#vm-desktop    # or .#vm-larptop
```

This boots the host in QEMU with an accelerated virtio GPU (6 GB RAM, 4 cores). Log in as `mrepis` with password `nixos`. The VM's disk is `./<host>.qcow2` (gitignored). Delete it to start from scratch. VM-only settings live in `virtualisation.vmVariant` (`system/vm.nix`, plus small bits in `users/mrepis.nix` and `desktop/hyprland.nix`) and never touch the real systems. VMs don't auto-upgrade or garbage-collect.

## Theme & Appearance

Each host uses one palette across components (`theme/palette.nix`): purple/mauve (`mauve`) on the laptop, green/blue (`lagoon`) on the desktop.

* **Fuzzel:** Background, matches, selection and border from the palette.

* **Fastfetch / zsh prompt / lazygit:** Logo, keys, prompt and borders from the palette.

* **Niri / Hyprland:** Focus ring / gradient window borders from the palette.

* **GTK / Qt:** Adwaita dark for GTK apps, Breeze dark for Qt apps.

* **Neovim:** Catppuccin Mocha colorscheme with relative line numbering and custom statusline.

* **Terminal:** JetBrainsMono Nerd Font and 95% background opacity.

* **Noctalia:** Custom bar and appearance made in the GUI, then added to the repo (`desktop/noctalia.nix`). Its colors come from the wallpaper (Material You), not the palette. Edits made in the GUI don't update the Nix config but `~/.local/state/noctalia/settings.toml`, which overrides it, so to make them permanent copy them into `desktop/noctalia.nix` and move/remove `settings.toml`.

## AI Usage Notice

This config contains AI-generated text. I try to only use it to gain time and to understand everything that it wrote. 99% of decisions have been made by me, and I have always double-checked everything written by AI. However, I do want to say that using Claude Code has sped up the writing of this config massively: when I refactored my config to use the dendritic pattern, I made the design decisions, but rewriting the whole thing by hand would have taken a long time. I don't want to seem like I'm in love with AI, far from it actually. But I have to admit that it is a great help when making big changes like this, as well as to find fixes for weird bugs.
