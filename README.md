# Zstify

一款基于 **Zstandard** 的 Android 压缩 / 解压工具，界面采用 **Material 3 Expressive** 设计语言：大圆角 tonal 卡片、可变字体图标形变导航、动态取色（Monet / 预设色 / 系统动态色）与背景高斯模糊。

压缩与解压由内置的 **原生 C++ 引擎**完成：直接静态链接官方 `libzstd 1.6.0`，通过 JNI 在**文件描述符**上零拷贝流式读写，不经过 `zstd-jni` 的 Java 流包装。Flutter 侧只负责交互、状态与视觉呈现，因此大文件处理时界面依然保持流畅。

## 功能亮点

### 压缩
- 多文件 / 文件夹混合选取，选取后直接开始，无需预先扫描统计
- 文件夹在任务中边扫描边压缩：原生层每个目录只查询一次，进度面板实时显示“已发现 N 个文件”，不会卡在开始前
- 压缩等级 1–22 滑杆 + 6 档预设（极速 / 快速 / 均衡 / 高压缩 / 极致 / 疯狂），高等级自动提示耗时与内存
- 输出格式：单文件 `.zst` 或 TAR 归档 `.tar.zst`，可自定义输出目录与文件名
- 高级参数面板：校验和、线程数、包含隐藏文件、长距离匹配（LDM）、窗口日志 / 哈希日志 / 链日志 / 搜索日志 / 最小匹配长度 / 目标长度、压缩策略
- 支持加载 Zstandard 字典（`.dict`）
- 主操作按钮固定在底部导航栏上方，选中内容后随时可点“开始压缩”；任务执行中可随时取消，完成后弹出结果卡片（压缩比、耗时、节省空间）并支持预览、分享

### 解压
- 选取 `.zst` / `.tar.zst` / `.tzst` 归档后直接开始，不再阻塞于预分析
- 归档预览：点击归档即可查看帧头信息、条目列表、压缩比，支持单个文本 / 图片条目内容预览
- 冲突策略（自动重命名 / 覆盖 / 跳过）、解压字典、指定输出目录
- 结果卡片展示解压出的文件数量与总体积，可打开或分享输出文件

### 操作记录
- 自动记录每次压缩与解压：输入输出体积、压缩比、耗时、时间、输出位置
- 顶部“压缩成绩单”汇总累计节省、平均压缩比与操作次数
- 记录详情弹层展示完整指标，可预览归档、分享或打开输出文件、删除单条记录、清空全部

### 外观与主题
- 浅色 / 深色 / 跟随系统三种模式
- 配色来源：Monet 背景取色、12 种内置预设种子色、系统动态色（Android 12+）
- 配色变体（色调 / 表现力 / 活力 / 内容 / 保真 / 中性 / 单色 / 彩虹 / 果萃）与对比度调节
- 默认主题表面为柔和的主题色渐变；选择背景图后支持高斯模糊与暗化遮罩实时调节，并自动从背景提取 Monet 配色
- 切换 Monet 或背景图时会自动避免色相偏移变体，确保主色与主色容器忠实于取色结果
- 恢复默认外观、关于页与开源许可

### 设计与动效
- **Material 3 Expressive 主题**：`Typography.material2025` 强调字号、`StyleVariant.material3Expressive` 按钮、大圆角 tonal 卡片与表面层级，去除玻璃描边、渐变形状标记等冗余装饰
- **可变字体图标**：`SymIcon` 使用 `RichText` + `fontVariations` 直接绘制 Material Symbols Rounded，支持 `FILL` / `wght` / `GRAD` / `opsz` 四个字形轴
- **底部导航形变**：单个弹簧驱动指示器滑动并轻微回弹，图标随指示器距离连续形变（`FILL 0→1`、`wght 400→700`）并过渡颜色，经过的中间图标也会被“点亮”
- **统一动效语言**：页签切换淡入上移、按压缩放（`PressableScale`）、背景模糊面板展开/收起、主题切换颜色渐变、`FadeForwards` 页面转场

## 工程结构

```
lib/
├── main.dart                    应用入口，初始化控制器
├── app.dart                     MaterialApp、主题与动态取色
├── core/
│   ├── formatters.dart          体积 / 时间 / 压缩比格式化
│   └── layout.dart              底部导航与固定操作按钮的布局常量
├── models/models.dart           压缩选项、归档信息、历史记录、配色设置等模型
├── services/
│   ├── native_service.dart      与原生层通信的 MethodChannel 封装
│   ├── task_controller.dart     压缩 / 解压任务状态与进度
│   ├── history_controller.dart  历史记录持久化
│   ├── settings_controller.dart 外观设置持久化与旧版配色迁移
│   └── palette_service.dart     背景取色与配色提取
├── pages/
│   ├── app_shell.dart           底部浮动导航栏、底部渐隐遮罩、页签转场
│   ├── compress_tab.dart        压缩页（固定主操作按钮）
│   ├── extract_tab.dart         解压页（固定主操作按钮）
│   ├── history_tab.dart         记录页
│   ├── appearance_tab.dart      外观页
│   └── archive_preview_page.dart 归档预览页
├── widgets/
│   ├── sym_icon.dart            可变字体图标
│   ├── expressive_nav_bar.dart  弹簧驱动的图标形变导航栏
│   ├── m3_card.dart             tonal 卡片、按压反馈、标签胶囊
│   ├── ui_kit.dart              页头、图标徽章、提示条、设置行、滑块、固定操作栏
│   ├── app_background.dart      渐变 / 图片背景
│   ├── progress_sheet.dart      任务进度面板与底部进度胶囊
│   ├── result_sheet.dart        压缩 / 解压结果面板
│   └── compress_sheets.dart     高级压缩参数面板
└── theme/app_theme.dart         Material 3 Expressive 主题、调色板与组件样式

android/app/src/main/kotlin/dev/zstify/app/
├── MainActivity.kt              插件注册与入口
├── NativeBridge.kt              MethodChannel 实现（选文件、压缩、解压、预览、分享）
└── engine/
    ├── ZstdEngine.kt            压缩 / 解压编排、扫描、进度上报
    ├── NativeZstd.kt             原生引擎 JNI 接口
    ├── OutputStore.kt           fd 直写输出、SAF 目录缓存
    ├── TarFormat.kt / ZstdFrame.kt  TAR 读写与帧头解析
    └── Models.kt                压缩选项与任务上下文
android/app/src/main/cpp/
├── zstify_engine.cpp            原生引擎：libzstd 流式压缩/解压 + TAR 读写（fd 直连）
├── CMakeLists.txt               CMake 配置
└── zstd/                        vendored 官方 libzstd 1.6.0 源码
```

## 应用截图

| 压缩首页 | 已选内容 | 高级参数 |
| --- | --- | --- |
| ![压缩首页](screenshots/01_compress_home.png) | ![已选文件](screenshots/02_compress_ready.png) | ![高级参数](screenshots/03_compress_advanced.png) |

| 解压首页 | 待解压归档 | 归档预览 |
| --- | --- | --- |
| ![解压首页](screenshots/04_extract_home.png) | ![待解压归档](screenshots/05_extract_ready.png) | ![归档预览](screenshots/06_archive_preview.png) |

| 操作记录 | 外观与主题 | 深色外观 |
| --- | --- | --- |
| ![操作记录](screenshots/07_history.png) | ![外观](screenshots/08_appearance.png) | ![深色外观](screenshots/09_appearance_dark.png) |

| 深色压缩页 | 输出与保存位置 | 主题颜色 |
| --- | --- | --- |
| ![深色压缩页](screenshots/10_compress_dark.png) | ![压缩选项](screenshots/11_compress_options.png) | ![主题颜色](screenshots/12_appearance_color.png) |

## 构建与运行

环境要求：Flutter（Dart 3）、Android SDK 37、JDK 17。

```bash
flutter pub get
flutter analyze          # 静态检查
flutter test             # 单元测试、配色迁移与导航形变测试、界面冒烟测试

# 推荐：按 ABI 拆分 + 混淆 + 压缩原生库，得到最小体积
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
```

产物位于 `build/app/outputs/flutter-apk/`。

### 体积优化说明

| 构建方式 | 体积 | 说明 |
| --- | --- | --- |
| 通用 APK（默认） | 56.9 MB | 同时包含 arm64-v8a / armeabi-v7a / x86_64 三套引擎 |
| 按 ABI 拆分 + 混淆 | 18.8 MB（arm64） | 每个 APK 只带一套引擎，`--obfuscate` 移除 Dart 符号 |
| 再压缩原生库（当前配置） | **约 9.2 MB**（arm64） | `useLegacyPackaging = true`，`.so` 以 Deflate 压缩存储；含新增的原生 zstd 引擎 |

- `--split-per-abi` 是最大的减重来源：单套 `libflutter.so` + `libapp.so` 就占了绝大部分体积。
- `--obfuscate --split-debug-info=build/symbols` 把 Dart 符号表移出安装包，`libapp.so` 缩小约 16%，崩溃堆栈可用 `flutter symbolize` 还原。
- Release 构建开启了 `jniLibs.useLegacyPackaging = true`，原生库压缩存储（安装时解压），APK 体积再减半；如需更快冷启动可移除该配置换回未压缩存储。
- 图标字体已由 Flutter 图标树摇（tree-shake）裁剪：Material Symbols Rounded 从 15 MB 降至约 189 KB，其余两套字体仅保留 2 KB 左右。
- R8 代码压缩与资源收缩默认生效，并自动应用 JNI 保留规则。

### 原生引擎与性能

压缩与解压主路径不经过 `zstd-jni` 的 Java 流包装，而是由内置 C++ 引擎直接静态链接官方 `libzstd 1.6.0`，在文件描述符上零拷贝流式读写；进度由后台线程轮询原生原子计数器驱动，避免逐块 JNI 回调。归档预览等小数据随机读取路径仍使用 `zstd-jni`。

在同一台主机上用同一份语料对比（level 9，取多次最好值）：

| 场景 | zstd-jni | 原生引擎 | 提升 |
| --- | --- | --- | --- |
| 解压 text.log | 194–488 MB/s | 766–796 MB/s | 约 2x |
| 解压 flutter.jar | ~700 MB/s | ~1540 MB/s | 2.2x |
| 解压 libflutter.so | ~305 MB/s | ~605 MB/s | 2x |
| TAR 多文件解压（600 文件） | 0.19 s | 0.057 s | 3.3x |
| 压缩单线程 | ~50 MB/s | ~53 MB/s | 持平 |
| 压缩多线程 ×4 | — | ~121 MB/s | 2.4x |

关于压缩率：原生引擎、`zstd-jni`、官方 `zstd` CLI 三者的输出**逐字节基本一致**（仅帧头/checksum 差几字节）。音乐、图片、视频、APK 等数据本身已高度压缩，zstd 对它们的可压缩空间很小，这与使用哪种调用方式无关；文本、日志、数据库等可压缩数据的收益则很明显。

## 说明

- 压缩 / 解压主路径的引擎为内置 [libzstd 1.6.0](https://github.com/facebook/zstd)（vendored 源码，经 JNI 直连），支持全部压缩级别与高级参数；预览路径使用 [zstd-jni](https://github.com/luben/zstd-jni)。
- 归档格式遵循标准 TAR（ustar/pax）规范，产物可被 `tar`、`zstd` 等通用工具直接读取。
- 界面文案为简体中文，日期与体积按中文习惯格式化。
