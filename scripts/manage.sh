#!/bin/bash
# Claude Configuration Management - Main Menu
# 配置管理主菜单

set -e

CONFIG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$CONFIG_ROOT/scripts"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

print_header() {
    clear
    echo -e "${CYAN}╔══════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   Claude 配置管理工具               ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════╝${NC}"
    echo ""
}

print_menu() {
    echo -e "${GREEN}常用操作:${NC}"
    echo "  1) 备份当前配置"
    echo "  2) 同步到 Git 仓库"
    echo "  3) 查看备份列表"
    echo "  4) 恢复配置"
    echo ""
    echo -e "${BLUE}配置管理:${NC}"
    echo "  5) 查看 Skills 列表"
    echo "  6) 查看当前配置状态"
    echo "  7) 初始化/重装配置"
    echo ""
    echo -e "${YELLOW}其他:${NC}"
    echo "  8) 查看帮助"
    echo "  0) 退出"
    echo ""
}

backup_config() {
    echo -e "${GREEN}→ 执行配置备份...${NC}"
    bash "$SCRIPTS_DIR/backup.sh"
}

sync_config() {
    echo -e "${GREEN}→ 同步到 Git 仓库...${NC}"
    bash "$SCRIPTS_DIR/sync.sh"
}

list_backups() {
    echo -e "${GREEN}→ 备份列表:${NC}"
    echo ""
    bash "$SCRIPTS_DIR/restore.sh" --list
}

restore_config() {
    echo -e "${GREEN}→ 恢复配置${NC}"
    echo ""
    bash "$SCRIPTS_DIR/restore.sh"
}

show_skills() {
    echo -e "${GREEN}→ Skills 列表:${NC}"
    echo ""

    local skills_dir="$HOME/.claude/skills"
    if [ -L "$skills_dir" ]; then
        echo "Skills 通过符号链接管理:"
        echo "  $skills_dir -> $(readlink -f $skills_dir)"
        echo ""
    fi

    if [ -d "$skills_dir" ]; then
        echo "已安装的 Skills:"
        ls -1 "$skills_dir" 2>/dev/null | while read skill; do
            local skill_path="$skills_dir/$skill"
            if [ -L "$skill_path" ]; then
                echo "  🔗 $skill -> $(readlink -f $skill_path)"
            elif [ -d "$skill_path" ]; then
                echo "  📁 $skill/"
            fi
        done
    else
        echo "Skills 目录不存在"
    fi
}

show_status() {
    echo -e "${GREEN}→ 配置状态:${NC}"
    echo ""

    echo "配置目录: $CONFIG_ROOT"
    echo ""

    # 检查符号链接
    echo "符号链接状态:"
    if [ -L "$HOME/.claude/skills" ]; then
        local target=$(readlink -f "$HOME/.claude/skills")
        if [[ "$target" == "$CONFIG_ROOT/skills" ]]; then
            echo "  ✅ Skills 正确链接到仓库"
        else
            echo "  ⚠️  Skills 链接到其他位置: $target"
        fi
    else
        echo "  ❌ Skills 未设置符号链接"
    fi
    echo ""

    # Git 状态
    echo "Git 状态:"
    cd "$(cd "$CONFIG_ROOT/../.." 2>/dev/null && pwd)"
    if git rev-parse --git-dir > /dev/null 2>&1; then
        if [ -n "$(git status --porcelain .claude-config 2>/dev/null)" ]; then
            echo "  ⚠️  有未提交的变更"
            git status --short .claude-config | sed 's/^/     /'
        else
            echo "  ✅ 配置已同步到仓库"
        fi
    else
        echo "  ⚠️  不是 Git 仓库"
    fi
    echo ""

    # 备份状态
    echo "备份状态:"
    local backup_count=$(ls -1 "$CONFIG_ROOT/backups/backup_"* 2>/dev/null | wc -l)
    echo "  📦 共有 $backup_count 个备份"
    if [ $backup_count -gt 0 ]; then
        local latest=$(ls -t "$CONFIG_ROOT/backups/backup_"* 2>/dev/null | head -1)
        local latest_name=$(basename "$latest")
        echo "  📅 最新: $latest_name"
    fi
}

init_config() {
    echo -e "${GREEN}→ 初始化配置${NC}"
    echo ""
    echo -e "${YELLOW}警告: 这将重新设置配置链接${NC}"
    read -p "继续? (y/N) " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        bash "$SCRIPTS_DIR/install.sh"
    else
        echo "已取消"
    fi
}

show_help() {
    cat << 'EOF'
Claude 配置管理工具 - 帮助
═════════════════════════════════

快速开始:

  首次使用:
    选择 "7) 初始化配置" 设置符号链接

  日常使用:
    1) 修改配置后选择 "2) 同步到 Git"
    2) 定期选择 "1) 备份当前配置"

  换新电脑:
    1. 克隆 DeepLearning 仓库
    2. 运行此工具选择 "7) 初始化配置"
    3. 选择 "4) 恢复配置" 选择最新备份

命令行直接使用:

  ~/.claude-config/scripts/backup.sh      # 备份
  ~/.claude-config/scripts/sync.sh        # 同步
  ~/.claude-config/scripts/restore.sh     # 恢复
  ~/.claude-config/scripts/install.sh     # 安装

配置目录结构:

  .claude-config/
  ├── skills/        # 技能配置（通过符号链接）
  ├── mcp/          # MCP 服务器配置
  ├── subagents/    # 子代理配置
  ├── backups/      # 自动备份（按日期）
  └── scripts/      # 管理脚本
EOF
}

# 主循环
main() {
    while true; do
        print_header
        print_menu

        read -p "请选择操作 [0-8]: " choice
        echo ""

        case $choice in
            1) backup_config ;;
            2) sync_config ;;
            3) list_backups ;;
            4) restore_config ;;
            5) show_skills ;;
            6) show_status ;;
            7) init_config ;;
            8) show_help ;;
            0) echo "退出"; exit 0 ;;
            *) echo -e "${RED}无效选择${NC}" ;;
        esac

        echo ""
        read -p "按 Enter 继续..." dummy
    done
}

main
