# Dotfiles

Personal configuration for Neovim, Git, tmux, and Rex.

## Prerequisites

* macOS (deps installer is macOS-only)
* Homebrew
* Git
* make

`make deps-install` installs mise via the official [mise.run installer](https://mise.jdx.dev/installing-mise.html) to `~/.local/bin/mise`. Other dependencies are installed via Homebrew, including `MesloLGS Nerd Font` for terminal icons. See `scripts/install-deps.sh` for the full list.

## Setup

1. Clone the repository: `git clone git@github.com:radanisk/dotfiles.git`
2. Navigate to the repository: `cd dotfiles`
3. Install dependencies: `make deps-install`
4. Install Neovim config: `make nvim-install`
5. Install Git/tmux/Rex configs: `make dotfiles-install`
6. Activate mise in your shell as described below.

## Rex tab navigation (macOS)

`make dotfiles-install` links `files/rex/init.lua` to `~/.config/rex/init.lua`.
To install just this config from the repository root and load it in Rex, run

```sh
./scripts/link.sh "$PWD/files/rex/init.lua" ~/.config/rex/init.lua
rex config check && rex config reload
rex keymap
```

* `Cmd+1` through `Cmd+9` select tabs by position in the current session.
  Counting starts at 1 and follows the current tab order. Missing positions
  leave focus unchanged.
* `Cmd+Shift+B` switches between the two most recently focused tabs across
  sessions on the same Rex server. It uses Rex's focus history, including clicks and keyboard
  navigation, and skips other panes in the current tab.

The bindings leave tab names and sidebar hints unchanged. Any global shortcut
numbers shown by Rex may differ from the positions within a session.

To roll back, remove the symlink with `unlink ~/.config/rex/init.lua`.
If the installer saved a previous config, move the corresponding
`~/.config/rex/init.lua.bak.<timestamp>` back to `~/.config/rex/init.lua`.
Run `rex config reload` and check `rex keymap` for any remaining overrides.

## Markdown diagrams

Neovim displays fenced `mermaid` blocks as inline images through `snacks.image`.
Use a terminal that `snacks.image` recognizes as supporting the Kitty graphics
protocol, such as Kitty. In Rex, diagrams may appear as source text.
The tmux configuration already enables passthrough.
The Markdown Tree-sitter parser must be available (included with Neovim 0.12).

`make deps-install` installs ImageMagick and Mermaid CLI (`mmdc`). Install Google
Chrome in `/Applications`; Neovim configures Puppeteer to use it for rendering
diagrams. To use a different browser location, set `PUPPETEER_EXECUTABLE_PATH`
before starting Neovim.

After installing dependencies, restart Neovim and open a Markdown file containing:

````markdown
```mermaid
flowchart LR
  A[Markdown] --> B[Mermaid] --> C[Neovim]
```
````

Run `:checkhealth snacks` if a diagram does not appear, and check that Google
Chrome is installed or `PUPPETEER_EXECUTABLE_PATH` points to a browser executable.

## mise

Re-running `make deps-install` lets the official installer keep an existing version when it is the same or newer, or update an older one.

This repository does not manage shell startup files. Add this line once to `${ZDOTDIR:-$HOME}/.zshrc`, replacing any existing mise activation:

```sh
eval "$(~/.local/bin/mise activate zsh)"
```

Open a new terminal, then check `command -v mise` and `mise doctor`. Using the explicit executable path for activation works even before `~/.local/bin` is on `PATH`; activation adds it. For other shells, see the [mise shell setup documentation](https://mise.jdx.dev/shell-setup.html).

## Update

Run `make update` to update mise via `~/.local/bin/mise self-update --yes`,
Homebrew packages/casks, tmux plugins (TPM), and Neovim plugins (Lazy).

## tmux agent list

[agenmux](https://github.com/snirt/agenmux) shows coding agents and their states
across tmux sessions. It is installed through TPM by `make dotfiles-install`;
inside an existing tmux session, reload the config and press `prefix + I` to
install missing plugins. The native engine downloads automatically on first load.

With the default prefix (`Ctrl-b`):

* `prefix + A` opens or focuses the sidebar.
* `prefix + e` opens the popup.
* In the list, `.` switches between all panes and agents only, `j`/`k` moves,
  `Enter` jumps to the selected pane, and `q` closes the view.

## Local Git config

This repo keeps personal Git identity out of the shared `gitconfig`. Create a local override at `~/.gitconfig.local` with your name and email. The template contains commented placeholders, so you must edit it before your first commit.

```
cp files/gitconfig.local.example ~/.gitconfig.local
```

`make dotfiles-install` will create `~/.gitconfig.local` from the template if it does not exist.
