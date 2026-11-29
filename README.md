# My Dotfiles

My preferred setup on macOS: Ghostty + Zsh + Neovim, with Claude Code, Codex, omp and T3 Code as coding agents.

## Quick Start

```bash
git clone git@github.com:cryptofish7/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh
```

## Prerequisites

Install via Homebrew:

```bash
brew install neovim fzf ripgrep gh
brew install --cask ghostty font-jetbrains-mono-nerd-font t3-code
brew install can1357/tap/omp
```

Node 22 via nvm, then the agent CLIs. Run `./setup.sh` first: it links `~/.zshrc`, which loads nvm (on a fresh Mac the nvm installer otherwise reports "profile not found").

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
source ~/.zshrc
nvm install 22.23.4 && corepack enable
curl -fsSL https://claude.ai/install.sh | bash   # Claude Code
npm install -g @openai/codex                     # Codex
```

## What's Included

| Path | Purpose |
|------|---------|
| `config/ghostty/` | Terminal (Dark+, JetBrains Mono, split keybinds) |
| `zsh/.zshrc` | Shell config with aliases, fzf, nvm, custom prompt |
| `config/nvim/` | Neovim - LSP, Treesitter, Telescope, formatting |
| `config/gh/` | GitHub CLI preferences |
| `config/git/` | Global gitignore |
| `config/karabiner/` | Razer Naga mouse remapping for WoW |
| `config/claude/` | Claude Code settings and slash commands |
| `config/codex/` | Codex config |
| `config/omp/` | omp settings and MCP servers |
| `config/agents/skills/` | Personal skills shared by Claude Code, Codex and omp |
| `scripts/sync.sh` | Dotfiles sync every two weeks (checked Sundays 18:00 and at login; LaunchAgent in `config/launchd/` runs `sync.sh --scheduled`, which skips until 13 days after the last success recorded in `~/.local/state/dotfiles-sync/last-success`); run `scripts/sync.sh` any time to sync now; logs at `~/Library/Logs/dotfiles-sync.log` |

## Syncing omp MCP servers

`setup.sh` links `config/omp/config.yml` but copies `config/omp/mcp.json`, because omp replaces `mcp.json` atomically on every write, which would break a symlink. `scripts/sync.sh` copies `~/.omp/agent/mcp.json` back into the repo on every run, so after changing servers in omp (`/mcp add`, `enable`, `disable`, `reauth`) the next scheduled sync picks it up; to sync now, run `scripts/sync.sh`.

Running `setup.sh` again backs up a differing `~/.omp/agent/mcp.json` to `mcp.json.bak-<timestamp>` before copying the repo version over it.

## Supported Languages

Neovim LSP: Go, Python, Rust, TypeScript/JavaScript, Lua, Solidity, C/C++, JSON, Markdown.
