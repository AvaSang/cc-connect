# 原版 CC-Connect · Linux x86-64

这是 `main` 在 `1d319c82` 的独立部署包，完整源码提交为 `1d319c82e8cbeb405671de516dd16ae305017f20`。只把这个目录交给新机器上的 Codex 即可。二进制包含 Web 前端，采用 Go 1.26.12、`linux/amd64`、`GOAMD64=v1`、`CGO_ENABLED=0` 和 `goolm` 构建。运行不需要 Go 或 Node.js，使用 Codex 需要本机已安装并登录 Codex CLI。

此版本支持普通飞书对话和 `/list`，不含 `/pc`、跨目录浏览、手机接管，以及开发分支中的列表只读修复。需要这些功能时请使用 `feat/feishu-codex-desktop` 源码分支并重新构建。这个目录仅供部署，勿合入主分支或功能 PR。

## 给 Codex 的安装指令

> 请阅读当前目录的 README.md。检查系统架构、Codex CLI 和现有安装，核验 SHA256SUMS，检查并运行 bash install.sh。保留已有的配置、二进制和服务。将新模板的 work_dir 改为我指定的项目绝对路径，保持 suggest 模式。让我在本机填写 App ID、App Secret 和该应用下的用户 Open ID，不要读取或输出密钥。填写后用 doctor 离线检查。未经我确认，不启动机器人，不修改 Codex 配置。

## 手动安装

在本目录执行以下命令。脚本只安装到当前用户目录，不需要 sudo。它会拒绝覆盖不同的程序或失效的软链接，并保留已有配置。校验清单用于检测文件损坏，请先确认包来源可信。

```bash
bash install.sh
```

编辑 `~/.cc-connect/config.toml`，填写项目绝对路径、飞书 App ID、App Secret 和本人 Open ID。新配置默认使用只读模式，`allow_from` 限定为本人。新应用需重新获取 Open ID。请勿把登录文件、真实配置或会话目录放进 Git。

## 飞书机器人向导

如果当前 shell 配置了 HTTP/HTTPS 代理，代理可能会对 `accounts.feishu.cn` 返回 403。新建或绑定时可对飞书命令显式绕过代理。

原版二进制内置飞书配置命令。使用 `new` 通过二维码向导新建机器人，使用 `bind` 绑定已有应用，使用 `setup` 自动选择新建或绑定流程。命令会更新指定配置中的飞书平台设置。

```bash
# 强制新建飞书机器人，显示二维码并写入配置
env -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u http_proxy -u https_proxy -u all_proxy \
  "$HOME/.local/bin/cc-connect" --config "$HOME/.cc-connect/config.toml" feishu new

# 自动选择新建或绑定流程
"$HOME/.local/bin/cc-connect" --config "$HOME/.cc-connect/config.toml" feishu setup

# 绑定已有 app_id 和 app_secret
"$HOME/.local/bin/cc-connect" --config "$HOME/.cc-connect/config.toml" \
  feishu bind --app "APP_ID:APP_SECRET"

# setup 也支持直接绑定已有应用
"$HOME/.local/bin/cc-connect" --config "$HOME/.cc-connect/config.toml" \
  feishu setup --app "APP_ID:APP_SECRET"
```

`feishu new`、`feishu setup` 和 `feishu bind` 均属于本版本原生功能，不需要重新编译。

```bash
"$HOME/.local/bin/cc-connect" doctor --config "$HOME/.cc-connect/config.toml"
```

离线检查若返回状态码 2，表示尚需在线核实身份、权限、连接等信息。状态码 1 表示本地前置条件检查未通过。

确认目标机器和应用后，在前台启动。若旧电脑还在使用同一机器人，请先决定由哪台机器接收消息，避免两台机器同时连接同一应用。

```bash
"$HOME/.local/bin/cc-connect" --config "$HOME/.cc-connect/config.toml"
```

## 只有 main 的克隆

在仓库根目录执行以下命令，可以单独取出部署包，保留当前检出的分支。目标目录需尚不存在。

```bash
git fetch --no-tags origin refs/heads/deploy/main-linux-amd64
mkdir ../cc-connect-original && git archive FETCH_HEAD:deploy/linux-amd64 | tar -x -C ../cc-connect-original
```

然后将上面的安装指令和 `../cc-connect-original` 目录交给 Codex。若新机器是 ARM、macOS 或 Windows，请使用相应平台的程序或从源码编译。
