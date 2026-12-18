# 恩特照片（Ente Photos）— 浩科社区优化版 / Haoke Community Edition

> **修改与许可声明（AGPL-3.0 §5(a)）**：本仓库为 [ente/ente](https://github.com/ente/ente)（Ente Photos）的**社区修改版本**（最后修改日期：2026-12-18），并非 Ente Technologies 官方发行版。本软件继续遵循上游 [GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE) 许可协议分发，按「原样」提供，不附带任何明示或默示担保。
>
> **Modification Notice (AGPL-3.0 §5(a))**: This repository is a **community-modified build** of [ente/ente](https://github.com/ente/ente) (Ente Photos), last modified on 2026-12-18. It is **not** an official release from Ente Technologies. It remains licensed under the [GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE) and is provided AS IS without warranty.

- **安装包下载页 / Official Download Page**: https://www.haoke.org/software/ae629c702a1a6d13
- **当前正式版本 / Current Release**: `1.3.72-haoke.5`（Android `versionCode: 2394`，标签 `v1.3.72-haoke.5`）
- **上游基线 / Upstream Baseline**: `ente/ente` 标签 `photos-v1.3.72`（提交 `fe659f1687c27d6e32f2ce572809c193612e03df`，`1.3.72+2389`）
- **Android 包名 / Application ID**: `io.ente.photos.haoke`（与官方 Play 版 `io.ente.photos`、独立版 `io.ente.photos.independent`、F-Droid 版 `io.ente.photos.fdroid` 隔离，可共存）
- **支持架构与系统 / ABI & OS**: `arm64-v8a`（Android 8.0 / API 26 及以上，`targetSdk 36`；源码保留双 ABI 开关，默认开启 `HAOKE_ARM64_ONLY=1` 以减小体积）
- **正式包大小与 SHA-256 / APK Size & SHA-256**: `恩特照片_1.3.72-haoke.5_arm64-v8a_正式版.apk` — `179,943,600` 字节（约 `171.61 MiB`）
  - SHA-256: `b5674c60cf827cdd89fa6878a150841ba1817282db02e9714b3d97eb4301a4d1`
- **签名证书身份 / Signing Certificate**: APK Signature Scheme v2（RSA-4096）
  - DN: `CN=Haoke Tools - Ente Photos, OU=Haoke Community, O=Haoke Tools, C=CN`
  - SHA-256: `8b81bd017416c1f0ef77c7c6bed538047ecacbb37784700a3008f43f156f4297`

---

## 本版主要改动 / Summary of Modifications

### 1. 界面视觉与图标重塑（Style D · 复古胶片印样 / Tactile Film & Copper）
- **全新视觉体系与主题色板**：默认深色暖炭基底（`#171411` / `#231F1B`）搭配阳极铜强调色（`#D97736`）与暖纸浅色伴生主题（`#F5F1EA` / `#B85B20`），统一 `ente_components` 与 `photos` 主题、弹窗、底部表单、输入与开关高对比状态。
- **核心界面重构**：
  - 顶部栏机械切角图标按钮与品牌标题（本地化名称 + 铜色状态点 + `已加密` / `本地图库` 标签，备份时平滑切换至同步进度）。
  - 回忆条采用「胶片印样卡片」样式（纯图画面 + 底部实色文字栏，无文字压图）。
  - 分组日期头等宽数字与延伸细分割线；网格 `2dp` 利落圆角；视频时长锐角深色角标。
  - 悬浮金属底栏（`16dp` 圆角、单处隔离 `BackdropFilter` 模糊、内凹激活槽与底部铜色指示条、4 个本地化标签）。
  - 深色浓缩咖啡启动页与欢迎页，消除冷启动白屏闪烁。
- **配套应用图标与启动画面**：全新复古旁轴相机镜头图标，覆盖 `ic_launcher_foreground`（全密度，46.5% 安全区居中防裁切）、传统 `mipmap-*` 图标、`ic_monochrome_launcher_foreground.xml` 单色矢量图标（Android 13+ 主题图标）及 Android 12+ 启动画布；同步更新应用内图标资源，并在 `haoke` 变体禁用圣诞节自动替换图标。
- **可编辑设计基线**：位于 `mobile/apps/photos/design/ente_photos_style_d/`（含 `design.haoke-ui.json`、`MOTION_SPEC.md`、`generated_tokens/` 与导出图）。

### 2. 中英文双语与严格系统首选语言
- 仅依据系统首选语言列表第一项分流：`zh*`（含简体/繁体/港澳台新）→ 简体中文（`zh_CN`）；`en*` 及其他任意语言 → 英文（`en`）；设置页提供「跟随系统 / Follow system」。
- 补全上游 `strings_zh_CN.arb` 全部 75 条缺失键，并新增全部功能双语键（`zh_CN` 缺失键数为 `0`，`2402/2402`）。
- Android 宿主补齐 8 个 `zh*`（`恩特照片`）与 20+ 非中文回退目录（`Ente Photos`）。

### 3. 上游修复移植与本地图库增强（继承自 `haoke.1` / `haoke.2`）
- **底部导航区与手势条全覆盖（`haoke.5`）**：将机械金属底栏收入全宽不透明承托区（深色 `#171411` / 浅色 `#F5F1EA` + 顶部 `1px` 分割线，与顶栏对称），并将底部安全区/手势条内边距移至背景内部，同时在 `home_widget.dart` 底层补充与手势条等高的不透明 `ColoredBox` 及 `systemNavigationBarContrastEnforced: false`，彻底消除底栏左右边缝、下方与手势条处的底层内容漏出。
- **MIUI / HyperOS 缩略图加载修复（`haoke.4`）**：新增 `SafeMediaStoreGlide` 绕过 Glide `4.15.1` 的 `QMediaStoreUriLoader` 在 `ACCESS_MEDIA_LOCATION` 为 `REVOKED_COMPAT`（`AppOps=ignore`）时误调用 `MediaStore.setRequireOriginal(uri)` 导致全部图片/视频缩略图空白的问题；同时为 `LocalMediaOriginStager` 增加 `UnsupportedOperationException` / `SecurityException` 回退读取；微调回忆卡片比例（`1.24`）并移除底栏重复无障碍标签。
- 移植 `photos-v1.3.72` 之后多项上游 PR 修复：`#15398`、`#15393`、`#15572`、`#15418`、`#15427`、`#15563`、`#15570`、`#15559`、`#15459`、`#15598`、`#15580`、`#15400`、`#15474`、`#15576`、`#15564`、`#15491`、`#15584`、`#15523`（含 `#15617` 冗余上传事件去重收紧）。
- **去元数据分享与保存副本**（`lib/utils/metadata_stripper.dart`）：说明——未直接移植上游 5,049 行含 feature flag 的 Rust PR `#15477`，而是以纯 Dart / Android / 内置 FFmpeg 实现并直接启用（JPEG 无损去 EXIF/XMP/IPTC/COM 或旋转固化、PNG 去 `eXIf`/文本块、HEIC/WebP 重导出、视频 `-map_metadata -1 -c copy`）。
- **Android SAF 批量导出到指定文件夹**（`saf_folder_export.dart` + `MainActivity.kt`）：支持按年月、按相册、平铺组织，并可选移除 EXIF。
- **显式自托管服务器配置页**（`self_hosted_server_page.dart`）：提供 `/ping` 连通性测试、已保存列表与一键重置官方地址。
- **纯本地图库降噪开关**：可隐藏本地模式下的注册/登录引导横幅。
- **纯本地存储清理工具**（`local_cleanup_page.dart`）：支持重复项（大小初筛 + 后台 `Isolate` SHA-256 精确分组）、大文件（≥ 10 MB）、截图清理。
- **年度回顾简体中文文案**（`rewind_copy_zh.dart`）与**设置搜索中文关键词**（覆盖全部 68 条既有设置项及新入口）。

### 4. 依赖精简、隐私隔离与签名更新通知
- 参照上游 F-Droid 构建流程剥离 Firebase（`firebase_core`、`firebase_messaging`）、Play 计费（`in_app_purchase*`）、`google-services` 与 `installreferrer`；合并清单不含 `BILLING`、`c2dm.permission.RECEIVE` 与 `RECORD_AUDIO`。
- 关闭上游 Sentry 自动上报（`io.sentry.auto-init=false`），移除 `io.sentry.dsn`，禁止触发签名不兼容的官方独立版自更新。
- 接入浩科 **Ed25519 签名更新通知 v2**（`lib/core/ed25519_verify.dart`、`lib/services/haoke_update_service.dart`）：固定公钥 `haoke-updates-000ef7a45a5a58d5`，HTTPS 直连无重定向，仅在「发现新版」时提示并由用户点击外部浏览器跳转官方下载页，不自动静默下载或安装 APK；未启用任何广告、遥测或 Remote Popup。

---

## 构建说明 / Build Instructions

本仓库包含构建 Ente Photos Android 版所需的完整对应源码（`mobile/`、`rust/`、`.github/assets/` 与根目录文档/许可证（省略上游 `.github/workflows/` CI 文件）；未包含上游 monorepo 中的 `server/`、`web/`、`docs/` 等无关目录，亦不包含 `auth` 子模块 `simple-icons`）。

```bash
# 依赖：Flutter 3.47.x (Dart 3.13.x)、JDK 21、Android SDK (API 36 / NDK)、Rust (aarch64-linux-android)
cd mobile/apps/photos

# 方式一：构建 arm64-v8a 正式签名包（请自行提供签名凭据环境变量）
HAOKE_ARM64_ONLY=1 \
SIGNING_KEY_PATH=/path/to/your-release.p12 \
SIGNING_KEY_ALIAS=your-alias \
SIGNING_STORE_PASSWORD=*** \
SIGNING_KEY_PASSWORD=*** \
flutter build apk \
  --build-name=1.3.72-haoke.5 \
  --build-number=2394 \
  --dart-define=cronetHttpNoPlay=true \
  --release \
  --flavor haoke \
  --target-platform android-arm64
```

> 提示：请勿在运行 `flutter test` 后紧接着加 `--no-pub` 执行 `flutter build apk`，否则 `GeneratedPluginRegistrant.java` 会残留 `dev_dependencies` 中的 `flutter_native_splash` 与 `integration_test` 引用。

---

## 验证状态与已知限制 / Verification & Known Limitations

- **单元测试（PASS）**：`flutter test --no-pub test/locale_test.dart test/haoke_update_service_test.dart` → **16/16 通过**（语言分流 7 项 + Ed25519 RFC 8032 与更新验签策略 9 项）。
- **静态分析（PASS）**：对全部 90 个改动/新增的 `photos` Dart 文件与 3 个 `ente_components` Dart 文件执行 `flutter analyze --no-pub` → **0 问题**（已通过 `dart fix` 清理 10 项 import/lint 提示）。
- **多语言核验（PASS）**：`flutter gen-l10n` → `zh_CN` 缺失键数为 `0`（`2402/2402`）。
- **APK 静态核验（PASS）**：v2 正式签名、16 KB 页对齐（`zipalign -c -P 16 4`）、包名/版本号/SDK 版本、单 ABI `arm64-v8a`、8 个 `zh*` 标签与回退标签、单一启用的 `IconGreen` 入口、`res/PG.png` 通知图标、单色矢量图标及压缩包卫生（0 凭据/本机路径/AppleDouble 残留）均已通过。
- **物理真机实测（PASS）**：Redmi K30 Pro（Android 12 / SDK 31，`1080×2400 @ 440 dpi`，逻辑宽约 `392.7 dp`，`arm64-v8a`，`zh-CN`）：
  - `1.3.72-haoke.3` → `1.3.72-haoke.5` 同签名覆盖安装通过；冷启动 `TotalTime: 2,060 ms`；零崩溃、零 `ACCESS_MEDIA_LOCATION` / `GlideExecutor` 报错；
  - 在 MIUI 12 仅授予「仅在使用中允许」读取照片（`ACCESS_MEDIA_LOCATION` 为 `REVOKED_COMPAT` / `AppOps=ignore`）条件下，首页图库、回忆卡片、相册封面（含视频缩略图）与大图底部胶片条均正常加载；
  - 已核验桌面图标（单入口 `恩特照片` 居中无裁切）、欢迎页、自托管服务器页、设置页、外观/主题（深浅切换与状态栏反色）/语言/应用图标、关于页、「检查浩科版更新」（阶段 A 优雅提示「暂时无法检查更新，请稍后再试」）、年度回顾（Rewind 2026）中文文案与端侧 ML 扫描；
  - 流畅度（`SurfaceFlinger --latency` 采集 Flutter `SurfaceView(BLAST)#0`，60 Hz 屏，连续 4 次快速滑动 205 项图库，125 个活跃帧）：`p50=16.73ms`、`p90=16.78ms`、`p95=16.82ms`、`p99=16.84ms`，`jank(>1.25x)=0 (0.0%)`，`severe(>2x)=0`，`Choreographer Skipped=0`。
- **线上更新接口正式回环（`NOT TESTED`）**：阶段 A 尚未切换线上网站条目类型与发布更新，待阶段 B 完成后联调；SAF 导出与本地清理实际删除操作未在用户真实照片上执行写入/删除。
- **无 Firebase 推送**：与上游 F-Droid 版一致，已剥离 FCM，无实时推送唤醒；前台与 WorkManager 定时同步不受影响。
