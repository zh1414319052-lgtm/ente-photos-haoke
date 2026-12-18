# 恩特照片 · 复古胶片印样（Style D）动态交互规格

- **基准参考图**：`ui_home_style_d_v2_1797576913288.jpg`（SHA-256: `205961d490d62abebb23a5784ea1f660963ef55827520022b47736221d19fde2`）
- **逻辑画布**：`360×792 dp`（`1080×2376 px` @ 480 dpi）
- **运动性格**：精密机械拨盘与快门般的克制、干脆与零粘滞——只驱动合成层属性（位移、缩放、透明度与颜色过渡），不在滚动或动画每帧修改 `blurRadius` 或布局尺寸。

| 动效 ID | 页面/对象 ID | 目的 | 触发与前置状态 | 起始 → 目标状态 | 变化属性 | 时长与曲线 | 中断/反向/取消 | 减少动态效果替代 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `M-01` | `HomeBottomNavigationBar.activeSlot` | 明确当前顶层标签切换与实体凹槽落位 | 点击底部 `照片/相册/动态/搜索` 或横向滑动 `PageView` | 旧槽位 → 新槽位（`#171411` + `#4A4138` 边框 + `#D97736` 底指示条） | `color`、`borderColor`、`opacity` | `180 ms`，`Curves.easeOutCubic` | 立即重定向至最新目标索引，不排队、不阻塞业务切换 | `Duration.zero` 直接切换 |
| `M-02` | `HomeBottomNavigationBar.dock` | 进入多选态让位给底部操作栏 | 长按/勾选首张照片（`selectedFiles.isNotEmpty`） | 正常可见 → 向下退让收起（`height: 0` / `IgnorePointer`） | `height` / `opacity` | `260 ms`，`Curves.easeInOutCubic` | 取消最后一项立即反向展开 | `Duration.zero` |
| `M-03` | `HomeWidget.PageView` | 相邻标签空间连续性 | 点击相邻标签（`|delta| == 1`）或左右滑动 | 当前页 → 目标页（非相邻标签直接 `jumpToPage`） | `scrollOffset`（合成层） | `200 ms`，`Curves.easeInOut` | 保持各自滚动位置；`TickerMode` 暂停离屏页 | `jumpToPage` |
| `M-04` | `HomeHeaderWidget.center` | 品牌标题与实时备份进度平滑切换 | 同步开始/完成（`SyncStatusUpdate`） | `恩特照片 · 已加密` ↔ `SyncStatusWidget` 进度条 | `opacity`（`AnimatedSwitcher`） | `220 ms`，`Curves.easeOut` | 业务状态驱动，随时切回最终状态 | `Duration.zero` |
| `M-05` | `MemoryCardWidget` / `GalleryFileWidget` | 保持缩略图与全屏查看对象对应 | 点击回忆卡或网格照片 | 网格小图 ↔ 全屏 `DetailPage` / `FullScreenMemory` | `Hero` 几何与 `opacity` | Flutter `Hero` 默认 | 支持手势中断/下滑返回 | 系统 `disableAnimations` |
| `M-06` | `DialogThemeData` / `PopupMenuThemeData` / `BottomSheetThemeData` | 清晰表达弹层层级与遮罩 | 点击菜单、操作栏或触发签名更新弹窗 | 透明略缩 → 100% 就位，背景 `scrim` 淡入 | `opacity` / `scale` / `translateY` | 复用平台/Material 3 短时序（`180–240 ms`） | 点外部/返回键立即取消，关闭不伪造后台提交成功 | 仅淡入或瞬切 |

## 材质与流畅度预算（遵循 2026-12-18 红线）

- 首页悬浮金属底栏（`HomeBottomNavigationBar`）：全屏仅 **1 处**轻量 `BackdropFilter(sigmaX: 12, sigmaY: 12)`，严格包裹于 `RepaintBoundary` + `ClipRRect(borderRadius: 16)` 内，底色为 92%–94% 高不透暖炭渐变，即使在无硬件模糊设备也能保持双倒角金属质感。
- 网格照片、回忆卡、设置列表项：**0 处**逐项 `BackdropFilter` 与大半径 `BoxShadow`，全部采用纯色实底 + `1px` 细描边（`#38312A` / `#3B342C`），保证高刷列表滚动零额外离屏拷贝。
- 弹窗与溢出菜单：采用 98% 不透实底（`#FA231F1B`）+ `1px` `#4A4138` 细描边 + 深色 `scrim`，兼顾层次与零透字，无需每帧模糊底层列表。
