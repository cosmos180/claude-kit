#!/bin/bash
# Claude Configuration Restore Script
# 从备份恢复配置

set -e

CLAude_HOME="$HOME/.claude"
CONFIG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$CONFIG_ROOT/backups"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[RESTORE]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[RESTORE]${NC} $1"
}

log_error() {
    echo -e "${RED}[RESTORE]${NC} $1"
}

# 列出可用备份
list_backups() {
    echo "可用的备份:"
    echo ""

    if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A $BACKUP_DIR 2>/dev/null)" ]; then
        log_warn "没有找到备份"
        return 1
    fi

    local index=1
    for backup in "$BACKUP_DIR"/backup_*; do
        if [ -d "$backup" ]; then
            local basename=$(basename "$backup")
            local timestamp=${basename#backup_}
            local date=$(echo $timestamp | sed 's/\(.*\)_\(.*\)/\1 \2/')
            echo "  [$index] $basename"
            echo "      时间: $date"
            if [ -f "$backup/manifest.txt" ]; then
                grep -A 5 "备份内容:" "$backup/manifest.txt" | tail -5 | sed 's/^/      /'
            fi
            echo ""
            index=$((index + 1))
        fi
    done
}

# 恢复指定备份
restore_backup() {
    local backup_name=$1
    local backup_path="$BACKUP_DIR/$backup_name"

    if [ ! -d "$backup_path" ]; then
        log_error "备份不存在: $backup_name"
        return 1
    fi

    log_info "恢复备份: $backup_name"
    log_warn "这将覆盖当前配置！"

    read -p "确认恢复? (y/N) " -n 1 -r
    echo ""

    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_warn "已取消恢复"
        return 0
    fi

    # 先备份当前状态
    local current_backup="$BACKUP_DIR/pre_restore_$(date +%Y%m%d_%H%M%S)"
    log_info "先备份当前状态到: $current_backup"
    mkdir -p "$current_backup"

    if [ -e "$CLAude_HOME/skills" ]; then
        cp -r "$CLAude_HOME/skills" "$current_backup/" 2>/dev/null || true
    fi
    if [ -f "$CLAude_HOME/settings.json" ]; then
        cp "$CLAude_HOME/settings.json" "$current_backup/" 2>/dev/null || true
    fi

    # 恢复 Skills
    if [ -d "$backup_path/skills" ]; then
        log_info "恢复 Skills..."

        # 删除现有的链接或目录
        if [ -L "$CLAude_HOME/skills" ]; then
            rm "$CLAude_HOME/skills"
        elif [ -d "$CLAude_HOME/skills" ]; then
            rm -rf "$CLAude_HOME/skills"
        fi

        # 如果仓库中有 skills，恢复符号链接
        if [ -d "$CONFIG_ROOT/skills" ]; then
            ln -s "$CONFIG_ROOT/skills" "$CLAude_HOME/skills"
        else
            # 否则复制备份
            cp -r "$backup_path/skills" "$CLAude_HOME/"
        fi
    fi

    # 恢复 Settings
    if [ -f "$backup_path/settings.json" ]; then
        log_info "恢复 Settings..."
        cp "$backup_path/settings.json" "$CLAude_HOME/settings.json"
    fi

    # 恢复 Agents
    if [ -d "$backup_path/agents" ]; then
        log_info "恢复 Agents..."
        mkdir -p "$CLAude_HOME/agents"
        cp -r "$backup_path/agents"/* "$CLAude_HOME/agents/" 2>/dev/null || true
    fi

    log_info "恢复完成！"
    log_info "当前状态已备份到: $current_backup"
}

# 主流程
main() {
    if [ "$1" = "--list" ] || [ "$1" = "-l" ]; then
        list_backups
        return 0
    fi

    echo "======================================"
    echo "  Claude 配置管理 - 恢复脚本"
    echo "======================================"
    echo ""

    if [ -n "$1" ]; then
        restore_backup "$1"
    else
        list_backups
        echo ""
        read -p "请输入要恢复的备份名称 (如 backup_20260311_123456): " backup_name
        echo ""
        restore_backup "$backup_name"
    fi
}

main "$@"
