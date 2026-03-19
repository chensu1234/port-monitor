# port-monitor 🖥️

> 轻量级端口监控与告警工具

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Shell](https://img.shields.io/badge/Shell-Bash-green.svg)](https://www.gnu.org/software/bash/)

一个简单实用的端口监控工具，实时监测指定端口状态，异常时发送通知。

## ✨ 特性

- 🚀 轻量级，纯 Shell 脚本
- ⚡ 支持多主机多端口监控
- 🔔 状态变化告警
- 📢 支持 Slack Webhook 通知
- 📝 详细的日志记录
- 🔧 灵活的配置

## 🏃 快速开始

### 安装

```bash
# 克隆项目
git clone https://github.com/chensu1234/port-monitor.git
cd port-monitor

# 添加执行权限
chmod +x bin/port-monitor.sh
```

### 使用

```bash
# 使用默认配置 (config/ports.conf)
./bin/port-monitor.sh

# 指定配置文件
./bin/port-monitor.sh -c /path/to/ports.conf

# 设置检测间隔 (30秒)
./bin/port-monitor.sh -i 30

# 启用 Slack 通知
./bin/port-monitor.sh -w "https://hooks.slack.com/services/xxx"
```

## ⚙️ 配置

编辑 `config/ports.conf` 文件：

```bash
# 格式: host:port

# 本地服务
localhost:22      # SSH
localhost:80      # HTTP

# 远程服务
example.com:443   # HTTPS
api.example.com:80
```

## 📋 命令行选项

| 选项 | 说明 | 默认值 |
|------|------|--------|
| -c, --config | 配置文件路径 | ./config/ports.conf |
| -i, --interval | 检测间隔(秒) | 60 |
| -t, --timeout | 连接超时(秒) | 5 |
| -w, --webhook | 告警Webhook URL | - |
| -h, --help | 显示帮助 | - |

## 📁 项目结构

```
port-monitor/
├── bin/
│   └── port-monitor.sh      # 主脚本
├── config/
│   └── ports.conf           # 端口配置
├── log/                     # 日志目录
│   └── .gitkeep
├── README.md
└── LICENSE
```

## 📝 日志

日志默认保存在 `./log/port-monitor.log`，包含：
- 启动信息
- 端口状态变化
- 错误信息

## 🔔 告警通知

支持 Slack Webhook：

```bash
./bin/port-monitor.sh -w "https://hooks.slack.com/services/xxx"
```

## 🔧 扩展

- [ ] 添加邮件通知支持
- [ ] 添加企业微信通知
- [ ] 添加 Prometheus 指标导出
- [ ] 添加 Web 界面

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 👤 作者

Chen Su

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！
