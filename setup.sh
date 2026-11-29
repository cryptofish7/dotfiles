#!/bin/bash

DOTFILES="$HOME/dotfiles"

echo "Linking dotfiles..."

# Zsh
ln -sf "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"

# XDG configs (~/.config/)
mkdir -p "$HOME/.config"
ln -sfn "$DOTFILES/config/nvim" "$HOME/.config/nvim"
ln -sfn "$DOTFILES/config/ghostty" "$HOME/.config/ghostty"
ln -sfn "$DOTFILES/config/gh" "$HOME/.config/gh"
ln -sfn "$DOTFILES/config/git" "$HOME/.config/git"
ln -sfn "$DOTFILES/config/karabiner" "$HOME/.config/karabiner"

# Claude Code
mkdir -p "$HOME/.claude"
ln -sf "$DOTFILES/config/claude/settings.json" "$HOME/.claude/settings.json"
# Remove real dirs so ln -sfn can create symlinks
[ -d "$HOME/.claude/skills" ] && [ ! -L "$HOME/.claude/skills" ] && rm -rf "$HOME/.claude/skills"
[ -d "$HOME/.claude/commands" ] && [ ! -L "$HOME/.claude/commands" ] && rm -rf "$HOME/.claude/commands"
ln -sfn "$DOTFILES/config/agents/skills" "$HOME/.claude/skills"
ln -sfn "$DOTFILES/config/claude/commands" "$HOME/.claude/commands"

# Codex
mkdir -p "$HOME/.codex"
ln -sf "$DOTFILES/config/codex/config.toml" "$HOME/.codex/config.toml"
[ -d "$HOME/.codex/skills" ] && [ ! -L "$HOME/.codex/skills" ] && rm -rf "$HOME/.codex/skills"
ln -sfn "$DOTFILES/config/agents/skills" "$HOME/.codex/skills"

# Personal agents are gone (repo agents come from each project); drop leftover links into the dotfiles
for link in "$HOME/.claude/agents" "$HOME/.codex/agents"; do
  [ -L "$link" ] && case "$(readlink "$link")" in "$DOTFILES"/*) rm "$link" ;; esac
done

# omp: config.yml is a symlink (omp saves through it to the target).
# mcp.json is copied: omp rewrites it with temp file + rename, which would replace a symlink.
# scripts/sync.sh copies it back into the repo on each run: every two weeks (checked Sundays 18:00 and at login), or by hand.
mkdir -p "$HOME/.omp/agent"
ln -sf "$DOTFILES/config/omp/config.yml" "$HOME/.omp/agent/config.yml"
if ! cmp -s "$DOTFILES/config/omp/mcp.json" "$HOME/.omp/agent/mcp.json"; then
  [ -e "$HOME/.omp/agent/mcp.json" ] && mv "$HOME/.omp/agent/mcp.json" "$HOME/.omp/agent/mcp.json.bak-$(date +%Y%m%d-%H%M%S)"
  cp "$DOTFILES/config/omp/mcp.json" "$HOME/.omp/agent/mcp.json"
fi

# Agents: the single source for personal skills (Claude Code, Codex and omp all read it). Project skills live in each repo's .claude/skills.
mkdir -p "$HOME/.agents"
[ -d "$HOME/.agents/skills" ] && [ ! -L "$HOME/.agents/skills" ] && rm -rf "$HOME/.agents/skills"
ln -sfn "$DOTFILES/config/agents/skills" "$HOME/.agents/skills"

# Dotfiles sync every two weeks (checked Sundays 18:00 and at login; scripts/sync.sh --scheduled). bootout first so re-running reloads it.
mkdir -p "$HOME/Library/LaunchAgents"
rm -f "$HOME/Library/LaunchAgents/com.cryptofish.dotfiles-sync.plist"
cp "$DOTFILES/config/launchd/com.cryptofish.dotfiles-sync.plist" "$HOME/Library/LaunchAgents/com.cryptofish.dotfiles-sync.plist"
launchctl bootout "gui/$UID/com.cryptofish.dotfiles-sync" 2>/dev/null || true
launchctl bootstrap "gui/$UID" "$HOME/Library/LaunchAgents/com.cryptofish.dotfiles-sync.plist"

echo "Done"
