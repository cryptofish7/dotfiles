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

Node 22 via nvm, then the agent CLIs:

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
nvm install 22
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

## Syncing omp MCP servers

`setup.sh` links `config/omp/config.yml` but copies `config/omp/mcp.json`, because omp replaces `mcp.json` atomically on every write, which would break a symlink. After changing servers in omp (`/mcp add`, `enable`, `disable`, `reauth`), sync back:

```bash
cp ~/.omp/agent/mcp.json ~/dotfiles/config/omp/mcp.json
```

Running `setup.sh` again backs up a differing `~/.omp/agent/mcp.json` to `mcp.json.bak-<timestamp>` before copying the repo version over it.

## Supported Languages

Neovim LSP: Go, Python, Rust, TypeScript/JavaScript, Lua, Solidity, C/C++, JSON, Markdown.
