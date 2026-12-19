# Zstify

基于 Zstandard 的 Android 压缩 / 解压工具。Flutter 界面（Material 3 Expressive），原生 C++ 静态链接 libzstd 1.6.0。

## 功能

- 压缩为 `.zst` / `.tar.zst`：等级 1–22、字典、多线程、LDM 等高级参数
- 解压 `.zst` / `.tar.zst` / `.tzst`：归档预览、冲突策略、字典
- 历史记录与压缩成绩单
- Monet 动态取色、预设配色、深色模式、背景模糊

## 构建

```bash
flutter pub get
flutter build apk --release --split-per-abi
```

## 许可

[GPL-2.0](LICENSE)

本项目由AI生成。
