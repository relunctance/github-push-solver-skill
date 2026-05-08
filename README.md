# github-push-solver

<div align="center">

![github-push-solver](assets/banner.svg)

</div>

<p align="center">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![OpenClaw](https://img.shields.io/badge/OpenClaw-Supported-blueviolet)](https://github.com/openclaw)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-Compatible-green)](https://claude.ai)
[![Codex](https://img.shields.io/badge/Codex-Compatible-orange)](https://github.com)
[![Hermes](https://img.shields.io/badge/Hermes-Agent-blue)](https://github.com)

</p>

<div align="center">

# github-push-solver

GitHub 推送问题全面解决方案 — 自动诊断认证失败、网络不通、代理配置等问题

</div>

---

## 核心特性

| 特性 | 说明 |
|------|------|
| 🔍 **自动诊断** | 识别认证失败 / 网络不通 / 代理问题 |
| 🔑 **认证全覆盖** | gh auth / token / SSH / credential helper |
| 🌐 **局部代理** | 引导使用 git 局部代理，不影响全局 |
| ⚡ **一键修复** | 完整诊断修复脚本，开箱即用 |

---

## 快速开始

```bash
# 诊断当前仓库问题
./scripts/diagnose.sh

# 自动修复（网络 + 认证）
./scripts/fix-github-push.sh /path/to/repo

# 或手动：测试网络连通性
curl -s --connect-timeout 5 https://github.com
```

---

## 支持的问题场景

| 场景 | 触发关键词 |
|------|-----------|
| 认证失败 | `authentication failed`, `Permission denied` |
| 网络不通 | `timeout`, `Connection refused`, `Could not resolve host` |
| gh 问题 | `gh auth login`, `gh not found`, `Bad credentials` |
| 代理配置 | `proxy`, `git push 需要代理` |

---

## 平台支持

| 平台 | 状态 | 安装方式 |
|------|------|---------|
| OpenClaw | ✅ 支持 | `clawhub install github-push-solver` |
| Claude Code | ✅ 支持 | 复制 SKILL.md 到 `~/claude/skills/github-push-solver/` |
| Codex | ✅ 支持 | 复制 SKILL.md 到 `~/.codex/skills/github-push-solver/` |
| Hermes | ✅ 支持 | 复制 SKILL.md 到 `~/.hermes/skills/github-push-solver/` |

---

## 详见

完整的 SKILL.md 定义、诊断脚本和踩坑记录请查阅 [SKILL.md](SKILL.md)。

---

<div align="center">

MIT License © [relunctance](https://github.com/relunctance)

</div>
