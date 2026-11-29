# Dotfiles

Personal macOS dev environment: Ghostty + Zsh + Neovim, with Claude Code, Codex, omp and T3 Code as coding agents.

## Repo Structure

| Path | What it configures |
|------|--------------------|
| `config/ghostty/config` | Ghostty: Dark+ theme, JetBrains Mono, split keybinds (`ctrl+h/j/k/l` move, `ctrl+\`/`ctrl+-` split, `ctrl+y` close) |
| `zsh/.zshrc` | Shell: aliases (`cc` Claude Code, `cx` Codex), prompt, PATH, fzf, pnpm, nvm; sources `~/.zshrc.local` |
| `config/nvim/init.lua` | Neovim: LSP, Treesitter, Telescope, formatting (Kickstart-based, single-file) |
| `config/gh/` | GitHub CLI |
| `config/git/ignore` | Global gitignore |
| `config/karabiner/` | Razer Naga mouse remapping |
| `config/claude/settings.json` | Claude Code user settings (status line, plugins) |
| `config/claude/commands/` | Claude Code user slash commands |
| `config/codex/config.toml` | Codex user config (model, TUI status line, trusted projects, plugins, MCP servers); Codex rewrites it |
| `config/omp/config.yml` | omp user settings (theme, model roles, fallback chains); omp rewrites it |
| `config/omp/mcp.json` | omp user MCP servers (project servers come from each repo's `.mcp.json`) |
| `config/agents/skills/` | Personal skills shared by Claude Code, Codex and omp |
| `setup.sh` | Links (and for `mcp.json`, copies) everything into place |
| `scripts/sync.sh`, `config/launchd/` | Dotfiles sync every two weeks (checked Sundays 18:00 and at login; `--scheduled` skips until 13 days after the last success in `~/.local/state/dotfiles-sync/last-success`): copies `~/.omp/agent/mcp.json` back, aborts on likely secrets, commits, pulls with rebase, pushes (never forces); run `scripts/sync.sh` any time (a manual run ignores the stamp); logs at `~/Library/Logs/dotfiles-sync.log` |

There are no personal agents: agents come from each project repo.

## How Setup Works

`setup.sh` links configs to their expected locations:
- `zsh/.zshrc` -> `~/.zshrc`
- `config/{nvim,ghostty,gh,git,karabiner}` -> `~/.config/*`
- `config/claude/settings.json` -> `~/.claude/settings.json`
- `config/claude/commands/` -> `~/.claude/commands/`
- `config/codex/config.toml` -> `~/.codex/config.toml`
- `config/omp/config.yml` -> `~/.omp/agent/config.yml`
- `config/agents/skills/` -> `~/.claude/skills/`, `~/.codex/skills/` and `~/.agents/skills/`

`config/omp/mcp.json` is copied to `~/.omp/agent/mcp.json`, not linked: omp rewrites that file with a temp file plus rename, which would replace a symlink. `scripts/sync.sh` copies `~/.omp/agent/mcp.json` back into the repo on each run.

`setup.sh` also links `config/launchd/com.cryptofish.dotfiles-sync.plist` into `~/Library/LaunchAgents/` and reloads it (`launchctl bootout`, then `bootstrap gui/$UID`).

`setup.sh` also removes leftover `~/.claude/agents` and `~/.codex/agents` symlinks that point into this repo.

When editing configs, edit the files in this repo; the symlinks mean changes take effect immediately (after sourcing/reloading where needed). Don't flag symlinked content as duplication. Codex and omp write their own settings back into the linked files, so a diff in `config/codex/config.toml` or `config/omp/config.yml` may be the tool's, not a person's.

`config/agents/skills/.system/` and `config/agents/skills/synced/` are written by Codex and Claude account sync; they are gitignored.

## Testing Changes

- **Zsh**: `source ~/.zshrc`
- **Neovim**: Restart nvim (`:q` and reopen)
- **Ghostty**: Reload config (`cmd+shift+,`) or restart Ghostty
- **Claude Code, Codex, omp**: start a new session (omp also reloads `config.yml` live)

## Rules

- Always read the actual config file before answering questions about it. Never guess at keybindings, options, or defaults.
- When unsure about tool-specific behavior (Ghostty flags, omp settings, etc.), look up docs or `--help` output first.
- Keep configs minimal. Don't add comments explaining obvious settings.
- Neovim config is a single `init.lua` — don't split it into multiple files.
