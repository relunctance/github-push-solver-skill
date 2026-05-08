---
name: github-push-solver
description: GitHub 推送问题全面解决方案 — 自动诊断认证失败、网络不通、代理配置等问题，引导使用局部代理而非全局代理
triggers:
  - git push 失败
  - GitHub 认证失败
  - Permission denied github
  - git push timeout
  - fatal: unable to access
  - authentication failed github
  - gh auth 登录
  - GitHub token
  - git push 需要代理
  - git 推送失败
category: devops
author: relunctance
created: 2026-05-08
updated: 2026-05-08
version: "1.0.0"
tags:
  - git
  - github
  - devops
  - push
  - auth
platforms:
  openclaw: true
  claude_code: true
  codex: true
  hermes: true
---

# github-push-solver

自动诊断并解决 GitHub 推送失败问题，支持认证失败、网络不通、代理配置等场景。

## 触发条件

- git push 失败
- GitHub 认证失败 / Permission denied
- fatal: unable to access 'https://github.com/'
- git push timeout
- gh auth 相关问题
- 需要使用代理访问 GitHub

## 诊断流程

```
1. 提取错误信息 → 判断问题类型
2. 根据问题类型 → 执行对应修复
3. 验证修复结果 → 确认 push 成功
```

## 问题类型速查

| 症状 | 问题类型 | 解决方案 |
|------|---------|---------|
| `authentication failed` | 认证失败 | 设置 token 或 ssh key |
| `Permission denied` | 无写入权限 | 检查 remote URL 是否正确 |
| `Connection refused` / timeout | 网络不通 | 配置代理 |
| `Could not resolve host` | DNS 失败 | 换 DNS 或配代理 |
| `gh auth login` 失败 | gh 未登录 | 引导 token 登录 |
| `Bad credentials` | token 无效 | 重新获取 token |

## 自动诊断脚本

```bash
#!/bin/bash
# diagnose-github-push.sh

set -e

TARGET_REPO="${1:-.}"
cd "$TARGET_REPO"

echo "=== GitHub Push 诊断 ==="
echo ""

# 获取 remote URL
REMOTE_URL=$(git remote get-url origin 2>/dev/null || echo "")
echo "Remote URL: $REMOTE_URL"
echo ""

# 判断 remote 类型
if echo "$REMOTE_URL" | grep -q "git@github.com"; then
    REMOTE_TYPE="ssh"
elif echo "$REMOTE_URL" | grep -q "https://github.com"; then
    REMOTE_TYPE="https"
else
    echo "❓ 无法识别的 remote 格式"
    exit 1
fi
echo "Remote 类型: $REMOTE_TYPE"
echo ""

# 尝试 push 并捕获错误
echo "尝试 push..."
ERROR_OUTPUT=$(git push origin HEAD 2>&1)
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo "✅ push 成功！"
    exit 0
fi

echo "❌ push 失败:"
echo "$ERROR_OUTPUT"
echo ""

# 诊断问题类型
if echo "$ERROR_OUTPUT" | grep -qi "authentication failed\|bad credentials\|could not authenticate\|permission denied"; then
    echo "📋 问题类型: 认证失败 (Authentication)"
    echo ""
    echo "检查步骤:"
    echo "  1. 检查 gh auth 状态: gh auth status"
    echo "  2. 检查 token 有效性: gh auth token"
    echo "  3. 检查 git credential: git config --global credential.helper"
    echo ""
    echo "修复方案:"
    echo "  - 方法 A: gh auth login (交互式)"
    echo "  - 方法 B: echo 'TOKEN' | gh auth login --with-token"
    echo "  - 方法 C: git config --global credential.helper store"
    echo "           并手动写入 token 到 ~/.git-credentials"

elif echo "$ERROR_OUTPUT" | grep -qi "connection refused\|timeout\|connection timed out\|could not resolve host\|network\|代理"; then
    echo "📋 问题类型: 网络不通 (Network)"
    echo ""
    echo "检查步骤:"
    echo "  1. 测试 GitHub 连通性: curl -s --connect-timeout 5 https://github.com"
    echo "  2. 检查代理配置: echo \$http_proxy \$https_proxy"
    echo "  3. 检查 .bashrc 中的代理: grep proxy ~/.bashrc"
    echo ""
    echo "修复方案: 见下方「局部代理配置」章节"
fi

exit 1
```

## 认证问题全面解决

### 方案 A：gh auth token 登录（推荐）

```bash
# 1. 获取 GitHub Personal Access Token
#    访问: https://github.com/settings/tokens
#    需要 repo 权限（勾选 repo）

# 2. 登录（交互式）
gh auth login

# 3. 或一行命令登录
echo 'YOUR_TOKEN_HERE' | gh auth login --with-token

# 4. 验证登录状态
gh auth status
gh auth token | head -c 10  # 显示前10字符确认
```

### 方案 B：git credential helper

```bash
# 1. 设置 credential store
git config --global credential.helper store

# 2. 手动写入 token
#    格式: https://YOUR_TOKEN@github.com
echo "https://ghp_YOURTOKEN@github.com" > ~/.git-credentials

# 3. 或一次性使用
git push https://ghp_YOURTOKEN@github.com/user/repo.git

# 4. 验证
git push origin main  # 不再需要输入密码
```

### 方案 C：GitHub SSH Key

```bash
# 1. 生成 SSH Key
ssh-keygen -t ed25519 -C "your_email@example.com"

# 2. 查看公钥
cat ~/.ssh/id_ed25519.pub

# 3. 添加到 GitHub
#    https://github.com/settings/keys → New SSH Key

# 4. 切换 remote 为 SSH
git remote set-url origin git@github.com:username/repo.git

# 5. 验证
ssh -T git@github.com
```

### 方案 D：使用 HTTPS + token 替换密码

```bash
# 1. GitHub 生成 token（需要 repo 权限）
#    https://github.com/settings/tokens

# 2. 方式一：修改 remote URL 带 token
git remote set-url origin https://ghp_TOKEN@github.com/username/repo.git
git push  # 不再需要密码

# 3. 方式二：git config 存储
git config --global user.token "ghp_YOURTOKEN"
# 然后配置 credential helper 使用它
```

## 局部代理配置（不影响其他程序）

> ⚠️ 不要在 .bashrc 中添加全局 export 代理！这会影响所有流量。

### 代理优先查找顺序

| 优先级 | 来源 | 命令 |
|--------|------|------|
| 1 | 环境变量（当前 shell） | `echo $http_proxy` |
| 2 | `~/.bashrc` 中的代理行 | `grep proxy ~/.bashrc` |
| 3 | 常见代理软件端口 | 7890 / 7891 / 1080 / 8118 / 10808 |
| 4 | Clash / V2Ray 配置文件 | `~/.config/clash/` / `~/.config/v2ray/` |

### 快速查找本地代理

```bash
# 1. 查环境变量
echo "http_proxy=$http_proxy"
echo "https_proxy=$https_proxy"

# 2. 查 bashrc 中的代理
grep -E "http_proxy|https_proxy" ~/.bashrc | grep -v "^#"

# 3. 端口扫描（常见代理端口）
for port in 7890 7891 1080 8118 10808; do
    if curl -s --connect-timeout 2 -x http://127.0.0.1:$port https://www.google.com > /dev/null 2>&1; then
        echo "✅ 找到可用代理: 127.0.0.1:$port"
    fi
done
```

### Git 单独使用代理（推荐）

```bash
# 只让 git 走代理，不影响其他程序
# 方法一：环境变量局部设置
export http_proxy=http://127.0.0.1:7890
export https_proxy=http://127.0.0.1:7890
git push
unset http_proxy https_proxy  # 用完取消

# 方法二：git config 设置（仅当前仓库）
git config --local http.proxy http://127.0.0.1:7890
git config --local https.proxy http://127.0.0.1:7890
git push
# 用完取消
git config --unset http.proxy
git config --unset https.proxy

# 方法三：git config 全局设置（仅影响 git）
git config --global http.proxy http://127.0.0.1:7890
git config --global https.proxy http://127.0.0.1:7890
git push
# 用完取消
git config --global --unset http.proxy
git config --global --unset https.proxy
```

### 完整诊断 + 自动修复脚本

```bash
#!/bin/bash
# fix-github-push.sh — 完整的诊断修复脚本

set -e
REPO_DIR="${1:-.}"

echo "=== GitHub Push 问题修复 ==="
echo ""

# ── Step 1: 网络检测 ──
echo "Step 1: 检测 GitHub 网络连通性..."
if curl -s --connect-timeout 5 https://github.com > /dev/null 2>&1; then
    echo "✅ 网络正常，跳过代理配置"
    NETWORK_OK=true
else
    echo "❌ 网络不通，开始查找代理..."
    NETWORK_OK=false

    # 查找代理
    PROXY_FOUND=""
    for port in 7890 7891 1080 8118 10808; do
        if curl -s --connect-timeout 2 -x http://127.0.0.1:$port https://www.google.com > /dev/null 2>&1; then
            PROXY_FOUND="http://127.0.0.1:$port"
            echo "✅ 找到代理: $PROXY_FOUND"
            break
        fi
    done

    if [ -n "$PROXY_FOUND" ]; then
        echo "⚠️  设置 git 局部代理（仅影响 git）..."
        git config --global http.proxy "$PROXY_FOUND"
        git config --global https.proxy "$PROXY_FOUND"
        echo "✅ 代理已设置（git 全局）"
    else
        echo "❌ 未找到可用代理"
        echo "   请启动 Clash/V2Ray 等代理软件后重试"
        echo "   或手动: git config --global http.proxy http://127.0.0.1:端口"
        exit 1
    fi
fi

# ── Step 2: 认证检测 ──
echo ""
echo "Step 2: 检测认证状态..."
cd "$REPO_DIR"
REMOTE_URL=$(git remote get-url origin 2>/dev/null || echo "")

if echo "$REMOTE_URL" | grep -q "git@github.com"; then
    echo "使用 SSH remote: $REMOTE_URL"
    if ssh -T git@github.com 2>/dev/null | grep -q "successfully"; then
        echo "✅ SSH 认证正常"
    else
        echo "❌ SSH 认证失败，请检查 SSH Key"
        exit 1
    fi
elif echo "$REMOTE_URL" | grep -q "ghp_"; then
    echo "✅ remote URL 中已包含 token"
elif gh auth status 2>/dev/null | grep -q "Logged in"; then
    echo "✅ gh 已登录"
    # 确保 gh token 可用于 git
    TOKEN=$(gh auth token 2>/dev/null)
    if [ -n "$TOKEN" ]; then
        git config --global credential.helper "cache --timeout 3600"
        echo "$TOKEN" | git credential-approve 2>/dev/null || true
    fi
else
    echo "⚠️  未检测到有效认证，引导设置..."
    echo ""
    echo "请选择认证方式:"
    echo "  1. gh auth login (交互式)"
    echo "  2. echo 'YOUR_TOKEN' | gh auth login --with-token"
    echo "  3. git remote set-url origin https://ghp_TOKEN@github.com/..."
    exit 1
fi

# ── Step 3: 尝试 Push ──
echo ""
echo "Step 3: 尝试 push..."
if git push origin HEAD 2>&1; then
    echo ""
    echo "✅✅✅ push 成功！"
    exit 0
else
    echo "❌ push 仍然失败，请检查上面输出"
    exit 1
fi
```

## gh auth 常见问题

| 问题 | 原因 | 解决 |
|------|------|------|
| `gh auth login` 需要交互式输入 | 非交互环境 | 用 `--with-token` 方式 |
| `gh auth status` 显示未登录 | token 未保存 | `gh auth login` 重新登录 |
| `gh auth token` 返回空 | token 失效 | 重新生成 token 并登录 |
| `Bad credentials` | token 无效或权限不足 | 确认 token 有 repo 权限 |
| `gh not found` | gh 未安装 | `apt install gh` 或下载安装 |

```bash
# gh 完整登录流程（无交互）
# 1. 获取 token: https://github.com/settings/tokens (需要 repo 权限)
# 2. 登录
echo 'ghp_xxxxxxxxxxxxxxxxxxxx' | gh auth login --with-token
# 3. 验证
gh auth status
# 4. 设置 git credential helper 使用 gh token
git config --global credential.helper /usr/lib/git-core/git-credential-github
#    或手动
git config --global credential.helper store
```

## 完整的 git push 检查清单

```bash
# 1. 网络 → github.com 是否可达
curl -s --connect-timeout 5 https://github.com > /dev/null && echo "✅" || echo "❌"

# 2. 认证 → gh auth 状态
gh auth status 2>&1 | head -3

# 3. remote URL 是否正确
git remote -v

# 4. 当前分支
git branch -v

# 5. 是否有未提交的更改（可能需要 commit）
git status --short

# 6. 尝试 push
git push -u origin HEAD --force  # 最后手段：强制推送
```

## 踩坑

| 坑 | 原因 | 解决 |
|------|------|------|
| 全局代理导致国内服务变慢 | .bashrc export 了代理 | 用 git config --local 替代 |
| token 泄露在 remote URL 中 | `git remote set-url` 含明文 token | 改用 gh auth 或 credential helper |
| SSH key 没添加到 ssh-agent | key 被锁定 | `ssh-add ~/.ssh/id_ed25519` |
| gh 和 git 认证不一致 | gh 登录了但 git 没权限 | `git config --global credential.helper store` |
| 代理端口不是默认 | 代理软件改了端口 | 端口扫描或查看代理软件设置 |
| `gh auth login` 交互卡住 | 非 TTY 环境 | 用 `--with-token` 非交互方式 |

## 安装

```bash
# Hermes
mkdir -p ~/.hermes/skills/github-push-solver
cp SKILL.md ~/.hermes/skills/github-push-solver/

# Claude Code
mkdir -p ~/claude/skills/github-push-solver
cp SKILL.md ~/claude/skills/github-push-solver/

# Codex
mkdir -p ~/.codex/skills/github-push-solver
cp SKILL.md ~/.codex/skills/github-push-solver/

# OpenClaw
clawhub install github-push-solver
```
