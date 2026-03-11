# Claude Kit

Claude Code 配置管理工具 - 统一管理 Skills、MCP、Subagents 等配置。

## 功能特性

- 🔗 **符号链接管理** - 将配置链接到 Git 仓库
- 💾 **自动备份** - 支持按时间戳备份配置
- 🔄 **Git 同步** - 一键同步配置到远程仓库
- 🛠️ **交互式管理** - 友好的命令行管理工具

## 快速开始

### 安装

```bash
git clone https://github.com/cosmos180/claude-kit.git
cd claude-kit/scripts
bash install.sh
```

### 日常使用

```bash
# 交互式菜单
claude-config

# 命令行
claude-config backup    # 备份配置
claude-config sync      # 同步到 Git
claude-config restore   # 恢复配置
claude-config list      # 查看备份列表
```

## 目录结构

```
claude-kit/
├── skills/          # Skills 配置
├── mcp/             # MCP 服务器配置
├── subagents/       # Subagents 配置
├── backups/         # 自动备份
├── scripts/         # 管理脚本
│   ├── install.sh   # 安装/链接
│   ├── backup.sh    # 备份
│   ├── sync.sh      # 同步到 Git
│   ├── restore.sh   # 恢复
│   ├── manage.sh    # 交互式菜单
│   └── status.sh    # 状态检查
└── README.md
```

## 换新电脑

1. 克隆仓库：
```bash
git clone https://github.com/cosmos180/claude-kit.git
cd claude-kit/scripts
```

2. 运行安装：
```bash
bash install.sh
```

3. 恢复配置（可选）：
```bash
bash restore.sh [backup_name]
```

## License

MIT
