<div align="center">

# fnm

> Fork of [dariogriffo/fnm-debian](https://github.com/dariogriffo/fnm-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Fast and simple Node.js version manager, built in Rust.**

![GitHub Release](https://img.shields.io/github/v/release/Schniz/fnm?display_name=tag)
![GitHub License](https://img.shields.io/github/license/Schniz/fnm)

</div>

## About

fnm (Fast Node Manager) installs and switches between Node.js versions. It
downloads official Node.js builds from nodejs.org into your home directory
(`~/.local/share/fnm` by default, or `$FNM_DIR`), reads the version a project
asks for from `.node-version`, `.nvmrc` or the `engines.node` field of
`package.json`, and can switch automatically when you `cd` into a project.

This package installs only the `fnm` command, with bash, zsh and fish
completions. Node.js itself is not installed system-wide: each user installs
the versions they need with `fnm install`.

## Shell setup

fnm works through a few environment variables, so enable it once in your
shell's startup file:

```sh
# bash: ~/.bashrc
eval "$(fnm env --use-on-cd --shell bash)"

# zsh: ~/.zshrc
eval "$(fnm env --use-on-cd --shell zsh)"

# fish: ~/.config/fish/conf.d/fnm.fish
fnm env --use-on-cd --shell fish | source
```

Then open a new shell and install a Node.js version:

```sh
fnm install --lts
fnm use lts-latest
node --version
```

`--use-on-cd` switches versions when you enter a directory with a
`.node-version` or `.nvmrc` file. Leave it out if you only want manual
`fnm use`.

## Updates

fnm has no self-updater. New fnm releases come through apt.

**[Read the documentation](https://github.com/Schniz/fnm#readme)**
