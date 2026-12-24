![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/gaofengnan/fnm-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/gaofengnan/fnm-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/fnm-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/fnm-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/gaofengnan/fnm-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>fnm for Debian
   </p>
</h1>
<p align="center">
 fnm (Fast Node Manager) is a fast and simple Node.js version manager, built in Rust.
</p>

# fnm for Debian

> Fork of [dariogriffo/fnm-debian](https://github.com/dariogriffo/fnm-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [fnm](https://github.com/Schniz/fnm/) hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- armhf (ARMv7) - All distributions (built from upstream's `fnm-arm32` binary)

These are the Linux architectures upstream publishes. There are no i386,
armel, ppc64el, s390x or riscv64 packages.

The binaries are upstream's own release builds, repackaged unchanged (each
download is checked against the sha256 digest GitHub records for it). amd64
and arm64 are statically linked and depend on nothing; armhf needs glibc 2.18
and `libgcc-s1`. All three run on every supported distribution.

> ℹ️ The package ships only the **`fnm`** command, with bash, zsh and fish
> completions. Node.js versions are not installed system-wide: fnm downloads
> them from nodejs.org into each user's home (`~/.local/share/fnm` by default,
> or `$FNM_DIR`). fnm has no self-updater; new releases come through apt.

### Shell setup

Enable fnm once in your shell's startup file, then open a new shell:

```sh
# bash: ~/.bashrc
eval "$(fnm env --use-on-cd --shell bash)"

# zsh: ~/.zshrc
eval "$(fnm env --use-on-cd --shell zsh)"

# fish: ~/.config/fish/conf.d/fnm.fish
fnm env --use-on-cd --shell fish | source
```

```sh
fnm install --lts      # download the latest LTS Node.js
fnm use lts-latest
node --version
```

`--use-on-cd` switches versions when you enter a directory with a
`.node-version` or `.nvmrc` file (or a `package.json` with `engines.node`).

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the fnm source code, see
[fnm](https://github.com/Schniz/fnm/).

## Install/Update

### The Debian way

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install -y fnm
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/gaofengnan/fnm-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <fnm_version> <build_version> <architecture>
# Example: ./build.sh 1.39.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <fnm_version> <build_version> all
# Example: ./build.sh 1.39.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf)

## Disclaimer

- This repo is not open for issues related to fnm. This repo is only for _unofficial_ Debian packaging.
