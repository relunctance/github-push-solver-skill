#!/bin/bash
# diagnose-github-push.sh — GitHub Push 问题诊断脚本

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
    echo "Remote 类型: SSH"
elif echo "$REMOTE_URL" | grep -q "https://github.com"; then
    REMOTE_TYPE="https"
    echo "Remote 类型: HTTPS"
    # 检查是否含 token
    if echo "$REMOTE_URL" | grep -q "ghp_"; then
        echo "⚠️  Warning: remote URL 中包含 token，可能有安全风险"
    fi
else
    echo "❓ 无法识别的 remote 格式"
fi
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
    echo "  1. gh auth 状态: gh auth status"
    echo "  2. token 有效性: gh auth token | head -c 10"
    echo "  3. credential helper: git config --global credential.helper"
    echo ""
    echo "修复方案:"
    echo "  A. gh auth login (交互式)"
    echo "  B. echo 'TOKEN' | gh auth login --with-token"
    echo "  C. git config --global credential.helper store"

elif echo "$ERROR_OUTPUT" | grep -qi "connection refused\|timeout\|connection timed out\|could not resolve host"; then
    echo "📋 问题类型: 网络不通 (Network)"
    echo ""
    echo "检查步骤:"
    echo "  1. GitHub 连通性: curl -s --connect-timeout 5 https://github.com"
    echo "  2. 代理配置: echo \$http_proxy \$https_proxy"
    echo "  3. bashrc 代理: grep proxy ~/.bashrc"
    echo ""
    echo "修复方案: 见 SKILL.md 中「局部代理配置」章节"

elif echo "$ERROR_OUTPUT" | grep -qi "ssh"; then
    echo "📋 问题类型: SSH 认证问题"
    echo ""
    echo "检查步骤:"
    echo "  1. SSH key 是否存在: ls ~/.ssh/"
    echo "  2. SSH key 是否添加到 GitHub: https://github.com/settings/keys"
    echo "  3. SSH 测试: ssh -T git@github.com"
    echo ""
    echo "修复方案:"
    echo "  A. 生成新 SSH key: ssh-keygen -t ed25519 -C 'email'"
    echo "  B. 添加到 GitHub"
    echo "  C. 测试: ssh -T git@github.com"

else
    echo "📋 问题类型: 未知"
    echo ""
    echo "请手动检查:"
    echo "  1. git status — 是否有未提交的更改"
    echo "  2. git remote -v — remote 是否正确"
    echo "  3. git branch -v — 当前分支"
fi

exit 1
