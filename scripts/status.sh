#!/bin/bash
# Quick status check for Claude config

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Claude 配置状态${NC}"
echo "═══════════════════════════════════"
echo ""

# Skills 状态
echo -e "${GREEN}Skills:${NC}"
if [ -L "$HOME/.claude/skills" ]; then
    target=$(readlink -f "$HOME/.claude/skills")
    echo "  ✅ 已链接到仓库: $target"
    echo ""
    echo "  已安装的技能:"
    for skill in "$target"/*; do
        if [ -d "$skill" ]; then
            name=$(basename "$skill")
            if [ -L "$skill" ]; then
                echo "    🔗 $name → $(readlink -f "$skill")"
            else
                echo "    📁 $name/"
            fi
        fi
    done
else
    echo "  ⚠️  未设置符号链接"
fi
echo ""

# Git 状态
echo -e "${GREEN}Git 状态:${NC}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_ROOT="$(cd "$CONFIG_ROOT/../.." 2>/dev/null && pwd)"
cd "$PROJECT_ROOT" 2>/dev/null
if git rev-parse --git-dir > /dev/null 2>&1; then
    if [ -n "$(git status --porcelain .claude-config 2>/dev/null)" ]; then
        echo "  ⚠️  有未提交的变更"
    else
        echo "  ✅ 已同步"
    fi
else
    echo "  ⚠️  不是 Git 仓库"
fi
echo ""

# 备份状态
echo -e "${GREEN}备份:${NC}"
backup_dir="$CONFIG_ROOT/backups"
if [ -d "$backup_dir" ]; then
    count=$(ls -1 "$backup_dir"/backup_* 2>/dev/null | wc -l)
    echo "  📦 共有 $count 个备份"
    if [ $count -gt 0 ]; then
        latest=$(ls -t "$backup_dir"/backup_* 2>/dev/null | head -1)
        echo "  📅 最新: $(basename "$latest")"
    fi
fi
echo ""

echo "提示: 运行 'claude-config' 或 '$CONFIG_ROOT/scripts/manage.sh' 打开管理菜单"
