#!/usr/bin/env bash
set -euo pipefail

# Claude-Control Installer
# Installs the 13-layer behavioral enforcement system for Claude Code CLI

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()  { echo -e "${BLUE}[info]${NC} $1"; }
ok()    { echo -e "${GREEN}[ok]${NC} $1"; }
warn()  { echo -e "${YELLOW}[warn]${NC} $1"; }
error() { echo -e "${RED}[error]${NC} $1"; }

# ---------- Pre-checks ----------

if ! command -v claude &>/dev/null; then
    error "Claude Code CLI not found. Install it first: https://docs.anthropic.com/en/docs/claude-code"
    exit 1
fi

if ! command -v python3 &>/dev/null; then
    error "python3 not found. Hook scripts require Python 3."
    exit 1
fi

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║         Claude-Control Installer         ║"
echo "║   13-layer behavioral enforcement for    ║"
echo "║           Claude Code CLI                ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# ---------- Step 1: Directories ----------

info "Creating directories..."
mkdir -p "$HOOKS_DIR" "$COMMANDS_DIR"
ok "Directories ready"

# ---------- Step 2: Hook scripts ----------

info "Installing hook scripts..."
cp "$SCRIPT_DIR/hooks/read-before-edit.py" "$HOOKS_DIR/"
cp "$SCRIPT_DIR/hooks/transcript-check.py" "$HOOKS_DIR/"
cp "$SCRIPT_DIR/hooks/post-tool-metrics.py" "$HOOKS_DIR/"
chmod +x "$HOOKS_DIR"/*.py
ok "3 hook scripts installed to $HOOKS_DIR/"

# ---------- Step 3: Slash commands ----------

info "Installing slash commands..."
cp "$SCRIPT_DIR/commands/diagnose.md" "$COMMANDS_DIR/"
cp "$SCRIPT_DIR/commands/status.md" "$COMMANDS_DIR/"
ok "2 slash commands installed (/diagnose, /status)"

# ---------- Step 4: Hookify rules ----------

info "Installing hookify rules..."
for rule in "$SCRIPT_DIR"/hookify-rules/*.local.md; do
    cp "$rule" "$CLAUDE_DIR/"
done
RULE_COUNT=$(ls -1 "$SCRIPT_DIR"/hookify-rules/*.local.md 2>/dev/null | wc -l)
ok "$RULE_COUNT hookify rules installed"

# ---------- Step 5: Settings merge ----------

info "Configuring settings.json..."

if [ ! -f "$SETTINGS_FILE" ]; then
    # No existing settings — create from template
    sed "s|__HOOKS_DIR__|$HOOKS_DIR|g" "$SCRIPT_DIR/templates/settings-hooks.json" > "$SETTINGS_FILE"
    ok "Created $SETTINGS_FILE"
else
    # Existing settings — merge hooks using python
    TEMPLATE="$SCRIPT_DIR/templates/settings-hooks.json"
    python3 -c "
import json, sys

with open('$SETTINGS_FILE') as f:
    settings = json.load(f)

with open('$TEMPLATE') as f:
    template = json.load(f)

# Set effort level
settings['effortLevel'] = template['effortLevel']

# Merge hooks — replace entirely (Claude-Control owns the hook config)
settings['hooks'] = template['hooks']

# Fix paths
hooks_dir = '$HOOKS_DIR'
def fix_paths(obj):
    if isinstance(obj, str):
        return obj.replace('__HOOKS_DIR__', hooks_dir)
    if isinstance(obj, dict):
        return {k: fix_paths(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [fix_paths(i) for i in obj]
    return obj

settings = fix_paths(settings)

with open('$SETTINGS_FILE', 'w') as f:
    json.dump(settings, f, indent=2)
    f.write('\n')

print('Merged hooks and effortLevel into existing settings')
"
    ok "Updated $SETTINGS_FILE (effortLevel: xhigh + all hooks)"
fi

# ---------- Step 6: Install plugins ----------

info "Installing Claude Code plugins..."

if claude plugin list 2>/dev/null | grep -q "hookify"; then
    ok "hookify already installed"
else
    if claude plugin install hookify 2>/dev/null; then
        ok "hookify installed"
    else
        warn "Could not install hookify automatically. Run: claude plugin install hookify"
    fi
fi

if claude plugin list 2>/dev/null | grep -q "claude-md-management"; then
    ok "claude-md-management already installed"
else
    if claude plugin install claude-md-management 2>/dev/null; then
        ok "claude-md-management installed"
    else
        warn "Could not install claude-md-management automatically. Run: claude plugin install claude-md-management"
    fi
fi

# ---------- Step 7: Patch hookify bug ----------

info "Patching hookify hook_event_name bug..."

HOOKIFY_DIR=$(find "$CLAUDE_DIR/plugins/cache" -path "*/hookify/*/hooks" -type d 2>/dev/null | head -1)

if [ -n "$HOOKIFY_DIR" ]; then
    patched=0

    # Patch pretooluse.py
    if [ -f "$HOOKIFY_DIR/pretooluse.py" ]; then
        if ! grep -q "hook_event_name" "$HOOKIFY_DIR/pretooluse.py"; then
            sed -i "/engine = RuleEngine()/i\\        # Inject hook event name so block rules emit permissionDecision: deny\\n        input_data['hook_event_name'] = 'PreToolUse'" "$HOOKIFY_DIR/pretooluse.py"
            patched=$((patched + 1))
        else
            patched=$((patched + 1))
        fi
    fi

    # Patch stop.py
    if [ -f "$HOOKIFY_DIR/stop.py" ]; then
        if ! grep -q "hook_event_name" "$HOOKIFY_DIR/stop.py"; then
            sed -i "/engine = RuleEngine()/i\\        # Inject hook event name so block rules work\\n        input_data['hook_event_name'] = 'Stop'" "$HOOKIFY_DIR/stop.py"
            patched=$((patched + 1))
        else
            patched=$((patched + 1))
        fi
    fi

    if [ $patched -eq 2 ]; then
        ok "Hookify patched (block rules now actually block)"
    else
        warn "Could only patch $patched/2 hookify files. Check $HOOKIFY_DIR"
    fi
else
    warn "Hookify plugin directory not found. Patch will be needed after installing hookify."
fi

# ---------- Step 8: CLAUDE.md ----------

info "Installing CLAUDE.md..."

CLAUDE_MD="$HOME/CLAUDE.md"
if [ -f "$CLAUDE_MD" ]; then
    warn "$CLAUDE_MD already exists — not overwriting"
    warn "Review $SCRIPT_DIR/templates/CLAUDE.md and merge manually"
else
    cp "$SCRIPT_DIR/templates/CLAUDE.md" "$CLAUDE_MD"
    ok "Installed $CLAUDE_MD (12 behavioral rules)"
fi

# ---------- Step 9: Memory files ----------

info "Setting up memory files..."

# Find or create the project memory directory
# Claude Code uses projects/-<working_dir_path>/memory/
PROJECT_DIR="$CLAUDE_DIR/projects"
if [ -d "$PROJECT_DIR" ]; then
    # Find existing project directories
    MEMORY_DIR=$(find "$PROJECT_DIR" -name "memory" -type d 2>/dev/null | head -1)
fi

if [ -z "${MEMORY_DIR:-}" ]; then
    # Create a default project memory directory based on home
    SAFE_HOME=$(echo "$HOME" | tr '/' '-')
    MEMORY_DIR="$PROJECT_DIR/$SAFE_HOME/memory"
    mkdir -p "$MEMORY_DIR"
fi

for tmpl in "$SCRIPT_DIR"/templates/memory/*.md; do
    base=$(basename "$tmpl")
    if [ -f "$MEMORY_DIR/$base" ]; then
        warn "$base already exists in memory — skipping"
    else
        cp "$tmpl" "$MEMORY_DIR/$base"
        ok "Created $base"
    fi
done

# ---------- Done ----------

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║       Claude-Control installed!          ║"
echo "╚══════════════════════════════════════════╝"
echo ""
echo "What was installed:"
echo "  - 3 hook scripts (read-before-edit, transcript-check, metrics)"
echo "  - 2 slash commands (/diagnose, /status)"
echo "  - $(echo $RULE_COUNT) hookify rules (destructive ops, system files, GRUB, log update)"
echo "  - Session hooks (start, prompt, stop, pre-tool, post-tool)"
echo "  - CLAUDE.md behavioral rules"
echo "  - Memory system (session log, investigation discipline)"
echo "  - effortLevel: xhigh"
echo ""
echo "To verify, start Claude Code and check:"
echo "  1. Session log prompt appears on startup"
echo "  2. /diagnose and /status commands are available"
echo "  3. Try editing a file without reading it first (should be blocked)"
echo ""
