#!/bin/bash
# Claude Configuration Install Script
# 用于安装/链接配置文件

set -e

# 配置路径
CLAude_HOME="$HOME/.claude"
CONFIG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$CONFIG_ROOT/backups"

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 创建必要的目录
create_directories() {
    log_info "创建必要的目录..."
    mkdir -p "$CONFIG_ROOT"/{skills,mcp,subagents,backups}
    mkdir -p "$CLAude_HOME"/{skills,agents}
}

# 备份现有配置
backup_existing() {
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_path="$BACKUP_DIR/pre_install_$timestamp"

    log_info "备份现有配置到: $backup_path"

    # 备份 skills
    if [ -d "$CLAude_HOME/skills" ] && [ ! -L "$CLAude_HOME/skills" ]; then
        cp -r "$CLAude_HOME/skills" "$backup_path/skills" 2>/dev/null || true
    fi

    # 备份 settings.json
    if [ -f "$CLAude_HOME/settings.json" ]; then
        cp "$CLAude_HOME/settings.json" "$backup_path/settings.json" 2>/dev/null || true
    fi

    # 备份 agents
    if [ -d "$CLAude_HOME/agents" ]; then
        cp -r "$CLAude_HOME/agents" "$backup_path/agents" 2>/dev/null || true
    fi

    log_info "备份完成"
}

# 设置 skills 链接
setup_skills() {
    log_info "设置 Skills..."

    # 如果已存在符号链接，先删除
    if [ -L "$CLAude_HOME/skills" ]; then
        rm "$CLAude_HOME/skills"
    fi

    # 如果是真实目录且不为空，先移动到仓库
    if [ -d "$CLAude_HOME/skills" ] && [ ! -L "$CLAude_HOME/skills" ]; then
        if [ "$(ls -A $CLAude_HOME/skills 2>/dev/null)" ]; then
            log_warn "发现现有 skills，复制到仓库..."
            cp -r "$CLAude_HOME/skills"/* "$CONFIG_ROOT/skills/" 2>/dev/null || true
        fi
        rm -rf "$CLAude_HOME/skills"
    fi

    # 创建符号链接
    ln -s "$CONFIG_ROOT/skills" "$CLAude_HOME/skills"
    log_info "Skills 已链接到: $CONFIG_ROOT/skills"
}

# 复制关键配置
copy_configs() {
    log_info "复制配置文件..."

    # 复制 settings.json 中的 MCP 配置
    if [ -f "$CLAude_HOME/settings.json" ]; then
        # 提取 mcpServers 部分
        python3 -c "
import json
import sys

try:
    with open('$CLAude_HOME/settings.json', 'r') as f:
        data = json.load(f)

    if 'mcpServers' in data:
        mcp_config = {'mcpServers': data['mcpServers']}
        with open('$CONFIG_ROOT/mcp/servers.json', 'w') as f:
            json.dump(mcp_config, f, indent=2)
        print('MCP 配置已保存')
except Exception as e:
    print(f'警告: 无法提取 MCP 配置: {e}', file=sys.stderr)
" 2>/dev/null || log_warn "无法提取 MCP 配置"
    fi
}

# 创建 .gitignore
create_gitignore() {
    log_info "创建 .gitignore..."

    cat > "$CONFIG_ROOT/.gitignore" << 'EOF'
# 备份文件
backups/

# 临时文件
*.tmp
*.bak
*.swp

# 敏感信息（如果有 API key，需要手动过滤）
settings.json.local
settings.json.*.local
EOF
}

# 显示状态
show_status() {
    echo ""
    log_info "安装完成！"
    echo ""
    echo "配置目录: $CONFIG_ROOT"
    echo ""
    echo "符号链接:"
    ls -la "$CLAude_HOME/skills" 2>/dev/null && echo "" || true
    echo "后续步骤:"
    echo "  1. 提交到 Git: cd $CONFIG_ROOT/../.. && git add .claude-config"
    echo "  2. 日常备份: ./scripts/backup.sh"
    echo "  3. 同步配置: ./scripts/sync.sh"
}

# 主流程
main() {
    echo "======================================"
    echo "  Claude 配置管理 - 安装脚本"
    echo "======================================"
    echo ""

    create_directories
    backup_existing
    setup_skills
    copy_configs
    create_gitignore
    show_status
}

main "$@"
