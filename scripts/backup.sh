#!/bin/bash
# Claude Configuration Backup Script
# 备份当前 Claude 配置到仓库

set -e

CLAude_HOME="$HOME/.claude"
CONFIG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_PATH="$CONFIG_ROOT/backups/backup_$TIMESTAMP"

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[BACKUP]${NC} $1"
}

log_info "开始备份配置..."
log_info "备份路径: $BACKUP_PATH"

# 创建备份目录
mkdir -p "$BACKUP_PATH"

# 1. 备份 Skills（复制到仓库）
log_info "备份 Skills..."
if [ -e "$CLAude_HOME/skills" ]; then
    if [ -L "$CLAude_HOME/skills" ]; then
        # 如果是符号链接，说明已经在仓库中，跳过
        log_info "Skills 已通过符号链接管理，跳过复制"
    else
        # 复制到仓库
        mkdir -p "$CONFIG_ROOT/skills"
        cp -r "$CLAude_HOME/skills"/* "$CONFIG_ROOT/skills/" 2>/dev/null || true
        cp -r "$CLAude_HOME/skills"/.* "$CONFIG_ROOT/skills/" 2>/dev/null || true
    fi
    # 同时备份到备份目录
    cp -r "$CLAude_HOME/skills" "$BACKUP_PATH/skills" 2>/dev/null || true
fi

# 2. 备份 MCP 配置
log_info "备份 MCP 配置..."
if [ -f "$CLAude_HOME/settings.json" ]; then
    mkdir -p "$CONFIG_ROOT/mcp"
    # 提取 MCP 配置
    python3 -c "
import json
import sys

try:
    with open('$CLAude_HOME/settings.json', 'r') as f:
        data = json.load(f)

    mcp_config = {}

    if 'mcpServers' in data:
        mcp_config['mcpServers'] = data['mcpServers']

    if 'mcp' in data:
        mcp_config['mcp'] = data['mcp']

    with open('$CONFIG_ROOT/mcp/servers.json', 'w') as f:
        json.dump(mcp_config, f, indent=2)

    with open('$BACKUP_PATH/settings.json', 'w') as f:
        json.dump(data, f, indent=2)

    print('MCP 配置已备份')
except Exception as e:
    print(f'警告: {e}', file=sys.stderr)
    sys.exit(1)
" 2>/dev/null || log_info "MCP 配置备份跳过"
fi

# 3. 备份 Subagents/Agents
log_info "备份 Agents..."
if [ -d "$CLAude_HOME/agents" ]; then
    mkdir -p "$CONFIG_ROOT/subagents"
    cp -r "$CLAude_HOME/agents"/* "$CONFIG_ROOT/subagents/" 2>/dev/null || true
    cp -r "$CLAude_HOME/agents" "$BACKUP_PATH/agents" 2>/dev/null || true
fi

# 4. 备份其他重要配置
for config_file in "settings.json" "keybindings.json" "settings.local.json"; do
    if [ -f "$CLAude_HOME/$config_file" ]; then
        cp "$CLAude_HOME/$config_file" "$BACKUP_PATH/$config_file" 2>/dev/null || true
    fi
done

# 5. 创建备份清单
cat > "$BACKUP_PATH/manifest.txt" << EOF
备份时间: $(date)
备份路径: $BACKUP_PATH
Claude 配置目录: $CLAude_HOME

备份内容:
$(ls -la "$BACKUP_PATH")
EOF

# 清理旧备份（保留最近 10 个）
log_info "清理旧备份（保留最近 10 个）..."
cd "$CONFIG_ROOT/backups"
ls -t | tail -n +11 | xargs -r rm -rf

log_info "备份完成！"
echo ""
echo "备份位置: $BACKUP_PATH"
echo ""
echo "下一步:"
echo "  cd $CONFIG_ROOT/../.."
echo "  git add .claude-config"
echo "  git commit -m 'backup: Claude 配置备份 $TIMESTAMP'"
