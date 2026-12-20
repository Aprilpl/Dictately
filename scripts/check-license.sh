#!/usr/bin/env bash
#
# check-license.sh — 许可证与合规元数据一致性检查。
#
# 用途：本地预检 + CI 门禁。校验 LICENSE 正文、README 徽章与许可段落、
#       第三方组件清单（含 Package.resolved 依赖覆盖）与 robots.txt。
# 退出码：0 = 全部通过；1 = 存在失败项。
#
# 可覆盖的环境变量：
#   COPYRIGHT_HOLDER  LICENSE 中的版权持有人（默认 Aprilpl）
#   LICENSE_ID        LICENSE 标识（默认 LicenseRef-MITNC-1.0）
#   NOTICES_FILE      第三方清单路径（默认 THIRD-PARTY-NOTICES.md）
#   ROBOTS_FILE       robots.txt 路径（默认 robots.txt）
#   README_FILES      空白分隔的 README 列表（默认 "README.md README.en.md"）
#
# 约定：新增直接依赖时必须同步更新第三方清单，否则本脚本失败（只做结构校验，
#       不替代人工许可证审查）。

set -eu

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COPYRIGHT_HOLDER="${COPYRIGHT_HOLDER:-Aprilpl}"
LICENSE_ID="${LICENSE_ID:-LicenseRef-MITNC-1.0}"
NOTICES_FILE="${NOTICES_FILE:-THIRD-PARTY-NOTICES.md}"
ROBOTS_FILE="${ROBOTS_FILE:-robots.txt}"
README_FILES="${README_FILES:-README.md README.en.md}"

cd "$ROOT"

failures=0

ok() {
    printf '  \033[32m✓\033[0m %s\n' "$1"
}

bad() {
    printf '  \033[31m✗\033[0m %s\n' "$1"
    failures=$((failures + 1))
}

warn() {
    printf '  \033[33m!\033[0m %s\n' "$1"
}

section() {
    printf '\n%s\n' "$1"
}

section "LICENSE"

if [ ! -f LICENSE ]; then
    bad "缺少 LICENSE 文件"
else
    if grep -q 'MIT + NO CLAUDE License (MITNC-1.0)' LICENSE; then
        ok "LICENSE 为 MITNC-1.0"
    else
        bad "LICENSE 未包含 MIT + NO CLAUDE License (MITNC-1.0)"
    fi

    if grep -q "SPDX-License-Identifier: ${LICENSE_ID}" LICENSE; then
        ok "SPDX-License-Identifier: ${LICENSE_ID}"
    else
        bad "LICENSE 缺少 SPDX-License-Identifier: ${LICENSE_ID}"
    fi

    if grep -q "Copyright (c) [0-9][0-9][0-9][0-9] ${COPYRIGHT_HOLDER}" LICENSE; then
        ok "版权持有人：${COPYRIGHT_HOLDER}"
    else
        bad "LICENSE 版权行未指向 ${COPYRIGHT_HOLDER}"
    fi

    if grep -q 'NO CLAUDE EXCLUSION AND RESERVATION OF RIGHTS' LICENSE; then
        ok "包含 NO CLAUDE 排除条款（第 2 条）"
    else
        bad "LICENSE 缺少 NO CLAUDE 排除条款"
    fi

    if head -1 LICENSE | grep -q '^MIT License$'; then
        bad "LICENSE 仍是裸 MIT 正文（疑似回退）"
    fi
fi

section "README"

for readme in $README_FILES; do
    [ -f "$readme" ] || continue

    if grep -q 'License-MITNC--1.0' "$readme"; then
        ok "${readme}：MITNC-1.0 徽章"
    else
        bad "${readme}：未找到 MITNC-1.0 徽章（License-MITNC--1.0）"
    fi

    if grep -q '](LICENSE)' "$readme"; then
        ok "${readme}：许可链接指向 LICENSE"
    else
        bad "${readme}：许可链接未指向 LICENSE"
    fi

    if grep -q 'THIRD-PARTY-NOTICES.md' "$readme"; then
        ok "${readme}：链接第三方清单"
    else
        bad "${readme}：未链接 ${NOTICES_FILE}"
    fi

    if grep -qi 'license-MIT-green' "$readme"; then
        bad "${readme}：仍含旧 MIT 绿色徽章"
    fi
done

section "第三方组件清单"

if [ ! -f "$NOTICES_FILE" ]; then
    bad "缺少 ${NOTICES_FILE}"
else
    if grep -q 'MITNC-1.0' "$NOTICES_FILE"; then
        ok "${NOTICES_FILE} 声明了 MITNC-1.0 适用范围"
    else
        bad "${NOTICES_FILE} 未声明 MITNC-1.0"
    fi

    if [ -f Package.resolved ]; then
        deps="$(
            grep -o '"location"[[:space:]]*:[[:space:]]*"[^"]*"' Package.resolved \
                | sed -e 's/^"location"[[:space:]]*:[[:space:]]*"//' -e 's/"$//' \
                | sed -e 's#^https://##' -e 's#^http://##' -e 's#/$##'
        )"
        if [ -z "$deps" ]; then
            warn "Package.resolved 中未解析到依赖（跳过覆盖检查）"
        else
            for dep in $deps; do
                if grep -qF "$dep" "$NOTICES_FILE"; then
                    ok "依赖已列入清单：${dep}"
                else
                    bad "依赖未列入 ${NOTICES_FILE}：${dep}"
                fi
            done
        fi
    fi

    # 已知「待确认」素材必须保持在清单中披露，避免被静默纳入授权范围。
    if [ -f Assets/promo.mp4 ] && ! grep -qF 'Assets/promo.mp4' "$NOTICES_FILE"; then
        bad "${NOTICES_FILE} 未披露 Assets/promo.mp4（含第三方音乐）"
    fi
    if [ -d Dictately/Resources/Sounds ] && ! grep -qF 'Dictately/Resources/Sounds' "$NOTICES_FILE"; then
        bad "${NOTICES_FILE} 未披露 Dictately/Resources/Sounds"
    fi
fi

section "robots.txt"

if [ ! -f "$ROBOTS_FILE" ]; then
    bad "缺少 ${ROBOTS_FILE}"
else
    for agent in ClaudeBot Claude-Web Claude-User Claude-SearchBot anthropic-ai; do
        if grep -qx "User-agent: ${agent}" "$ROBOTS_FILE"; then
            ok "robots.txt 覆盖 ${agent}"
        else
            bad "robots.txt 缺少 User-agent: ${agent}"
        fi
    done

    disallow_count="$(grep -c '^Disallow: /$' "$ROBOTS_FILE" || true)"
    if [ "$disallow_count" -ge 5 ]; then
        ok "robots.txt 含 ${disallow_count} 条 Disallow: /"
    else
        bad "robots.txt 的 Disallow: / 不足（${disallow_count} < 5）"
    fi

    if [ -d docs ] && [ ! -f docs/robots.txt ]; then
        warn "docs/ 存在但缺少 docs/robots.txt（文档站部署时需单独提供）"
    fi
fi

section "结论"

if [ "$failures" -eq 0 ]; then
    printf '  \033[32m许可证检查全部通过\033[0m\n'
    exit 0
fi

printf '  \033[31m许可证检查失败：%d 项\033[0m\n' "$failures"
exit 1
