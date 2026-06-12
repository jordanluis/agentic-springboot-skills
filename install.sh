#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="."
TOOL=""

show_help() {
cat << EOF
jordanluis Enterprise Architecture Installer

Usage:
  ./install.sh -t TOOL [-d DIRECTORY]

Options:
  -t, --tool       codex | claude | antigravity
  -d, --dir        Target project directory. Default: current directory
  -h, --help       Show this help

Examples:
  ./install.sh -t codex
  ./install.sh -t codex -d ~/workspace/my-project
  ./install.sh --tool claude --dir ~/workspace/my-project
  ./install.sh --tool antigravity
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -t|--tool)
            TOOL="${2:-}"
            shift 2
            ;;
        -d|--dir)
            TARGET_DIR="${2:-}"
            shift 2
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "Unknown argument: $1"
            echo
            show_help
            exit 1
            ;;
    esac
done

if [[ -z "$TOOL" ]]; then
    echo "Error: tool not specified"
    echo
    show_help
    exit 1
fi

if [[ ! -d "$SCRIPT_DIR/.codex/skills" ]]; then
    echo "Error: source skills not found: $SCRIPT_DIR/.codex/skills"
    exit 1
fi

if [[ ! -f "$SCRIPT_DIR/AGENTS.md" ]]; then
    echo "Error: AGENTS.md not found: $SCRIPT_DIR/AGENTS.md"
    exit 1
fi

mkdir -p "$TARGET_DIR"

case "$TOOL" in
    codex)
        echo "Installing Codex support..."
        mkdir -p "$TARGET_DIR/.codex"
        rm -rf "$TARGET_DIR/.codex/skills"
        cp -r "$SCRIPT_DIR/.codex/skills" "$TARGET_DIR/.codex/skills"
        cp "$SCRIPT_DIR/AGENTS.md" "$TARGET_DIR/AGENTS.md"
        ;;
    claude)
        echo "Installing Claude Code support..."
        mkdir -p "$TARGET_DIR/.claude"
        rm -rf "$TARGET_DIR/.claude/skills"
        cp -r "$SCRIPT_DIR/.codex/skills" "$TARGET_DIR/.claude/skills"
        cp "$SCRIPT_DIR/AGENTS.md" "$TARGET_DIR/CLAUDE.md"
        ;;
    antigravity)
        echo "Installing Antigravity support..."
        mkdir -p "$TARGET_DIR/.antigravity"
        rm -rf "$TARGET_DIR/.antigravity/skills"
        cp -r "$SCRIPT_DIR/.codex/skills" "$TARGET_DIR/.antigravity/skills"
        cp "$SCRIPT_DIR/AGENTS.md" "$TARGET_DIR/.antigravity/rules.md"
        ;;
    *)
        echo "Unsupported tool: $TOOL"
        echo "Supported tools: codex, claude, antigravity"
        exit 1
        ;;
esac

echo
echo "Installation completed."
echo "Tool      : $TOOL"
echo "Directory : $TARGET_DIR"