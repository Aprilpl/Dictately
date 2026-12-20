# Third-Party Notices / 第三方组件与素材说明

Dictately 的**原创源代码与文档**以 [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE) 授权
（Copyright © 2026 Aprilpl）。下列第三方组件、依赖、运行时与素材**不属于**该授权范围，
各自保留原始许可证；本文件随源码与二进制分发一并提供。

> 本文件不构成法律意见。许可证以各上游项目原文为准；如需正式法律意见请咨询专业律师。

## 1. 直接依赖（源码仓库）

| 组件 | 版本 | 许可证 | 用途 | 许可证原文 |
| --- | --- | --- | --- | --- |
| [GRDB.swift](https://github.com/groue/GRDB.swift) | 6.29.3 | MIT | SQLite 数据库访问 | https://github.com/groue/GRDB.swift/blob/master/LICENSE |
| [Sparkle](https://github.com/sparkle-project/Sparkle) | 2.10.0 | MIT（多作者） | 应用内自动更新 | https://github.com/sparkle-project/Sparkle/blob/2.x/LICENSE |
| [Phosphor Icons](https://phosphoricons.com)（Phosphor / Phosphor-Bold 字体） | 随字体文件 | MIT | 界面图标字形 | [`Dictately/Resources/Fonts/Phosphor/LICENSE.txt`](Dictately/Resources/Fonts/Phosphor/LICENSE.txt) |

两个 SwiftPM 依赖均以源码/二进制 artifact 形式在构建时获取，不复制进本仓库；
其许可证文本随依赖源码或框架资源一同分发。

## 2. 构建期嵌入与运行期下载

| 组件 | 版本 | 许可证 | 说明 |
| --- | --- | --- | --- |
| [python-build-standalone](https://github.com/astral-sh/python-build-standalone)（CPython） | 3.13.16 | PSF License 2.0 及其捆绑依赖许可证 | 仅由 `scripts/build.sh` 在打包时下载并嵌入 `.app`；仓库不含该运行时。嵌入后的许可证原文位于 `Contents/Resources/Runtime/python/lib/python3.13/LICENSE.txt`。 |
| [MLX](https://github.com/ml-explore/mlx) / [mlx-audio](https://github.com/Blaizzy/mlx-audio) | 安装时解析 | 各自上游许可证（MIT / Apache-2.0 等） | 首次使用本地转写时由用户确认后安装到本机数据目录，不随仓库或安装包分发。 |
| Qwen3-ASR / Whisper / BELLE Whisper 等本地模型 | 用户选择 | 各自模型仓库许可证（Apache-2.0 / MIT 等） | 由用户在 App 内下载到本机数据目录，不随仓库或安装包分发。 |

## 3. 仓库内素材

以下文件随仓库分发，但不属于 MITNC-1.0 授权范围；其分发权利已由项目所有者确认（2026-12-20），第三方素材仍受原始权利人条款约束。

| 路径 | 权利状态 | 说明 |
| --- | --- | --- |
| `Assets/icon.png`、`Assets/promo-cover.png`、`Assets/ui-*.png` | 项目作者原创 | App 图标、宣传封面与界面截图。 |
| `Dictately/Resources/AppIcon.icns`、`MenuBarIcon*.png` | 项目作者原创 | 由上述图标素材派生。 |
| `Assets/promo.mp4` | 已获授权（2026-12-20 确认） | 视频剪辑为项目作者作品；背景音乐为第三方录音《千坂 - At the Edge（空野リンジ Remix）》，分发授权由项目所有者取得并留存，随项目分发。 |
| `Dictately/Resources/Sounds/Bell.mp3`、`Blip.mp3`、`Ding.mp3`、`message.mp3` | 已获授权（2026-12-20 确认） | 由项目作者从外部音效素材集（`xiaoguoyin`）引入；分发授权由项目所有者取得并留存。 |
| `Dictately/Resources/TestAudio.mp3` | 已获授权（2026-12-20 确认） | 本地生成的测试语音样本；分发授权由项目所有者确认。 |
| `Dictately/Resources/Fonts/Phosphor/*.ttf` | MIT | 见上方 Phosphor Icons 行。 |

## 4. MIT 许可证文本

以下文本适用于 GRDB.swift、Sparkle 与 Phosphor Icons（各自版权行以对应上游文件为准）：

```text
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## 5. 维护约定

- 新增或升级直接依赖时，同步更新本文件（`scripts/check-license.sh` 会校验
  `Package.resolved` 中每个依赖的仓库 URL 均出现在本文件）。
- 新增第三方素材时，记录来源、许可证与授权范围；无授权记录的一律标为「待确认」，确认后改为「已获授权（日期）」并留存凭证。
- 修改 `LICENSE`、README 徽章、本文件或 `robots.txt` 后，运行
  `./scripts/check-license.sh` 并确保 CI `License metadata` 任务通过。
