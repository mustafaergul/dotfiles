# dotfiles

My macOS configuration, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Stow links files in `$HOME` to this checkout. Editing a linked file changes the
working tree. Run `dotpush` to commit and push your changes.

| Linked path | Purpose |
| --- | --- |
| `~/.zshrc` | Zsh, Oh My Zsh, Pure, aliases and tool initialization |
| `~/.gitconfig` | Shared Git preferences and a local settings include |
| `~/.wezterm.lua` | WezTerm |
| `~/.config/aerospace` | AeroSpace window manager |
| `~/.config/atuin` | Atuin shell history settings |
| `~/.config/herdr/config.toml` | Herdr configuration |
| `~/.config/nvim` | Neovim 0.13, lazy.nvim and Treesitter |
| `~/.config/tmux` | tmux configuration used by `tn` and `ta` |

The repo also tracks `.bashrc` and `.vimrc`. Stow skips both, along with
`.githooks` and the repository metadata. See [.stow-local-ignore](.stow-local-ignore).

## Set up a new Mac

Use the checkout path below because the `dotpush` alias depends on it.
The clone command assumes GitHub SSH access.

```sh
brew install stow gitleaks
git clone git@github.com:mustafaergul/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
git config --local core.hooksPath .githooks
```

Set the public author identity for this clone. Replace both placeholders
with your GitHub username and the noreply address from
[GitHub email settings](https://github.com/settings/emails).

```sh
git config --local user.name "YOUR_GITHUB_USERNAME"
git config --local user.email "YOUR_GITHUB_NOREPLY_EMAIL"
```

Create Herdr's directory before linking so only its config file is linked.
Its logs, sockets and session data should stay outside this public repo.

```sh
mkdir -p ~/.config/herdr
stow -nv -t "$HOME" .
```

Review the preview. Back up and move aside any conflicting files, then run
the preview again. Once the links look right, apply them from the repo root.

```sh
stow -t "$HOME" .
```

### Private settings

Keep these optional files directly in your home directory, outside the checkout.

| File | What goes here |
| --- | --- |
| `~/.zshrc.local` | Private aliases, paths and environment variables. Zsh sources it last. |
| `~/.gitconfig.local` | Personal Git identity and work-specific merge drivers. The public identity above takes precedence in this repo. |

### Application setup

- **Zsh** uses Oh My Zsh with `zsh-autosuggestions` and `zsh-syntax-highlighting`,
  plus Pure, rbenv, mise and Atuin. Install these before starting a new Zsh
  session. The `cat` alias uses bat and `lg` uses Lazygit.
- **Neovim** bootstraps lazy.nvim on first launch. Install Neovim 0.13,
  the Tree-sitter CLI (`brew install tree-sitter-cli`) and a C compiler for
  parser builds. Run `:checkhealth nvim-treesitter` to check the setup.
- **tmux** uses `~/.config/tmux/.tmux/.tmux.conf`. A fresh clone has an
  empty TPM directory because the repo records the plugin manager commit
  without a `.gitmodules` entry. To install the recorded version, run the
  following once from the repo root on a fresh clone.

```sh
tpm=.config/tmux/.tmux/plugins/tpm
git clone https://github.com/tmux-plugins/tpm.git "$tpm"
git -C "$tpm" checkout --detach "$(git rev-parse "HEAD:$tpm")"
```

Start a session with `tn`, then press `Ctrl-b` followed by `I` to install
tmux plugins. Use `ta` to attach to a session.

## Daily use

Review new files before publishing. From any directory in Zsh, run:

```sh
git -C ~/Projects/dotfiles status --short
dotpush
```

`dotpush` changes to the repo, stages **all changes** with `git add -A`,
commits with the message `update dotfiles` and pushes if the commit succeeds.
The [pre-commit hook](.githooks/pre-commit) blocks a commit if Gitleaks
is missing, fails or detects a potential secret. Review personal details
like email addresses and work paths yourself.

To run the same check manually on already staged changes:

```sh
cd ~/Projects/dotfiles
git hook run pre-commit
```

## Unlink

```sh
cd ~/Projects/dotfiles
stow -D -t "$HOME" .
```

This removes the links and leaves the checkout and private files in place.
Restore any original files from your backup.
