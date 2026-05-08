#!/bin/bash
# fix-github-push.sh — GitHub Push 完整修复脚本

set -e

REPO_DIR="${1:-.}"

echo "=== GitHub Push 问题修复 ==="
echo ""

# ── Step 1: 网络检测 ──
echo "Step 1: 检测 GitHub 网络连通性..."
if curl -s --connect-timeout 5 https://github.com > /dev/null 2>&1; then
    echo "✅ 网络正常"
    NETWORK_OK=true
else
    echo "❌ 网络不通，开始查找代理..."
    NETWORK_OK=false

    PROXY_FOUND=""
    # 按优先级查找代理
    # 1. 环境变量
    if [ -n "$http_proxy" ]; then
        PROXY_FOUND="$http_proxy"
        echo "📍 从环境变量找到代理: $PROXY_FOUND"
    elif [ -n "$https_proxy" ]; then
        PROXY_FOUND="$https_proxy"
        echo "📍 从环境变量找到代理: $PROXY_FOUND"
    # 2. bashrc
    elif PROXY_LINE=$(grep -E "^(export )?https?proxy=" ~/.bashrc 2>/dev/null | head -1 | sed 's/.*http_proxy=//i' | tr -d "'" | tr -d '"'); [ -n "$PROXY_LINE" ]; then
        PROXY_FOUND="$PROXY_LINE"
        echo "📍 从 ~/.bashrc 找到代理: $PROXY_FOUND"
    # 3. 端口扫描
    else
        for port in 7890 7891 1080 8118 10808; do
            if curl -s --connect-timeout 2 -x http://127.0.0.1:$port https://www.google.com > /dev/null 2>&1; then
                PROXY_FOUND="http://127.0.0.1:$port"
                echo "📍 端口扫描找到代理: $PROXY_FOUND"
                break
            fi
        done
    fi

    if [ -n "$PROXY_FOUND" ]; then
        echo "⚙️  设置 git 局部代理（仅影响 git）..."
        git config --global http.proxy "$PROXY_FOUND"
        git config --global https.proxy "$PROXY_FOUND"
        echo "✅ 代理已设置: $PROXY_FOUND"
    else
        echo "❌ 未找到可用代理"
        echo "   请启动代理软件（Clash/V2Ray/SS）后重试"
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
    echo "使用 SSH remote"
    if ssh -T git@github.com 2>&1 | grep -q "successfully\|Hi "; then
        echo "✅ SSH 认证正常"
    else
        echo "❌ SSH 认证失败"
        echo "   请检查 SSH Key 是否添加到 GitHub"
        echo "   https://github.com/settings/keys"
        exit 1
    fi
elif echo "$REMOTE_URL" | grep -q "ghp_"; then
    echo "✅ remote URL 中已包含 token"
elif gh auth status 2>/dev/null | grep -q "Logged in"; then
    echo "✅ gh 已登录"
    # 设置 credential helper 让 git 使用 gh token
    TOKEN=$(gh auth token 2>/dev/null)
    if [ -n "$TOKEN" ]; then
        git config --global credential.helper "cache --timeout 3600"
        echo "$TOKEN" | git credential-approve 2>/dev/null || true
    fi
else
    echo "⚠️  未检测到有效认证"
    echo ""
    echo "请选择认证方式:"
    echo "  1. 交互式: gh auth login"
    echo "  2. Token 登录: echo 'YOUR_TOKEN' | gh auth login --with-token"
    echo "  3. 手动设置 remote token:"
    echo "     git remote set-url origin https://ghp_TOKEN@github.com/user/repo.git"
    echo ""
    echo "获取 Token: https://github.com/settings/tokens (需要 repo 权限)"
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
    echo "❌ push 仍然失败"
    echo ""
    echo "手动检查清单:"
    echo "  1. git status — 是否有未提交的更改"
    echo "  2. git remote -v — remote URL 是否正确"
    echo "  3. git log — 确认在正确分支"
    echo "  4. git push -u origin HEAD --force — 强制推送（慎用）"
    exit 1
fi
