#!/bin/bash
# Claude Configuration Sync Script
# 同步配置到 Git 仓库

set -e

CONFIG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEEPLEARNING_ROOT="$(cd "$CONFIG_ROOT/../.." && pwd)"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[SYNC]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[SYNC]${NC} $1"
}

# 先执行备份
log_info "执行配置备份..."
bash "$CONFIG_ROOT/scripts/backup.sh"

echo ""

# 检查 Git 状态
log_info "检查 Git 状态..."
cd "$DEEPLEARNING_ROOT"

if [ -n "$(git status --porcelain .claude-config 2>/dev/null)" ]; then
    log_info "发现配置变更，准备提交..."

    # 显示变更
    git status .claude-config

    echo ""
    read -p "是否提交这些变更? (y/N) " -n 1 -r
    echo ""

    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # 添加变更
        git add .claude-config/

        # 获取变更描述
        echo ""
        read -p "请输入提交描述 (默认: 更新 Claude 配置): " commit_msg
        commit_msg=${commit_msg:-"更新 Claude 配置"}

        # 提交
        git commit -m "$commit_msg"

        log_info "配置已提交到本地仓库"
        echo ""
        read -p "是否推送到远程? (y/N) " -n 1 -r
        echo ""

        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git push
            log_info "配置已推送到远程仓库"
        fi
    else
        log_warn "已取消提交"
    fi
else
    log_info "没有配置变更，无需同步"
fi

echo ""
log_info "同步完成！"
