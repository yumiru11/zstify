// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get navCompress => '压缩';

  @override
  String get navExtract => '解压';

  @override
  String get navHistory => '记录';

  @override
  String get navAppearance => '外观';

  @override
  String get commonCancel => '取消';

  @override
  String get commonClear => '清空';

  @override
  String get commonDone => '完成';

  @override
  String get commonRetry => '重试';

  @override
  String get commonBack => '返回';

  @override
  String get commonRemove => '移除';

  @override
  String get commonChange => '更改';

  @override
  String get commonSelect => '选择';

  @override
  String get commonCopy => '复制';

  @override
  String get commonOpen => '打开';

  @override
  String get commonShare => '分享';

  @override
  String get commonAdd => '添加';

  @override
  String get commonYes => '是';

  @override
  String get commonNo => '否';

  @override
  String get commonMore => '更多';

  @override
  String get commonFile => '文件';

  @override
  String get commonFolder => '文件夹';

  @override
  String get commonDictionary => '字典';

  @override
  String get commonChecksumOn => '校验和开';

  @override
  String get commonChecksumOff => '校验和关';

  @override
  String get commonLdm => 'LDM';

  @override
  String get commonAppearanceTooltip => '外观与主题';

  @override
  String get commonResetLocationTooltip => '恢复默认位置';

  @override
  String get commonDefaultOutputLocation => '应用目录/Zstify';

  @override
  String get commonCustomFolder => '自定义文件夹';

  @override
  String get compressSubtitle => 'Zstandard 压缩工坊';

  @override
  String get compressPickFilesTitle => '选择要压缩的文件';

  @override
  String get compressPickFolderTitle => '选择要压缩的文件夹';

  @override
  String get compressAlreadyListed => '这些内容已经在列表中了';

  @override
  String get compressPickOutputTitle => '选择保存位置';

  @override
  String get compressBusy => '已有任务正在进行，请稍候';

  @override
  String get compressCancelled => '已取消压缩';

  @override
  String compressFailed(String error) {
    return '压缩失败：$error';
  }

  @override
  String get compressEmptyTitle => '选择要压缩的内容';

  @override
  String get compressEmptyBody => '文件直接压缩为 .zst，文件夹会打包为 .tar.zst';

  @override
  String get compressChooseFiles => '选择文件';

  @override
  String get compressChooseFolder => '选择文件夹';

  @override
  String get compressQueueTitle => '待压缩内容';

  @override
  String compressItemCount(num count) {
    return '$count 项';
  }

  @override
  String compressExpandAll(num count) {
    return '展开全部 $count 项';
  }

  @override
  String get compressCollapse => '收起';

  @override
  String get compressAddFiles => '添加文件';

  @override
  String get compressAddFolder => '添加文件夹';

  @override
  String get compressSingleFileHint => '将直接压缩为单个 .zst 文件';

  @override
  String get compressArchiveHint => '将打包为 TAR 归档并使用 Zstandard 压缩';

  @override
  String get compressLevelTitle => '压缩等级';

  @override
  String compressLevelSliderLabel(num level) {
    return '等级 $level';
  }

  @override
  String get compressLevelHint => '等级 1–22，越高体积越小、耗时越长。';

  @override
  String get compressHighLevelWarning => '等级 19 以上会显著变慢并占用更多内存，建议仅用于大文件。';

  @override
  String get compressOptionsTitle => '压缩选项';

  @override
  String get compressAdvanced => '高级参数';

  @override
  String compressStrategyPill(String strategy) {
    return '策略 $strategy';
  }

  @override
  String compressWindowPill(num log) {
    return '窗口 $log';
  }

  @override
  String get compressOutputName => '输出文件名';

  @override
  String get compressSaveTo => '保存到';

  @override
  String get compressStart => '开始压缩';

  @override
  String get compressPrivacyNote => '全部在本机处理，不联网、不上传文件';

  @override
  String get levelBolt => '极速';

  @override
  String get levelFast => '快速';

  @override
  String get levelBalanced => '均衡';

  @override
  String get levelHigh => '高压缩';

  @override
  String get levelExtreme => '极致';

  @override
  String get levelInsane => '疯狂';

  @override
  String get levelBoltDesc => '速度优先';

  @override
  String get levelFastDesc => '日常首选';

  @override
  String get levelBalancedDesc => '体积与速度平衡';

  @override
  String get levelHighDesc => '更小体积';

  @override
  String get levelExtremeDesc => '较慢，换更小体积';

  @override
  String get levelInsaneDesc => '追求压缩极限';

  @override
  String get extractTitle => '解压归档';

  @override
  String get extractSubtitle => 'Zstandard 单文件与 TAR 归档';

  @override
  String get extractPickArchivesTitle => '选择归档';

  @override
  String get extractAlreadyListed => '这些归档已经在列表中了';

  @override
  String get extractPickDictionaryTitle => '选择字典';

  @override
  String get extractPickOutputTitle => '选择解压位置';

  @override
  String get extractCancelled => '已取消解压';

  @override
  String extractFailed(String error) {
    return '解压失败：$error';
  }

  @override
  String get extractEmptyTitle => '打开 .zst 或 .tar.zst 归档';

  @override
  String get extractEmptyBody => '支持 .zst 与 .tar.zst，可一次解压多个';

  @override
  String get extractQueueTitle => '待解压归档';

  @override
  String extractArchiveCount(num count) {
    return '$count 个';
  }

  @override
  String get extractAddArchive => '添加归档';

  @override
  String get extractTapHint => '轻点归档可查看归档结构、文件内容与解压预览';

  @override
  String get extractOptionsTitle => '解压选项';

  @override
  String get extractConflictLabel => '同名文件处理';

  @override
  String get extractDictionaryTitle => '解压字典';

  @override
  String get extractDictionarySelected => '已选择字典';

  @override
  String get extractDictionaryNone => '未使用字典（字典压缩的归档需要）';

  @override
  String get extractRemoveDictionary => '移除字典';

  @override
  String get extractTo => '解压到';

  @override
  String get extractStart => '开始解压';

  @override
  String get extractSafetyNote => '校验和自动验证，不安全条目会被跳过';

  @override
  String get conflictRename => '自动重命名';

  @override
  String get conflictRenameDesc => '保留两份文件，新文件追加序号';

  @override
  String get conflictOverwrite => '覆盖';

  @override
  String get conflictOverwriteDesc => '用解压结果替换同名文件';

  @override
  String get conflictSkip => '跳过';

  @override
  String get conflictSkipDesc => '保留已有文件，不写入同名项';

  @override
  String get historyTitle => '操作记录';

  @override
  String get historySubtitle => '最近的压缩与解压足迹';

  @override
  String get historyClearTitle => '清空全部记录？';

  @override
  String get historyClearBody => '这会删除所有压缩与解压记录，不会删除实际文件。';

  @override
  String get historyEmptyTitle => '还没有记录';

  @override
  String get historyEmptyBody => '完成一次压缩或解压后，会在这里留下足迹';

  @override
  String get historyReportTitle => '压缩成绩单';

  @override
  String get historyTotalSaved => '累计节省';

  @override
  String get historyAvgRatio => '平均压缩比';

  @override
  String get historyTotalOps => '操作次数';

  @override
  String historySaved(String percent) {
    return '节省 $percent';
  }

  @override
  String historyIncreased(String percent) {
    return '增加 $percent';
  }

  @override
  String historyExtractedItems(num count) {
    return '解压 $count 项';
  }

  @override
  String get historyMetricOriginal => '原始大小';

  @override
  String get historyMetricCompressed => '压缩后';

  @override
  String get historyMetricRatio => '压缩比';

  @override
  String get historyMetricSaved => '节省空间';

  @override
  String get historyMetricElapsed => '用时';

  @override
  String get historyMetricArchiveType => '归档结构';

  @override
  String get historyMetricArchiveSize => '归档大小';

  @override
  String get historyMetricExtracted => '解压后';

  @override
  String get historyMetricOutputCount => '输出数量';

  @override
  String get historyMetricResultType => '结果类型';

  @override
  String get historyRecordCompress => '压缩记录';

  @override
  String get historyRecordExtract => '解压记录';

  @override
  String historyRecordHeader(String type, String time) {
    return '$type · $time';
  }

  @override
  String get historySavedLocation => '保存位置';

  @override
  String get historyCopyPath => '复制路径';

  @override
  String get historyPathCopied => '路径已复制';

  @override
  String get historyPreviewArchive => '预览归档';

  @override
  String get historyShareFile => '分享文件';

  @override
  String get historyOpenFile => '打开文件';

  @override
  String get historyDeleteRecord => '删除这条记录';

  @override
  String get historyCannotShare => '无法分享这个文件';

  @override
  String get historyNoAppOpen => '没有可打开此文件的应用';

  @override
  String historyShareTitle(String name) {
    return '分享 $name';
  }

  @override
  String historyCountItems(num count) {
    return '$count 项';
  }

  @override
  String historyMultiOutput(num count) {
    return '$count 个输出';
  }

  @override
  String get historyExtractDefault => '解压结果';

  @override
  String historyPathEtc(String path) {
    return '$path 等';
  }

  @override
  String historySummaryExtractedFiles(num count) {
    return '解压 $count 个文件';
  }

  @override
  String historySummaryConflict(String policy) {
    return '冲突策略：$policy';
  }

  @override
  String get historySummaryUsedDictionary => '使用字典';

  @override
  String historySummarySkippedArchives(num count) {
    return '跳过 $count 个归档';
  }

  @override
  String historySummarySkippedEntries(num count) {
    return '跳过 $count 项';
  }

  @override
  String get appearanceTitle => '外观与主题';

  @override
  String get appearanceSubtitle => '背景图、高斯模糊与 Monet 取色';

  @override
  String get appearanceReset => '恢复默认外观';

  @override
  String get appearanceResetTitle => '恢复默认外观？';

  @override
  String get appearanceResetBody => '会移除背景图，并恢复预设配色、默认模糊与深色模式跟随系统。';

  @override
  String get appearanceRestored => '已恢复默认外观';

  @override
  String get appearanceImageUnreadable => '无法读取所选图片';

  @override
  String get appearanceBgApplied => '已应用背景图，并按 Monet 自动取色';

  @override
  String get appearanceBgAppliedNoColor => '已应用背景图，但未能提取主题色';

  @override
  String get appearanceBgRemoved => '已移除背景图';

  @override
  String get appearancePickBgFirst => '请先选择一张背景图';

  @override
  String get appearanceRecolored => '已从背景图重新取色';

  @override
  String get appearanceExtractFailed => '未能从背景图中提取主题色';

  @override
  String get appearanceDynamicUnsupported => '当前设备不支持系统动态取色（需要 Android 12 及以上）';

  @override
  String get appearancePickBgForMonet => '请先选择一张背景图，Monet 会从图中提取主题色';

  @override
  String get appearanceSectionBackground => '背景图';

  @override
  String get appearanceSectionBackgroundSub => '自定义背景与实时高斯模糊';

  @override
  String get appearanceSectionColor => '主题颜色';

  @override
  String get appearanceSectionColorSub => '从背景图提取 Monet 配色，或选择预设与系统动态色';

  @override
  String get appearanceSectionDark => '深色模式';

  @override
  String get appearanceSectionDarkSub => '浅色、深色或跟随系统';

  @override
  String get appearanceSectionLanguage => '语言';

  @override
  String get appearanceSectionLanguageSub => '界面显示语言';

  @override
  String get appearanceSectionAbout => '关于';

  @override
  String get appearanceSectionAboutSub => '引擎版本与应用信息';

  @override
  String get appearancePreviewLive => '实时预览';

  @override
  String appearancePreviewMeta(String blur, String dim, String source) {
    return '模糊 $blur σ · 暗化 $dim% · $source';
  }

  @override
  String get appearanceSourceWallpaper => '背景图';

  @override
  String get appearanceSourceGradient => '主题渐变';

  @override
  String get appearanceSampleButton => '示例按钮';

  @override
  String get appearanceSecondaryAction => '次要操作';

  @override
  String get appearanceBgAppliedTitle => '已应用自定义背景';

  @override
  String get appearanceBgAppliedDesc => '背景图已复制到应用私有目录，模糊与暗化实时渲染';

  @override
  String get appearanceBgNoneTitle => '未选择背景图';

  @override
  String get appearanceBgNoneDesc => '默认使用主题色渐变背景';

  @override
  String get appearanceChangeImage => '更换图片';

  @override
  String get appearanceChooseImage => '选择图片';

  @override
  String get appearanceRemoveBg => '移除背景';

  @override
  String get appearanceProcessing => '正在处理图片并提取主题色…';

  @override
  String get appearanceBlur => '高斯模糊';

  @override
  String get appearanceBlurDesc => '实时模糊背景图，0 为关闭';

  @override
  String get appearanceDim => '暗化遮罩';

  @override
  String get appearanceDimDesc => '压暗背景，让文字与卡片更清晰';

  @override
  String get appearanceBlurHint => '选择背景图后可以调节高斯模糊与暗化。';

  @override
  String get appearanceDynamicNote => '系统动态取色需要 Android 12 及以上版本。';

  @override
  String get appearanceDynamicBanner =>
      '当前配色由系统壁纸动态取色提供（Android 12+ Material You）。选择「背景取色」或「预设色」可自定义风格与对比度。';

  @override
  String get appearanceColorStyle => '配色风格';

  @override
  String get appearanceStyleDisabledNote => '系统动态取色下，配色风格与对比度由系统决定。';

  @override
  String get appearanceContrast => '对比度';

  @override
  String get appearancePresetSeed => '预设种子色';

  @override
  String get appearanceMonetTitle => 'Monet 主题色';

  @override
  String appearanceMonetSeed(String color) {
    return '种子色 $color · 从背景图自动提取';
  }

  @override
  String get appearanceMonetNone => '还没有从背景图中提取配色';

  @override
  String get appearanceExtracting => '取色中';

  @override
  String get appearanceRecolor => '重新取色';

  @override
  String get appearanceMonetHintRefresh => '点击「重新取色」从背景图中提取主题色。';

  @override
  String get appearanceMonetHintPick => '先选择一张背景图，Monet 会从图中自动取色。';

  @override
  String get appearanceThemeSystem => '跟随系统';

  @override
  String get appearanceThemeLight => '浅色';

  @override
  String get appearanceThemeDark => '深色';

  @override
  String get appearanceAboutApp => '应用';

  @override
  String get appearanceAboutEngine => '压缩引擎';

  @override
  String get appearanceAboutUi => '界面';

  @override
  String get appearancePrivacy => '全部压缩与解压均在本机完成，不联网、不上传文件。';

  @override
  String get appearanceLicenses => '开源许可';

  @override
  String get appearanceLangSystem => '跟随系统';

  @override
  String get appearanceLangChinese => '简体中文';

  @override
  String get appearanceLangEnglish => 'English';

  @override
  String get appearanceLangJapanese => '日本語';

  @override
  String get appearanceLangKorean => '한국어';

  @override
  String get colorSourceMonet => '背景取色';

  @override
  String get colorSourceMonetDesc => 'Monet 算法从背景图提取主题色';

  @override
  String get colorSourcePreset => '预设色';

  @override
  String get colorSourcePresetDesc => '从精选的 Material 种子色中选择';

  @override
  String get colorSourceDynamic => '系统动态';

  @override
  String get colorSourceDynamicDesc => '跟随 Android 12+ 壁纸动态取色';

  @override
  String get variantTonalSpot => '色调';

  @override
  String get variantTonalSpotDesc => '经典 Material You 柔和配色';

  @override
  String get variantExpressive => '表现力';

  @override
  String get variantExpressiveDesc => '色相偏移，活泼有趣';

  @override
  String get variantVibrant => '活力';

  @override
  String get variantVibrantDesc => '高彩度，鲜明大胆';

  @override
  String get variantContent => '内容';

  @override
  String get variantContentDesc => '贴近种子色本身';

  @override
  String get variantFidelity => '保真';

  @override
  String get variantFidelityDesc => '高彩度并保留种子色';

  @override
  String get variantNeutral => '中性';

  @override
  String get variantNeutralDesc => '近乎灰调，克制安静';

  @override
  String get variantMonochrome => '单色';

  @override
  String get variantMonochromeDesc => '纯灰度，极简';

  @override
  String get variantRainbow => '彩虹';

  @override
  String get variantRainbowDesc => '跳跃的玩味配色';

  @override
  String get variantFruitSalad => '果萃';

  @override
  String get variantFruitSaladDesc => '清爽的撞色组合';

  @override
  String get contrastStandard => '标准';

  @override
  String get contrastMedium => '中等';

  @override
  String get contrastHigh => '高';

  @override
  String get seedIndigo => '靛紫';

  @override
  String get seedBerry => '莓果';

  @override
  String get seedCoral => '珊瑚';

  @override
  String get seedAmber => '琥珀';

  @override
  String get seedMoss => '苔绿';

  @override
  String get seedTeal => '松石';

  @override
  String get seedOcean => '海蓝';

  @override
  String get seedUltramarine => '群青';

  @override
  String get seedViolet => '紫罗兰';

  @override
  String get seedRose => '玫瑰';

  @override
  String get seedMocha => '摩卡';

  @override
  String get seedOlive => '橄榄';

  @override
  String get strategyAuto => '自动';

  @override
  String get strategyAutoDesc => '由压缩等级决定，推荐';

  @override
  String get strategyFast => '快速 fast';

  @override
  String get strategyFastDesc => '速度最快，压缩率较低';

  @override
  String get strategyDfast => '双快速 dfast';

  @override
  String get strategyDfastDesc => '快速且压缩率略好';

  @override
  String get strategyGreedy => '贪心 greedy';

  @override
  String get strategyGreedyDesc => '逐块寻找较优匹配';

  @override
  String get strategyLazy => '惰性 lazy';

  @override
  String get strategyLazyDesc => '向前多看一步';

  @override
  String get strategyLazy2 => '惰性 2 lazy2';

  @override
  String get strategyLazy2Desc => '向前多看两步';

  @override
  String get strategyBtlazy2 => '惰性二叉树 btlazy2';

  @override
  String get strategyBtlazy2Desc => '二叉树搜索 + 惰性匹配';

  @override
  String get strategyBtopt => '最优二叉树 btopt';

  @override
  String get strategyBtoptDesc => '以最优解析为目标';

  @override
  String get strategyBtultra => '超优二叉树 btultra';

  @override
  String get strategyBtultraDesc => '更深搜索，速度更慢';

  @override
  String get strategyBtultra2 => '极致二叉树 btultra2';

  @override
  String get strategyBtultra2Desc => '最强搜索，速度最慢';

  @override
  String get previewTitle => '归档预览';

  @override
  String get previewFallbackArchive => '归档';

  @override
  String get previewShare => '分享归档';

  @override
  String get previewNoShareApp => '没有可用于分享的应用';

  @override
  String get previewReadingSem => '正在读取归档';

  @override
  String get previewReading => '正在读取归档结构…';

  @override
  String get previewReadingDesc => 'TAR 归档需要流式解压以列出目录，较大的归档请稍候。';

  @override
  String get previewCannot => '无法预览这个归档';

  @override
  String previewReadFailed(String error) {
    return '读取归档失败：$error';
  }

  @override
  String get previewZstdSingle => 'Zstandard 单文件';

  @override
  String get previewArchiveSize => '压缩包大小';

  @override
  String get previewExtractedSize => '解压后大小';

  @override
  String get previewRatio => '压缩比';

  @override
  String get previewContentUnknown => '未知（流式帧）';

  @override
  String get previewFrameHeader => '帧头信息';

  @override
  String get previewFrameHeaderSub => '来自 Zstandard 帧头（RFC 8878），无需解压即可读取';

  @override
  String get previewMagic => '魔数';

  @override
  String get previewContentSize => '帧内容大小';

  @override
  String previewContentSizeValue(String size, String bytes) {
    return '$size（$bytes 字节）';
  }

  @override
  String get previewNotInHeader => '未写入帧头';

  @override
  String get previewChecksum => '内容校验和';

  @override
  String get previewChecksumEnabled => '已启用（xxHash64）';

  @override
  String get previewDisabled => '未启用';

  @override
  String get previewDictId => '字典 ID';

  @override
  String get previewNoDictionary => '无字典';

  @override
  String get previewWindowSize => '窗口大小';

  @override
  String previewWindowSizeValue(String size, num log) {
    return '$size（窗口日志 $log）';
  }

  @override
  String get previewSingleSegment => '单段标志';

  @override
  String get previewYes => '是（单段帧）';

  @override
  String get previewContentPreview => '内容预览';

  @override
  String get previewContentPreviewSub => '读取解压后的前 64 KB 文本或 8 MB 图片';

  @override
  String get previewContentPreviewSubLive => '实时解压并识别内容类型';

  @override
  String get previewLoadingSem => '加载内容预览';

  @override
  String get previewExtracting => '正在解压预览…';

  @override
  String get previewUnavailable => '无法生成内容预览';

  @override
  String get previewOutputName => '解压后文件名';

  @override
  String get previewTarArchive => 'TAR + Zstandard 归档';

  @override
  String get previewArchiveShort => '压缩包';

  @override
  String get previewAfterExtract => '解压后';

  @override
  String previewFileCount(num count) {
    return '$count 个文件';
  }

  @override
  String previewDirCount(num count) {
    return '$count 个目录';
  }

  @override
  String get previewChecksumPillOn => '校验和已启用';

  @override
  String get previewChecksumPillOff => '校验和未写入帧头';

  @override
  String get previewFrameSizeKnown => '帧大小已知';

  @override
  String get previewStreamingFrame => '流式帧';

  @override
  String previewDictIdPill(num id) {
    return '字典 ID $id';
  }

  @override
  String get previewSearchHint => '搜索条目路径…';

  @override
  String get previewClearSearch => '清除搜索';

  @override
  String previewAllEntries(num count) {
    return '全部条目 · $count';
  }

  @override
  String previewMatches(num count) {
    return '找到 $count 个匹配条目';
  }

  @override
  String get previewTapFile => '点击文件即可预览内容';

  @override
  String previewTruncated(num count) {
    return '归档条目超过 $count 个，仅列出前 $count 项；解压不受影响。';
  }

  @override
  String previewUnsafe(num count) {
    return '已忽略 $count 个不安全或不支持的条目（如绝对路径、符号链接）。';
  }

  @override
  String get previewEmptyArchive => '归档中没有可列出的文件';

  @override
  String previewNoMatch(String query) {
    return '没有匹配“$query”的条目';
  }

  @override
  String get previewEmptyArchiveDesc => '这个归档可能是空目录。';

  @override
  String get previewNoMatchDesc => '试试更短的关键词，或清除搜索。';

  @override
  String previewImageMeta(String size, String truncated) {
    return '图片预览 · $size$truncated';
  }

  @override
  String get previewImageTruncated => '（数据不完整）';

  @override
  String get previewImageEmpty => '图片内容为空';

  @override
  String get previewTextEmpty => '（空文本）';

  @override
  String previewTextTruncated(String size) {
    return '文本预览已截断 · 完整大小 $size';
  }

  @override
  String previewTextContent(String size) {
    return '文本内容 · $size';
  }

  @override
  String get previewCopied => '已复制预览文本';

  @override
  String get previewBinaryEmpty => '（空内容）';

  @override
  String previewBinaryMeta(String size) {
    return '二进制内容 · $size · 仅显示前部字节的十六进制';
  }

  @override
  String get previewTooLarge => '内容超过预览上限（文本 64 KB / 图片 8 MB），请解压后查看完整内容。';

  @override
  String get previewDirEntry => '这是一个文件夹条目。';

  @override
  String get previewUnsupported => '暂不支持预览此类型内容。';

  @override
  String previewFailed(String error) {
    return '预览失败：$error';
  }

  @override
  String get previewEntryLoadingSem => '加载条目预览';

  @override
  String get previewEntryExtracting => '正在解压并读取该条目…';

  @override
  String get browserAppBrowser => '应用内文件浏览';

  @override
  String get browserReading => '正在读取…';

  @override
  String browserFolderSummary(String name, num count) {
    return '$name · $count 个文件夹';
  }

  @override
  String browserFilesSummary(String name, num folders, num files) {
    return '$name · $folders 个文件夹 · $files 个文件';
  }

  @override
  String get browserUseSystemPicker => '使用系统选择器';

  @override
  String get browserHideHidden => '隐藏隐藏文件';

  @override
  String get browserShowHidden => '显示隐藏文件';

  @override
  String browserReadFailed(String error) {
    return '读取文件夹失败：$error';
  }

  @override
  String get browserRoot => '根目录';

  @override
  String get browserPermTitle => '应用内浏览需要文件权限';

  @override
  String get browserPermBody => '授予“所有文件访问权限”后即可像文件管理器一样直接浏览并选择文件，无需经过系统文件选择器。';

  @override
  String get browserGrant => '去授权';

  @override
  String get browserReadingFolderSem => '正在读取文件夹';

  @override
  String get browserReadingFolder => '正在读取文件夹…';

  @override
  String get browserCannotRead => '无法读取此文件夹';

  @override
  String get browserBackToRoot => '回到根目录';

  @override
  String get browserSystemPicker => '系统选择器';

  @override
  String get browserNoSubfolders => '这里没有子文件夹';

  @override
  String get browserFolderEmpty => '这个文件夹是空的';

  @override
  String get browserEmptyHint => '可以使用上方按钮返回上一级或切换存储位置。';

  @override
  String get browserFolders => '文件夹';

  @override
  String get browserFiles => '文件';

  @override
  String browserFileCount(num count) {
    return '$count 个';
  }

  @override
  String get browserParentFolder => '上一级';

  @override
  String get browserSelectedNone => '尚未选择';

  @override
  String browserSelectedCount(num count) {
    return '已选 $count 项';
  }

  @override
  String get browserCurrentFolder => '当前文件夹';

  @override
  String get browserTapToSelect => '点击文件进行选择';

  @override
  String get browserTapToDeselect => '再次点击可取消选择';

  @override
  String get browserSelectFolder => '选择此文件夹';

  @override
  String get browserTypeZstd => 'Zstandard 归档';

  @override
  String get browserTypeImage => '图片';

  @override
  String get browserTypeAudio => '音频';

  @override
  String get browserTypeVideo => '视频';

  @override
  String get browserTypeArchive => '压缩包';

  @override
  String get browserTypePdf => 'PDF 文档';

  @override
  String get browserTypeApk => '安装包';

  @override
  String get browserTypeDocument => '文档';

  @override
  String get browserTypeFile => '文件';

  @override
  String get advTitle => '高级压缩参数';

  @override
  String get advSubtitle => '精细控制 Zstandard 编码器行为';

  @override
  String get advReset => '恢复推荐';

  @override
  String get advGroupBasic => '基础';

  @override
  String get advChecksum => '内容校验和';

  @override
  String get advChecksumDesc => '在帧尾写入 xxHash64 校验和，解压时自动校验完整性；会略微增加体积';

  @override
  String get advThreads => '线程数';

  @override
  String get advThreadsSingle => '1（单线程）';

  @override
  String advThreadsValue(num count) {
    return '$count 线程';
  }

  @override
  String get advThreadsDesc => '按数据块并行压缩，通常更快；小文件收益有限';

  @override
  String get advIncludeHidden => '包含隐藏文件';

  @override
  String get advIncludeHiddenDesc => '打包文件夹时包含以 . 开头的文件与目录（仅 TAR 归档生效）';

  @override
  String get advGroupLdm => '长距离匹配（LDM）';

  @override
  String get advLdmEnable => '启用长距离匹配';

  @override
  String get advLdmEnableDesc => '跨越大文件距离寻找重复数据，适合大归档或重复内容较多的数据；会占用更多内存';

  @override
  String get advLdmWindowLog => 'LDM 窗口日志';

  @override
  String advWindowValue(num log, String size) {
    return '$log · $size 窗口';
  }

  @override
  String get advLdmWindowDesc => '更大的窗口能发现更远的重复，但需要更多内存';

  @override
  String get advGroupWindow => '窗口与策略';

  @override
  String get advWindowLog => '窗口日志（windowLog）';

  @override
  String get advWindowLogDesc => '默认由压缩等级自动决定；手动设置后固定匹配窗口大小';

  @override
  String get advStrategy => '压缩策略';

  @override
  String get advMatchStrategy => '匹配策略';

  @override
  String get advExpert => '专家调优';

  @override
  String get advExpertSub => '手动覆盖哈希、搜索等内部参数';

  @override
  String get advHashLog => '哈希日志（hashLog）';

  @override
  String get advHashLogDesc => '哈希表大小，越大越容易找到长匹配';

  @override
  String get advChainLog => '链日志（chainLog）';

  @override
  String get advChainLogDesc => '匹配链大小，影响搜索深度与内存占用';

  @override
  String get advSearchLog => '搜索日志（searchLog）';

  @override
  String get advSearchLogDesc => '每步搜索的尝试次数，越大越慢但压缩率更高';

  @override
  String get advMinMatch => '最小匹配（minMatch）';

  @override
  String get advMinMatchDesc => '允许的最小匹配长度，3–7';

  @override
  String get advTargetLength => '目标长度（targetLength）';

  @override
  String get advTargetLengthDesc => '快速策略下提前结束匹配的长度，越大压缩率略高';

  @override
  String advTargetLengthValue(num value) {
    return '$value 字节';
  }

  @override
  String get advExpertNote => '默认值因压缩等级而异。除非明确知道需要调什么，否则建议保持关闭。';

  @override
  String get advDictTitle => '压缩字典';

  @override
  String get advDictNone => '未使用字典（可选）';

  @override
  String get advDictNote => '压缩字典可提升小文件的压缩率；解压时必须使用同一份字典。字典不会写入归档文件。';

  @override
  String get resultCompressDone => '压缩完成';

  @override
  String resultGrew(String percent) {
    return '体积增加 $percent';
  }

  @override
  String resultSaved(String percent) {
    return '节省 $percent';
  }

  @override
  String get resultOriginal => '原始';

  @override
  String get resultOriginalSize => '原始大小';

  @override
  String get resultCompressed => '压缩后';

  @override
  String get resultElapsed => '用时';

  @override
  String get resultAvgSpeed => '平均速度';

  @override
  String get resultArchiveInfo => '归档信息';

  @override
  String resultLevel(num level) {
    return '等级 $level';
  }

  @override
  String resultFilesDirs(num files, num dirs) {
    return '$files 文件 · $dirs 目录';
  }

  @override
  String get resultSingleFrame => '单帧流式压缩';

  @override
  String get resultSavedLocation => '保存位置';

  @override
  String get resultCopiedPath => '已复制保存路径';

  @override
  String get resultExtractDone => '解压完成';

  @override
  String resultExtractedTo(String path) {
    return '已解压到 $path';
  }

  @override
  String get resultFilesExtracted => '文件已解压';

  @override
  String resultFilesCount(num count) {
    return '$count 个';
  }

  @override
  String get resultExtractedFiles => '解压文件';

  @override
  String get resultExtractedSize => '解压后大小';

  @override
  String get resultArchiveSize => '归档大小';

  @override
  String resultSkippedArchives(num count) {
    return '按策略跳过 $count 个归档';
  }

  @override
  String resultSkippedEntries(num count) {
    return '跳过 $count 个同名、不安全或不支持的条目';
  }

  @override
  String get resultOutputs => '输出内容';

  @override
  String resultOutputsSub(num archives, num count) {
    return '$archives 个归档 · $count 个输出位置';
  }

  @override
  String get resultOutputFallback => '输出';

  @override
  String resultOutputDirMeta(num files, String size, String path) {
    return '$files 个文件 · $size · $path';
  }

  @override
  String get progressPreparing => '准备中';

  @override
  String get progressTaskSem => '任务进度';

  @override
  String get progressPrepareCompress => '准备压缩参数';

  @override
  String get progressPrepareExtract => '准备解压归档';

  @override
  String get progressCalculatingTotal => '正在计算总量…';

  @override
  String get progressSpeed => '速度';

  @override
  String get progressEta => '预计剩余';

  @override
  String get progressCalculating => '计算中';

  @override
  String get progressWritten => '已写入';

  @override
  String get progressExtractProgress => '解压进度';

  @override
  String get progressNote => '压缩与解压都在本机后台线程执行。关闭此面板不会中断任务，可从底部进度胶囊重新打开。';

  @override
  String get progressCancelling => '正在取消…';

  @override
  String get progressCancelTask => '取消任务';

  @override
  String get progressTaskActiveSem => '任务进行中';

  @override
  String get phasePreparing => '正在准备';

  @override
  String get phaseScanning => '正在准备文件';

  @override
  String get phaseCompressing => '正在压缩';

  @override
  String get phaseExtracting => '正在解压';

  @override
  String get phaseFinalizing => '正在写入';

  @override
  String get phaseDone => '已完成';

  @override
  String get phaseCancelled => '已取消';

  @override
  String get phaseIdle => '空闲';

  @override
  String progressFoundFiles(num count) {
    return '已发现 $count 个文件';
  }

  @override
  String get speedTitle => '开启高速模式';

  @override
  String get speedDesc =>
      '授予“所有文件访问权限”后直接读写文件，压缩速度可提升 10 倍以上；未授权时自动回退到系统选择器通道。';

  @override
  String fmtDurationMs(num ms) {
    return '$ms 毫秒';
  }

  @override
  String fmtDurationSeconds(String seconds) {
    return '$seconds 秒';
  }

  @override
  String fmtDurationMinutes(num minutes, num seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String fmtDurationHours(num hours, num minutes) {
    return '$hours 小时 $minutes 分';
  }

  @override
  String get fmtEtaCalculating => '计算中';

  @override
  String get fmtEtaUnderOneSecond => '不到 1 秒';

  @override
  String fmtEtaAbout(String duration) {
    return '约 $duration';
  }

  @override
  String fmtToday(String time) {
    return '今天 $time';
  }

  @override
  String fmtYesterday(String time) {
    return '昨天 $time';
  }

  @override
  String fmtMonthDay(num month, num day, String time) {
    return '$month月$day日 $time';
  }

  @override
  String fmtYearMonthDay(num year, num month, num day, String time) {
    return '$year年$month月$day日 $time';
  }

  @override
  String get nativeBusy => '已有任务正在进行，请等待完成或取消';

  @override
  String get nativeCancelled => '已取消';

  @override
  String get nativeOperationFailed => '操作失败';

  @override
  String get nativeUnavailable => '本地引擎不可用（仅支持 Android 设备）';

  @override
  String get nativeNoInput => '还没有选择任何文件';

  @override
  String get nativeNoArchive => '还没有选择归档文件';

  @override
  String get nativeNothingToCompress => '没有可压缩的内容';

  @override
  String get nativeNotZstd => '这不是有效的 Zstandard 文件（缺少 zstd 魔数）';

  @override
  String get nativeChecksumMismatch => '内容校验和不匹配，归档可能已损坏';

  @override
  String get nativeDictMismatch => '字典不匹配或缺失，请选择正确的字典';

  @override
  String get nativeOutOfMemory => '内存不足：请降低压缩等级、线程数或窗口日志后重试';

  @override
  String get nativeDictTooLarge => '字典文件过大（上限 16 MB）';

  @override
  String get nativeDictEmpty => '字典文件为空';

  @override
  String get nativeNeedAllFiles => '需要“所有文件访问权限”才能在应用内浏览文件';

  @override
  String get nativeFolderMissing => '文件夹不存在';

  @override
  String get nativeNotAFolder => '不是有效的文件夹';

  @override
  String get nativeFolderPermission => '无法读取文件夹（权限不足）';

  @override
  String get nativeCannotAccessFolder => '无法访问所选文件夹，请重新选择';

  @override
  String get nativeImageDecode => '无法解码所选图片';

  @override
  String get nativeBgSaveFailed => '保存背景图失败';

  @override
  String nativeReadFolderFailed(String error) {
    return '读取文件夹失败：$error';
  }

  @override
  String get nativeCannotOpenFile => '无法打开文件';

  @override
  String nativeCannotReadFile(String error) {
    return '无法读取文件：$error';
  }

  @override
  String get nativeCannotAccessSaveLocation => '无法访问所选保存位置';

  @override
  String get nativeCannotWriteLocation => '无法写入所选保存位置，请重新选择文件夹';

  @override
  String nativeCannotCreate(String kind, String name) {
    return '无法创建$kind：$name';
  }

  @override
  String nativeCannotWriteFile(String error) {
    return '无法写入文件：$error';
  }

  @override
  String nativeArchiveFormatError(String error) {
    return '归档格式错误：$error';
  }

  @override
  String nativeZstdFailed(String error) {
    return 'Zstandard 处理失败：$error';
  }

  @override
  String nativeIoFailed(String error) {
    return '读写失败：$error';
  }

  @override
  String get nativeInvalidData => 'Zstandard 数据无效或已损坏';

  @override
  String get nativeUnknownError => '未知错误';

  @override
  String get nativeCheckStorage => '请检查存储空间';

  @override
  String get nativeDataCorrupted => '数据已损坏';

  @override
  String get nativePermissionDenied => '权限不足';

  @override
  String get nativeStorageOrPermission => '存储空间不足或权限不足';

  @override
  String get storageInternal => '内部存储';

  @override
  String get storageDownloads => '下载';

  @override
  String get storageDocuments => '文档';

  @override
  String get storageAppFolder => '应用目录';

  @override
  String storageCard(String id) {
    return '存储卡 $id';
  }

  @override
  String get storageGeneric => '存储';

  @override
  String get nativeKindFolder => '目录';

  @override
  String get nativeKindFile => '文件';

  @override
  String get nativeTarTruncated => 'tar 数据不完整';

  @override
  String get nativeTarHeaderIncomplete => 'tar 头部不完整';

  @override
  String get nativeTarHeaderChecksum => 'tar 头部校验和错误';

  @override
  String get nativeTarExtHeaderTooLarge => 'tar 扩展头过大';

  @override
  String get nativeTarInputEnded => '输入文件在写入归档时提前结束';

  @override
  String nativeInitFailed(String error) {
    return '无法初始化解压器：$error';
  }
}
