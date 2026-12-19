import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('zh'),
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh', 'MS'),
  ];

  /// No description provided for @navCompress.
  ///
  /// In zh, this message translates to:
  /// **'压缩'**
  String get navCompress;

  /// No description provided for @navExtract.
  ///
  /// In zh, this message translates to:
  /// **'解压'**
  String get navExtract;

  /// No description provided for @navHistory.
  ///
  /// In zh, this message translates to:
  /// **'记录'**
  String get navHistory;

  /// No description provided for @navAppearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get navAppearance;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonClear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get commonClear;

  /// No description provided for @commonDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get commonDone;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get commonBack;

  /// No description provided for @commonRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get commonRemove;

  /// No description provided for @commonChange.
  ///
  /// In zh, this message translates to:
  /// **'更改'**
  String get commonChange;

  /// No description provided for @commonSelect.
  ///
  /// In zh, this message translates to:
  /// **'选择'**
  String get commonSelect;

  /// No description provided for @commonCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get commonCopy;

  /// No description provided for @commonOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开'**
  String get commonOpen;

  /// No description provided for @commonShare.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get commonShare;

  /// No description provided for @commonAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get commonAdd;

  /// No description provided for @commonYes.
  ///
  /// In zh, this message translates to:
  /// **'是'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In zh, this message translates to:
  /// **'否'**
  String get commonNo;

  /// No description provided for @commonMore.
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get commonMore;

  /// No description provided for @commonFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get commonFile;

  /// No description provided for @commonFolder.
  ///
  /// In zh, this message translates to:
  /// **'文件夹'**
  String get commonFolder;

  /// No description provided for @commonDictionary.
  ///
  /// In zh, this message translates to:
  /// **'字典'**
  String get commonDictionary;

  /// No description provided for @commonChecksumOn.
  ///
  /// In zh, this message translates to:
  /// **'校验和开'**
  String get commonChecksumOn;

  /// No description provided for @commonChecksumOff.
  ///
  /// In zh, this message translates to:
  /// **'校验和关'**
  String get commonChecksumOff;

  /// No description provided for @commonLdm.
  ///
  /// In zh, this message translates to:
  /// **'LDM'**
  String get commonLdm;

  /// No description provided for @commonAppearanceTooltip.
  ///
  /// In zh, this message translates to:
  /// **'外观与主题'**
  String get commonAppearanceTooltip;

  /// No description provided for @commonResetLocationTooltip.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认位置'**
  String get commonResetLocationTooltip;

  /// No description provided for @commonDefaultOutputLocation.
  ///
  /// In zh, this message translates to:
  /// **'应用目录/Zstify'**
  String get commonDefaultOutputLocation;

  /// No description provided for @commonCustomFolder.
  ///
  /// In zh, this message translates to:
  /// **'自定义文件夹'**
  String get commonCustomFolder;

  /// No description provided for @compressSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'Zstandard 压缩工坊'**
  String get compressSubtitle;

  /// No description provided for @compressPickFilesTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择要压缩的文件'**
  String get compressPickFilesTitle;

  /// No description provided for @compressPickFolderTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择要压缩的文件夹'**
  String get compressPickFolderTitle;

  /// No description provided for @compressAlreadyListed.
  ///
  /// In zh, this message translates to:
  /// **'这些内容已经在列表中了'**
  String get compressAlreadyListed;

  /// No description provided for @compressPickOutputTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择保存位置'**
  String get compressPickOutputTitle;

  /// No description provided for @compressBusy.
  ///
  /// In zh, this message translates to:
  /// **'已有任务正在进行，请稍候'**
  String get compressBusy;

  /// No description provided for @compressCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消压缩'**
  String get compressCancelled;

  /// No description provided for @compressFailed.
  ///
  /// In zh, this message translates to:
  /// **'压缩失败：{error}'**
  String compressFailed(String error);

  /// No description provided for @compressEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择要压缩的内容'**
  String get compressEmptyTitle;

  /// No description provided for @compressEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'文件直接压缩为 .zst，文件夹会打包为 .tar.zst'**
  String get compressEmptyBody;

  /// No description provided for @compressChooseFiles.
  ///
  /// In zh, this message translates to:
  /// **'选择文件'**
  String get compressChooseFiles;

  /// No description provided for @compressChooseFolder.
  ///
  /// In zh, this message translates to:
  /// **'选择文件夹'**
  String get compressChooseFolder;

  /// No description provided for @compressQueueTitle.
  ///
  /// In zh, this message translates to:
  /// **'待压缩内容'**
  String get compressQueueTitle;

  /// No description provided for @compressItemCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 项'**
  String compressItemCount(num count);

  /// No description provided for @compressExpandAll.
  ///
  /// In zh, this message translates to:
  /// **'展开全部 {count} 项'**
  String compressExpandAll(num count);

  /// No description provided for @compressCollapse.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get compressCollapse;

  /// No description provided for @compressAddFiles.
  ///
  /// In zh, this message translates to:
  /// **'添加文件'**
  String get compressAddFiles;

  /// No description provided for @compressAddFolder.
  ///
  /// In zh, this message translates to:
  /// **'添加文件夹'**
  String get compressAddFolder;

  /// No description provided for @compressSingleFileHint.
  ///
  /// In zh, this message translates to:
  /// **'将直接压缩为单个 .zst 文件'**
  String get compressSingleFileHint;

  /// No description provided for @compressArchiveHint.
  ///
  /// In zh, this message translates to:
  /// **'将打包为 TAR 归档并使用 Zstandard 压缩'**
  String get compressArchiveHint;

  /// No description provided for @compressLevelTitle.
  ///
  /// In zh, this message translates to:
  /// **'压缩等级'**
  String get compressLevelTitle;

  /// No description provided for @compressLevelSliderLabel.
  ///
  /// In zh, this message translates to:
  /// **'等级 {level}'**
  String compressLevelSliderLabel(num level);

  /// No description provided for @compressLevelHint.
  ///
  /// In zh, this message translates to:
  /// **'等级 1–22，越高体积越小、耗时越长。'**
  String get compressLevelHint;

  /// No description provided for @compressHighLevelWarning.
  ///
  /// In zh, this message translates to:
  /// **'等级 19 以上会显著变慢并占用更多内存，建议仅用于大文件。'**
  String get compressHighLevelWarning;

  /// No description provided for @compressOptionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'压缩选项'**
  String get compressOptionsTitle;

  /// No description provided for @compressAdvanced.
  ///
  /// In zh, this message translates to:
  /// **'高级参数'**
  String get compressAdvanced;

  /// No description provided for @compressStrategyPill.
  ///
  /// In zh, this message translates to:
  /// **'策略 {strategy}'**
  String compressStrategyPill(String strategy);

  /// No description provided for @compressWindowPill.
  ///
  /// In zh, this message translates to:
  /// **'窗口 {log}'**
  String compressWindowPill(num log);

  /// No description provided for @compressOutputName.
  ///
  /// In zh, this message translates to:
  /// **'输出文件名'**
  String get compressOutputName;

  /// No description provided for @compressSaveTo.
  ///
  /// In zh, this message translates to:
  /// **'保存到'**
  String get compressSaveTo;

  /// No description provided for @compressStart.
  ///
  /// In zh, this message translates to:
  /// **'开始压缩'**
  String get compressStart;

  /// No description provided for @compressPrivacyNote.
  ///
  /// In zh, this message translates to:
  /// **'全部在本机处理，不联网、不上传文件'**
  String get compressPrivacyNote;

  /// No description provided for @levelBolt.
  ///
  /// In zh, this message translates to:
  /// **'极速'**
  String get levelBolt;

  /// No description provided for @levelFast.
  ///
  /// In zh, this message translates to:
  /// **'快速'**
  String get levelFast;

  /// No description provided for @levelBalanced.
  ///
  /// In zh, this message translates to:
  /// **'均衡'**
  String get levelBalanced;

  /// No description provided for @levelHigh.
  ///
  /// In zh, this message translates to:
  /// **'高压缩'**
  String get levelHigh;

  /// No description provided for @levelExtreme.
  ///
  /// In zh, this message translates to:
  /// **'极致'**
  String get levelExtreme;

  /// No description provided for @levelInsane.
  ///
  /// In zh, this message translates to:
  /// **'疯狂'**
  String get levelInsane;

  /// No description provided for @levelBoltDesc.
  ///
  /// In zh, this message translates to:
  /// **'速度优先'**
  String get levelBoltDesc;

  /// No description provided for @levelFastDesc.
  ///
  /// In zh, this message translates to:
  /// **'日常首选'**
  String get levelFastDesc;

  /// No description provided for @levelBalancedDesc.
  ///
  /// In zh, this message translates to:
  /// **'体积与速度平衡'**
  String get levelBalancedDesc;

  /// No description provided for @levelHighDesc.
  ///
  /// In zh, this message translates to:
  /// **'更小体积'**
  String get levelHighDesc;

  /// No description provided for @levelExtremeDesc.
  ///
  /// In zh, this message translates to:
  /// **'较慢，换更小体积'**
  String get levelExtremeDesc;

  /// No description provided for @levelInsaneDesc.
  ///
  /// In zh, this message translates to:
  /// **'追求压缩极限'**
  String get levelInsaneDesc;

  /// No description provided for @extractTitle.
  ///
  /// In zh, this message translates to:
  /// **'解压归档'**
  String get extractTitle;

  /// No description provided for @extractSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'Zstandard 单文件与 TAR 归档'**
  String get extractSubtitle;

  /// No description provided for @extractPickArchivesTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择归档'**
  String get extractPickArchivesTitle;

  /// No description provided for @extractAlreadyListed.
  ///
  /// In zh, this message translates to:
  /// **'这些归档已经在列表中了'**
  String get extractAlreadyListed;

  /// No description provided for @extractPickDictionaryTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择字典'**
  String get extractPickDictionaryTitle;

  /// No description provided for @extractPickOutputTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择解压位置'**
  String get extractPickOutputTitle;

  /// No description provided for @extractCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消解压'**
  String get extractCancelled;

  /// No description provided for @extractFailed.
  ///
  /// In zh, this message translates to:
  /// **'解压失败：{error}'**
  String extractFailed(String error);

  /// No description provided for @extractEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'打开 .zst 或 .tar.zst 归档'**
  String get extractEmptyTitle;

  /// No description provided for @extractEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'支持 .zst 与 .tar.zst，可一次解压多个'**
  String get extractEmptyBody;

  /// No description provided for @extractQueueTitle.
  ///
  /// In zh, this message translates to:
  /// **'待解压归档'**
  String get extractQueueTitle;

  /// No description provided for @extractArchiveCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String extractArchiveCount(num count);

  /// No description provided for @extractAddArchive.
  ///
  /// In zh, this message translates to:
  /// **'添加归档'**
  String get extractAddArchive;

  /// No description provided for @extractTapHint.
  ///
  /// In zh, this message translates to:
  /// **'轻点归档可查看归档结构、文件内容与解压预览'**
  String get extractTapHint;

  /// No description provided for @extractOptionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'解压选项'**
  String get extractOptionsTitle;

  /// No description provided for @extractConflictLabel.
  ///
  /// In zh, this message translates to:
  /// **'同名文件处理'**
  String get extractConflictLabel;

  /// No description provided for @extractDictionaryTitle.
  ///
  /// In zh, this message translates to:
  /// **'解压字典'**
  String get extractDictionaryTitle;

  /// No description provided for @extractDictionarySelected.
  ///
  /// In zh, this message translates to:
  /// **'已选择字典'**
  String get extractDictionarySelected;

  /// No description provided for @extractDictionaryNone.
  ///
  /// In zh, this message translates to:
  /// **'未使用字典（字典压缩的归档需要）'**
  String get extractDictionaryNone;

  /// No description provided for @extractRemoveDictionary.
  ///
  /// In zh, this message translates to:
  /// **'移除字典'**
  String get extractRemoveDictionary;

  /// No description provided for @extractTo.
  ///
  /// In zh, this message translates to:
  /// **'解压到'**
  String get extractTo;

  /// No description provided for @extractStart.
  ///
  /// In zh, this message translates to:
  /// **'开始解压'**
  String get extractStart;

  /// No description provided for @extractSafetyNote.
  ///
  /// In zh, this message translates to:
  /// **'校验和自动验证，不安全条目会被跳过'**
  String get extractSafetyNote;

  /// No description provided for @conflictRename.
  ///
  /// In zh, this message translates to:
  /// **'自动重命名'**
  String get conflictRename;

  /// No description provided for @conflictRenameDesc.
  ///
  /// In zh, this message translates to:
  /// **'保留两份文件，新文件追加序号'**
  String get conflictRenameDesc;

  /// No description provided for @conflictOverwrite.
  ///
  /// In zh, this message translates to:
  /// **'覆盖'**
  String get conflictOverwrite;

  /// No description provided for @conflictOverwriteDesc.
  ///
  /// In zh, this message translates to:
  /// **'用解压结果替换同名文件'**
  String get conflictOverwriteDesc;

  /// No description provided for @conflictSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过'**
  String get conflictSkip;

  /// No description provided for @conflictSkipDesc.
  ///
  /// In zh, this message translates to:
  /// **'保留已有文件，不写入同名项'**
  String get conflictSkipDesc;

  /// No description provided for @historyTitle.
  ///
  /// In zh, this message translates to:
  /// **'操作记录'**
  String get historyTitle;

  /// No description provided for @historySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'最近的压缩与解压足迹'**
  String get historySubtitle;

  /// No description provided for @historyClearTitle.
  ///
  /// In zh, this message translates to:
  /// **'清空全部记录？'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In zh, this message translates to:
  /// **'这会删除所有压缩与解压记录，不会删除实际文件。'**
  String get historyClearBody;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有记录'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'完成一次压缩或解压后，会在这里留下足迹'**
  String get historyEmptyBody;

  /// No description provided for @historyReportTitle.
  ///
  /// In zh, this message translates to:
  /// **'压缩成绩单'**
  String get historyReportTitle;

  /// No description provided for @historyTotalSaved.
  ///
  /// In zh, this message translates to:
  /// **'累计节省'**
  String get historyTotalSaved;

  /// No description provided for @historyAvgRatio.
  ///
  /// In zh, this message translates to:
  /// **'平均压缩比'**
  String get historyAvgRatio;

  /// No description provided for @historyTotalOps.
  ///
  /// In zh, this message translates to:
  /// **'操作次数'**
  String get historyTotalOps;

  /// No description provided for @historySaved.
  ///
  /// In zh, this message translates to:
  /// **'节省 {percent}'**
  String historySaved(String percent);

  /// No description provided for @historyIncreased.
  ///
  /// In zh, this message translates to:
  /// **'增加 {percent}'**
  String historyIncreased(String percent);

  /// No description provided for @historyExtractedItems.
  ///
  /// In zh, this message translates to:
  /// **'解压 {count} 项'**
  String historyExtractedItems(num count);

  /// No description provided for @historyMetricOriginal.
  ///
  /// In zh, this message translates to:
  /// **'原始大小'**
  String get historyMetricOriginal;

  /// No description provided for @historyMetricCompressed.
  ///
  /// In zh, this message translates to:
  /// **'压缩后'**
  String get historyMetricCompressed;

  /// No description provided for @historyMetricRatio.
  ///
  /// In zh, this message translates to:
  /// **'压缩比'**
  String get historyMetricRatio;

  /// No description provided for @historyMetricSaved.
  ///
  /// In zh, this message translates to:
  /// **'节省空间'**
  String get historyMetricSaved;

  /// No description provided for @historyMetricElapsed.
  ///
  /// In zh, this message translates to:
  /// **'用时'**
  String get historyMetricElapsed;

  /// No description provided for @historyMetricArchiveType.
  ///
  /// In zh, this message translates to:
  /// **'归档结构'**
  String get historyMetricArchiveType;

  /// No description provided for @historyMetricArchiveSize.
  ///
  /// In zh, this message translates to:
  /// **'归档大小'**
  String get historyMetricArchiveSize;

  /// No description provided for @historyMetricExtracted.
  ///
  /// In zh, this message translates to:
  /// **'解压后'**
  String get historyMetricExtracted;

  /// No description provided for @historyMetricOutputCount.
  ///
  /// In zh, this message translates to:
  /// **'输出数量'**
  String get historyMetricOutputCount;

  /// No description provided for @historyMetricResultType.
  ///
  /// In zh, this message translates to:
  /// **'结果类型'**
  String get historyMetricResultType;

  /// No description provided for @historyRecordCompress.
  ///
  /// In zh, this message translates to:
  /// **'压缩记录'**
  String get historyRecordCompress;

  /// No description provided for @historyRecordExtract.
  ///
  /// In zh, this message translates to:
  /// **'解压记录'**
  String get historyRecordExtract;

  /// No description provided for @historyRecordHeader.
  ///
  /// In zh, this message translates to:
  /// **'{type} · {time}'**
  String historyRecordHeader(String type, String time);

  /// No description provided for @historySavedLocation.
  ///
  /// In zh, this message translates to:
  /// **'保存位置'**
  String get historySavedLocation;

  /// No description provided for @historyCopyPath.
  ///
  /// In zh, this message translates to:
  /// **'复制路径'**
  String get historyCopyPath;

  /// No description provided for @historyPathCopied.
  ///
  /// In zh, this message translates to:
  /// **'路径已复制'**
  String get historyPathCopied;

  /// No description provided for @historyPreviewArchive.
  ///
  /// In zh, this message translates to:
  /// **'预览归档'**
  String get historyPreviewArchive;

  /// No description provided for @historyShareFile.
  ///
  /// In zh, this message translates to:
  /// **'分享文件'**
  String get historyShareFile;

  /// No description provided for @historyOpenFile.
  ///
  /// In zh, this message translates to:
  /// **'打开文件'**
  String get historyOpenFile;

  /// No description provided for @historyDeleteRecord.
  ///
  /// In zh, this message translates to:
  /// **'删除这条记录'**
  String get historyDeleteRecord;

  /// No description provided for @historyCannotShare.
  ///
  /// In zh, this message translates to:
  /// **'无法分享这个文件'**
  String get historyCannotShare;

  /// No description provided for @historyNoAppOpen.
  ///
  /// In zh, this message translates to:
  /// **'没有可打开此文件的应用'**
  String get historyNoAppOpen;

  /// No description provided for @historyShareTitle.
  ///
  /// In zh, this message translates to:
  /// **'分享 {name}'**
  String historyShareTitle(String name);

  /// No description provided for @historyCountItems.
  ///
  /// In zh, this message translates to:
  /// **'{count} 项'**
  String historyCountItems(num count);

  /// No description provided for @historyMultiOutput.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个输出'**
  String historyMultiOutput(num count);

  /// No description provided for @historyExtractDefault.
  ///
  /// In zh, this message translates to:
  /// **'解压结果'**
  String get historyExtractDefault;

  /// No description provided for @historyPathEtc.
  ///
  /// In zh, this message translates to:
  /// **'{path} 等'**
  String historyPathEtc(String path);

  /// No description provided for @historySummaryExtractedFiles.
  ///
  /// In zh, this message translates to:
  /// **'解压 {count} 个文件'**
  String historySummaryExtractedFiles(num count);

  /// No description provided for @historySummaryConflict.
  ///
  /// In zh, this message translates to:
  /// **'冲突策略：{policy}'**
  String historySummaryConflict(String policy);

  /// No description provided for @historySummaryUsedDictionary.
  ///
  /// In zh, this message translates to:
  /// **'使用字典'**
  String get historySummaryUsedDictionary;

  /// No description provided for @historySummarySkippedArchives.
  ///
  /// In zh, this message translates to:
  /// **'跳过 {count} 个归档'**
  String historySummarySkippedArchives(num count);

  /// No description provided for @historySummarySkippedEntries.
  ///
  /// In zh, this message translates to:
  /// **'跳过 {count} 项'**
  String historySummarySkippedEntries(num count);

  /// No description provided for @appearanceTitle.
  ///
  /// In zh, this message translates to:
  /// **'外观与主题'**
  String get appearanceTitle;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'背景图、高斯模糊与 Monet 取色'**
  String get appearanceSubtitle;

  /// No description provided for @appearanceReset.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认外观'**
  String get appearanceReset;

  /// No description provided for @appearanceResetTitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认外观？'**
  String get appearanceResetTitle;

  /// No description provided for @appearanceResetBody.
  ///
  /// In zh, this message translates to:
  /// **'会移除背景图，并恢复预设配色、默认模糊与深色模式跟随系统。'**
  String get appearanceResetBody;

  /// No description provided for @appearanceRestored.
  ///
  /// In zh, this message translates to:
  /// **'已恢复默认外观'**
  String get appearanceRestored;

  /// No description provided for @appearanceImageUnreadable.
  ///
  /// In zh, this message translates to:
  /// **'无法读取所选图片'**
  String get appearanceImageUnreadable;

  /// No description provided for @appearanceBgApplied.
  ///
  /// In zh, this message translates to:
  /// **'已应用背景图，并按 Monet 自动取色'**
  String get appearanceBgApplied;

  /// No description provided for @appearanceBgAppliedNoColor.
  ///
  /// In zh, this message translates to:
  /// **'已应用背景图，但未能提取主题色'**
  String get appearanceBgAppliedNoColor;

  /// No description provided for @appearanceBgRemoved.
  ///
  /// In zh, this message translates to:
  /// **'已移除背景图'**
  String get appearanceBgRemoved;

  /// No description provided for @appearancePickBgFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先选择一张背景图'**
  String get appearancePickBgFirst;

  /// No description provided for @appearanceRecolored.
  ///
  /// In zh, this message translates to:
  /// **'已从背景图重新取色'**
  String get appearanceRecolored;

  /// No description provided for @appearanceExtractFailed.
  ///
  /// In zh, this message translates to:
  /// **'未能从背景图中提取主题色'**
  String get appearanceExtractFailed;

  /// No description provided for @appearanceDynamicUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前设备不支持系统动态取色（需要 Android 12 及以上）'**
  String get appearanceDynamicUnsupported;

  /// No description provided for @appearancePickBgForMonet.
  ///
  /// In zh, this message translates to:
  /// **'请先选择一张背景图，Monet 会从图中提取主题色'**
  String get appearancePickBgForMonet;

  /// No description provided for @appearanceSectionBackground.
  ///
  /// In zh, this message translates to:
  /// **'背景图'**
  String get appearanceSectionBackground;

  /// No description provided for @appearanceSectionBackgroundSub.
  ///
  /// In zh, this message translates to:
  /// **'自定义背景与实时高斯模糊'**
  String get appearanceSectionBackgroundSub;

  /// No description provided for @appearanceSectionColor.
  ///
  /// In zh, this message translates to:
  /// **'主题颜色'**
  String get appearanceSectionColor;

  /// No description provided for @appearanceSectionColorSub.
  ///
  /// In zh, this message translates to:
  /// **'从背景图提取 Monet 配色，或选择预设与系统动态色'**
  String get appearanceSectionColorSub;

  /// No description provided for @appearanceSectionDark.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get appearanceSectionDark;

  /// No description provided for @appearanceSectionDarkSub.
  ///
  /// In zh, this message translates to:
  /// **'浅色、深色或跟随系统'**
  String get appearanceSectionDarkSub;

  /// No description provided for @appearanceSectionLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get appearanceSectionLanguage;

  /// No description provided for @appearanceSectionLanguageSub.
  ///
  /// In zh, this message translates to:
  /// **'界面显示语言'**
  String get appearanceSectionLanguageSub;

  /// No description provided for @appearanceSectionAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get appearanceSectionAbout;

  /// No description provided for @appearanceSectionAboutSub.
  ///
  /// In zh, this message translates to:
  /// **'引擎版本与应用信息'**
  String get appearanceSectionAboutSub;

  /// No description provided for @appearancePreviewLive.
  ///
  /// In zh, this message translates to:
  /// **'实时预览'**
  String get appearancePreviewLive;

  /// No description provided for @appearancePreviewMeta.
  ///
  /// In zh, this message translates to:
  /// **'模糊 {blur} σ · 暗化 {dim}% · {source}'**
  String appearancePreviewMeta(String blur, String dim, String source);

  /// No description provided for @appearanceSourceWallpaper.
  ///
  /// In zh, this message translates to:
  /// **'背景图'**
  String get appearanceSourceWallpaper;

  /// No description provided for @appearanceSourceGradient.
  ///
  /// In zh, this message translates to:
  /// **'主题渐变'**
  String get appearanceSourceGradient;

  /// No description provided for @appearanceSampleButton.
  ///
  /// In zh, this message translates to:
  /// **'示例按钮'**
  String get appearanceSampleButton;

  /// No description provided for @appearanceSecondaryAction.
  ///
  /// In zh, this message translates to:
  /// **'次要操作'**
  String get appearanceSecondaryAction;

  /// No description provided for @appearanceBgAppliedTitle.
  ///
  /// In zh, this message translates to:
  /// **'已应用自定义背景'**
  String get appearanceBgAppliedTitle;

  /// No description provided for @appearanceBgAppliedDesc.
  ///
  /// In zh, this message translates to:
  /// **'背景图已复制到应用私有目录，模糊与暗化实时渲染'**
  String get appearanceBgAppliedDesc;

  /// No description provided for @appearanceBgNoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'未选择背景图'**
  String get appearanceBgNoneTitle;

  /// No description provided for @appearanceBgNoneDesc.
  ///
  /// In zh, this message translates to:
  /// **'默认使用主题色渐变背景'**
  String get appearanceBgNoneDesc;

  /// No description provided for @appearanceChangeImage.
  ///
  /// In zh, this message translates to:
  /// **'更换图片'**
  String get appearanceChangeImage;

  /// No description provided for @appearanceChooseImage.
  ///
  /// In zh, this message translates to:
  /// **'选择图片'**
  String get appearanceChooseImage;

  /// No description provided for @appearanceRemoveBg.
  ///
  /// In zh, this message translates to:
  /// **'移除背景'**
  String get appearanceRemoveBg;

  /// No description provided for @appearanceProcessing.
  ///
  /// In zh, this message translates to:
  /// **'正在处理图片并提取主题色…'**
  String get appearanceProcessing;

  /// No description provided for @appearanceBlur.
  ///
  /// In zh, this message translates to:
  /// **'高斯模糊'**
  String get appearanceBlur;

  /// No description provided for @appearanceBlurDesc.
  ///
  /// In zh, this message translates to:
  /// **'实时模糊背景图，0 为关闭'**
  String get appearanceBlurDesc;

  /// No description provided for @appearanceDim.
  ///
  /// In zh, this message translates to:
  /// **'暗化遮罩'**
  String get appearanceDim;

  /// No description provided for @appearanceDimDesc.
  ///
  /// In zh, this message translates to:
  /// **'压暗背景，让文字与卡片更清晰'**
  String get appearanceDimDesc;

  /// No description provided for @appearanceBlurHint.
  ///
  /// In zh, this message translates to:
  /// **'选择背景图后可以调节高斯模糊与暗化。'**
  String get appearanceBlurHint;

  /// No description provided for @appearanceDynamicNote.
  ///
  /// In zh, this message translates to:
  /// **'系统动态取色需要 Android 12 及以上版本。'**
  String get appearanceDynamicNote;

  /// No description provided for @appearanceDynamicBanner.
  ///
  /// In zh, this message translates to:
  /// **'当前配色由系统壁纸动态取色提供（Android 12+ Material You）。选择「背景取色」或「预设色」可自定义风格与对比度。'**
  String get appearanceDynamicBanner;

  /// No description provided for @appearanceColorStyle.
  ///
  /// In zh, this message translates to:
  /// **'配色风格'**
  String get appearanceColorStyle;

  /// No description provided for @appearanceStyleDisabledNote.
  ///
  /// In zh, this message translates to:
  /// **'系统动态取色下，配色风格与对比度由系统决定。'**
  String get appearanceStyleDisabledNote;

  /// No description provided for @appearanceContrast.
  ///
  /// In zh, this message translates to:
  /// **'对比度'**
  String get appearanceContrast;

  /// No description provided for @appearancePresetSeed.
  ///
  /// In zh, this message translates to:
  /// **'预设种子色'**
  String get appearancePresetSeed;

  /// No description provided for @appearanceMonetTitle.
  ///
  /// In zh, this message translates to:
  /// **'Monet 主题色'**
  String get appearanceMonetTitle;

  /// No description provided for @appearanceMonetSeed.
  ///
  /// In zh, this message translates to:
  /// **'种子色 {color} · 从背景图自动提取'**
  String appearanceMonetSeed(String color);

  /// No description provided for @appearanceMonetNone.
  ///
  /// In zh, this message translates to:
  /// **'还没有从背景图中提取配色'**
  String get appearanceMonetNone;

  /// No description provided for @appearanceExtracting.
  ///
  /// In zh, this message translates to:
  /// **'取色中'**
  String get appearanceExtracting;

  /// No description provided for @appearanceRecolor.
  ///
  /// In zh, this message translates to:
  /// **'重新取色'**
  String get appearanceRecolor;

  /// No description provided for @appearanceMonetHintRefresh.
  ///
  /// In zh, this message translates to:
  /// **'点击「重新取色」从背景图中提取主题色。'**
  String get appearanceMonetHintRefresh;

  /// No description provided for @appearanceMonetHintPick.
  ///
  /// In zh, this message translates to:
  /// **'先选择一张背景图，Monet 会从图中自动取色。'**
  String get appearanceMonetHintPick;

  /// No description provided for @appearanceThemeSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get appearanceThemeSystem;

  /// No description provided for @appearanceThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get appearanceThemeLight;

  /// No description provided for @appearanceThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get appearanceThemeDark;

  /// No description provided for @appearanceAboutApp.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get appearanceAboutApp;

  /// No description provided for @appearanceAboutEngine.
  ///
  /// In zh, this message translates to:
  /// **'压缩引擎'**
  String get appearanceAboutEngine;

  /// No description provided for @appearanceAboutUi.
  ///
  /// In zh, this message translates to:
  /// **'界面'**
  String get appearanceAboutUi;

  /// No description provided for @appearancePrivacy.
  ///
  /// In zh, this message translates to:
  /// **'全部压缩与解压均在本机完成，不联网、不上传文件。'**
  String get appearancePrivacy;

  /// No description provided for @appearanceLicenses.
  ///
  /// In zh, this message translates to:
  /// **'开源许可'**
  String get appearanceLicenses;

  /// No description provided for @appearanceLangSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get appearanceLangSystem;

  /// No description provided for @appearanceLangChinese.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get appearanceLangChinese;

  /// No description provided for @appearanceLangEnglish.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get appearanceLangEnglish;

  /// No description provided for @appearanceLangJapanese.
  ///
  /// In zh, this message translates to:
  /// **'日本語'**
  String get appearanceLangJapanese;

  /// No description provided for @appearanceLangKorean.
  ///
  /// In zh, this message translates to:
  /// **'한국어'**
  String get appearanceLangKorean;

  /// No description provided for @appearanceLangMicrosoft.
  ///
  /// In zh, this message translates to:
  /// **'微软式中文'**
  String get appearanceLangMicrosoft;

  /// No description provided for @colorSourceMonet.
  ///
  /// In zh, this message translates to:
  /// **'背景取色'**
  String get colorSourceMonet;

  /// No description provided for @colorSourceMonetDesc.
  ///
  /// In zh, this message translates to:
  /// **'Monet 算法从背景图提取主题色'**
  String get colorSourceMonetDesc;

  /// No description provided for @colorSourcePreset.
  ///
  /// In zh, this message translates to:
  /// **'预设色'**
  String get colorSourcePreset;

  /// No description provided for @colorSourcePresetDesc.
  ///
  /// In zh, this message translates to:
  /// **'从精选的 Material 种子色中选择'**
  String get colorSourcePresetDesc;

  /// No description provided for @colorSourceDynamic.
  ///
  /// In zh, this message translates to:
  /// **'系统动态'**
  String get colorSourceDynamic;

  /// No description provided for @colorSourceDynamicDesc.
  ///
  /// In zh, this message translates to:
  /// **'跟随 Android 12+ 壁纸动态取色'**
  String get colorSourceDynamicDesc;

  /// No description provided for @variantTonalSpot.
  ///
  /// In zh, this message translates to:
  /// **'色调'**
  String get variantTonalSpot;

  /// No description provided for @variantTonalSpotDesc.
  ///
  /// In zh, this message translates to:
  /// **'经典 Material You 柔和配色'**
  String get variantTonalSpotDesc;

  /// No description provided for @variantExpressive.
  ///
  /// In zh, this message translates to:
  /// **'表现力'**
  String get variantExpressive;

  /// No description provided for @variantExpressiveDesc.
  ///
  /// In zh, this message translates to:
  /// **'色相偏移，活泼有趣'**
  String get variantExpressiveDesc;

  /// No description provided for @variantVibrant.
  ///
  /// In zh, this message translates to:
  /// **'活力'**
  String get variantVibrant;

  /// No description provided for @variantVibrantDesc.
  ///
  /// In zh, this message translates to:
  /// **'高彩度，鲜明大胆'**
  String get variantVibrantDesc;

  /// No description provided for @variantContent.
  ///
  /// In zh, this message translates to:
  /// **'内容'**
  String get variantContent;

  /// No description provided for @variantContentDesc.
  ///
  /// In zh, this message translates to:
  /// **'贴近种子色本身'**
  String get variantContentDesc;

  /// No description provided for @variantFidelity.
  ///
  /// In zh, this message translates to:
  /// **'保真'**
  String get variantFidelity;

  /// No description provided for @variantFidelityDesc.
  ///
  /// In zh, this message translates to:
  /// **'高彩度并保留种子色'**
  String get variantFidelityDesc;

  /// No description provided for @variantNeutral.
  ///
  /// In zh, this message translates to:
  /// **'中性'**
  String get variantNeutral;

  /// No description provided for @variantNeutralDesc.
  ///
  /// In zh, this message translates to:
  /// **'近乎灰调，克制安静'**
  String get variantNeutralDesc;

  /// No description provided for @variantMonochrome.
  ///
  /// In zh, this message translates to:
  /// **'单色'**
  String get variantMonochrome;

  /// No description provided for @variantMonochromeDesc.
  ///
  /// In zh, this message translates to:
  /// **'纯灰度，极简'**
  String get variantMonochromeDesc;

  /// No description provided for @variantRainbow.
  ///
  /// In zh, this message translates to:
  /// **'彩虹'**
  String get variantRainbow;

  /// No description provided for @variantRainbowDesc.
  ///
  /// In zh, this message translates to:
  /// **'跳跃的玩味配色'**
  String get variantRainbowDesc;

  /// No description provided for @variantFruitSalad.
  ///
  /// In zh, this message translates to:
  /// **'果萃'**
  String get variantFruitSalad;

  /// No description provided for @variantFruitSaladDesc.
  ///
  /// In zh, this message translates to:
  /// **'清爽的撞色组合'**
  String get variantFruitSaladDesc;

  /// No description provided for @contrastStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get contrastStandard;

  /// No description provided for @contrastMedium.
  ///
  /// In zh, this message translates to:
  /// **'中等'**
  String get contrastMedium;

  /// No description provided for @contrastHigh.
  ///
  /// In zh, this message translates to:
  /// **'高'**
  String get contrastHigh;

  /// No description provided for @seedIndigo.
  ///
  /// In zh, this message translates to:
  /// **'靛紫'**
  String get seedIndigo;

  /// No description provided for @seedBerry.
  ///
  /// In zh, this message translates to:
  /// **'莓果'**
  String get seedBerry;

  /// No description provided for @seedCoral.
  ///
  /// In zh, this message translates to:
  /// **'珊瑚'**
  String get seedCoral;

  /// No description provided for @seedAmber.
  ///
  /// In zh, this message translates to:
  /// **'琥珀'**
  String get seedAmber;

  /// No description provided for @seedMoss.
  ///
  /// In zh, this message translates to:
  /// **'苔绿'**
  String get seedMoss;

  /// No description provided for @seedTeal.
  ///
  /// In zh, this message translates to:
  /// **'松石'**
  String get seedTeal;

  /// No description provided for @seedOcean.
  ///
  /// In zh, this message translates to:
  /// **'海蓝'**
  String get seedOcean;

  /// No description provided for @seedUltramarine.
  ///
  /// In zh, this message translates to:
  /// **'群青'**
  String get seedUltramarine;

  /// No description provided for @seedViolet.
  ///
  /// In zh, this message translates to:
  /// **'紫罗兰'**
  String get seedViolet;

  /// No description provided for @seedRose.
  ///
  /// In zh, this message translates to:
  /// **'玫瑰'**
  String get seedRose;

  /// No description provided for @seedMocha.
  ///
  /// In zh, this message translates to:
  /// **'摩卡'**
  String get seedMocha;

  /// No description provided for @seedOlive.
  ///
  /// In zh, this message translates to:
  /// **'橄榄'**
  String get seedOlive;

  /// No description provided for @strategyAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动'**
  String get strategyAuto;

  /// No description provided for @strategyAutoDesc.
  ///
  /// In zh, this message translates to:
  /// **'由压缩等级决定，推荐'**
  String get strategyAutoDesc;

  /// No description provided for @strategyFast.
  ///
  /// In zh, this message translates to:
  /// **'快速 fast'**
  String get strategyFast;

  /// No description provided for @strategyFastDesc.
  ///
  /// In zh, this message translates to:
  /// **'速度最快，压缩率较低'**
  String get strategyFastDesc;

  /// No description provided for @strategyDfast.
  ///
  /// In zh, this message translates to:
  /// **'双快速 dfast'**
  String get strategyDfast;

  /// No description provided for @strategyDfastDesc.
  ///
  /// In zh, this message translates to:
  /// **'快速且压缩率略好'**
  String get strategyDfastDesc;

  /// No description provided for @strategyGreedy.
  ///
  /// In zh, this message translates to:
  /// **'贪心 greedy'**
  String get strategyGreedy;

  /// No description provided for @strategyGreedyDesc.
  ///
  /// In zh, this message translates to:
  /// **'逐块寻找较优匹配'**
  String get strategyGreedyDesc;

  /// No description provided for @strategyLazy.
  ///
  /// In zh, this message translates to:
  /// **'惰性 lazy'**
  String get strategyLazy;

  /// No description provided for @strategyLazyDesc.
  ///
  /// In zh, this message translates to:
  /// **'向前多看一步'**
  String get strategyLazyDesc;

  /// No description provided for @strategyLazy2.
  ///
  /// In zh, this message translates to:
  /// **'惰性 2 lazy2'**
  String get strategyLazy2;

  /// No description provided for @strategyLazy2Desc.
  ///
  /// In zh, this message translates to:
  /// **'向前多看两步'**
  String get strategyLazy2Desc;

  /// No description provided for @strategyBtlazy2.
  ///
  /// In zh, this message translates to:
  /// **'惰性二叉树 btlazy2'**
  String get strategyBtlazy2;

  /// No description provided for @strategyBtlazy2Desc.
  ///
  /// In zh, this message translates to:
  /// **'二叉树搜索 + 惰性匹配'**
  String get strategyBtlazy2Desc;

  /// No description provided for @strategyBtopt.
  ///
  /// In zh, this message translates to:
  /// **'最优二叉树 btopt'**
  String get strategyBtopt;

  /// No description provided for @strategyBtoptDesc.
  ///
  /// In zh, this message translates to:
  /// **'以最优解析为目标'**
  String get strategyBtoptDesc;

  /// No description provided for @strategyBtultra.
  ///
  /// In zh, this message translates to:
  /// **'超优二叉树 btultra'**
  String get strategyBtultra;

  /// No description provided for @strategyBtultraDesc.
  ///
  /// In zh, this message translates to:
  /// **'更深搜索，速度更慢'**
  String get strategyBtultraDesc;

  /// No description provided for @strategyBtultra2.
  ///
  /// In zh, this message translates to:
  /// **'极致二叉树 btultra2'**
  String get strategyBtultra2;

  /// No description provided for @strategyBtultra2Desc.
  ///
  /// In zh, this message translates to:
  /// **'最强搜索，速度最慢'**
  String get strategyBtultra2Desc;

  /// No description provided for @previewTitle.
  ///
  /// In zh, this message translates to:
  /// **'归档预览'**
  String get previewTitle;

  /// No description provided for @previewFallbackArchive.
  ///
  /// In zh, this message translates to:
  /// **'归档'**
  String get previewFallbackArchive;

  /// No description provided for @previewShare.
  ///
  /// In zh, this message translates to:
  /// **'分享归档'**
  String get previewShare;

  /// No description provided for @previewNoShareApp.
  ///
  /// In zh, this message translates to:
  /// **'没有可用于分享的应用'**
  String get previewNoShareApp;

  /// No description provided for @previewReadingSem.
  ///
  /// In zh, this message translates to:
  /// **'正在读取归档'**
  String get previewReadingSem;

  /// No description provided for @previewReading.
  ///
  /// In zh, this message translates to:
  /// **'正在读取归档结构…'**
  String get previewReading;

  /// No description provided for @previewReadingDesc.
  ///
  /// In zh, this message translates to:
  /// **'TAR 归档需要流式解压以列出目录，较大的归档请稍候。'**
  String get previewReadingDesc;

  /// No description provided for @previewCannot.
  ///
  /// In zh, this message translates to:
  /// **'无法预览这个归档'**
  String get previewCannot;

  /// No description provided for @previewReadFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取归档失败：{error}'**
  String previewReadFailed(String error);

  /// No description provided for @previewZstdSingle.
  ///
  /// In zh, this message translates to:
  /// **'Zstandard 单文件'**
  String get previewZstdSingle;

  /// No description provided for @previewArchiveSize.
  ///
  /// In zh, this message translates to:
  /// **'压缩包大小'**
  String get previewArchiveSize;

  /// No description provided for @previewExtractedSize.
  ///
  /// In zh, this message translates to:
  /// **'解压后大小'**
  String get previewExtractedSize;

  /// No description provided for @previewRatio.
  ///
  /// In zh, this message translates to:
  /// **'压缩比'**
  String get previewRatio;

  /// No description provided for @previewContentUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知（流式帧）'**
  String get previewContentUnknown;

  /// No description provided for @previewFrameHeader.
  ///
  /// In zh, this message translates to:
  /// **'帧头信息'**
  String get previewFrameHeader;

  /// No description provided for @previewFrameHeaderSub.
  ///
  /// In zh, this message translates to:
  /// **'来自 Zstandard 帧头（RFC 8878），无需解压即可读取'**
  String get previewFrameHeaderSub;

  /// No description provided for @previewMagic.
  ///
  /// In zh, this message translates to:
  /// **'魔数'**
  String get previewMagic;

  /// No description provided for @previewContentSize.
  ///
  /// In zh, this message translates to:
  /// **'帧内容大小'**
  String get previewContentSize;

  /// No description provided for @previewContentSizeValue.
  ///
  /// In zh, this message translates to:
  /// **'{size}（{bytes} 字节）'**
  String previewContentSizeValue(String size, String bytes);

  /// No description provided for @previewNotInHeader.
  ///
  /// In zh, this message translates to:
  /// **'未写入帧头'**
  String get previewNotInHeader;

  /// No description provided for @previewChecksum.
  ///
  /// In zh, this message translates to:
  /// **'内容校验和'**
  String get previewChecksum;

  /// No description provided for @previewChecksumEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已启用（xxHash64）'**
  String get previewChecksumEnabled;

  /// No description provided for @previewDisabled.
  ///
  /// In zh, this message translates to:
  /// **'未启用'**
  String get previewDisabled;

  /// No description provided for @previewDictId.
  ///
  /// In zh, this message translates to:
  /// **'字典 ID'**
  String get previewDictId;

  /// No description provided for @previewNoDictionary.
  ///
  /// In zh, this message translates to:
  /// **'无字典'**
  String get previewNoDictionary;

  /// No description provided for @previewWindowSize.
  ///
  /// In zh, this message translates to:
  /// **'窗口大小'**
  String get previewWindowSize;

  /// No description provided for @previewWindowSizeValue.
  ///
  /// In zh, this message translates to:
  /// **'{size}（窗口日志 {log}）'**
  String previewWindowSizeValue(String size, num log);

  /// No description provided for @previewSingleSegment.
  ///
  /// In zh, this message translates to:
  /// **'单段标志'**
  String get previewSingleSegment;

  /// No description provided for @previewYes.
  ///
  /// In zh, this message translates to:
  /// **'是（单段帧）'**
  String get previewYes;

  /// No description provided for @previewContentPreview.
  ///
  /// In zh, this message translates to:
  /// **'内容预览'**
  String get previewContentPreview;

  /// No description provided for @previewContentPreviewSub.
  ///
  /// In zh, this message translates to:
  /// **'读取解压后的前 64 KB 文本或 8 MB 图片'**
  String get previewContentPreviewSub;

  /// No description provided for @previewContentPreviewSubLive.
  ///
  /// In zh, this message translates to:
  /// **'实时解压并识别内容类型'**
  String get previewContentPreviewSubLive;

  /// No description provided for @previewLoadingSem.
  ///
  /// In zh, this message translates to:
  /// **'加载内容预览'**
  String get previewLoadingSem;

  /// No description provided for @previewExtracting.
  ///
  /// In zh, this message translates to:
  /// **'正在解压预览…'**
  String get previewExtracting;

  /// No description provided for @previewUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'无法生成内容预览'**
  String get previewUnavailable;

  /// No description provided for @previewOutputName.
  ///
  /// In zh, this message translates to:
  /// **'解压后文件名'**
  String get previewOutputName;

  /// No description provided for @previewTarArchive.
  ///
  /// In zh, this message translates to:
  /// **'TAR + Zstandard 归档'**
  String get previewTarArchive;

  /// No description provided for @previewArchiveShort.
  ///
  /// In zh, this message translates to:
  /// **'压缩包'**
  String get previewArchiveShort;

  /// No description provided for @previewAfterExtract.
  ///
  /// In zh, this message translates to:
  /// **'解压后'**
  String get previewAfterExtract;

  /// No description provided for @previewFileCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个文件'**
  String previewFileCount(num count);

  /// No description provided for @previewDirCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个目录'**
  String previewDirCount(num count);

  /// No description provided for @previewChecksumPillOn.
  ///
  /// In zh, this message translates to:
  /// **'校验和已启用'**
  String get previewChecksumPillOn;

  /// No description provided for @previewChecksumPillOff.
  ///
  /// In zh, this message translates to:
  /// **'校验和未写入帧头'**
  String get previewChecksumPillOff;

  /// No description provided for @previewFrameSizeKnown.
  ///
  /// In zh, this message translates to:
  /// **'帧大小已知'**
  String get previewFrameSizeKnown;

  /// No description provided for @previewStreamingFrame.
  ///
  /// In zh, this message translates to:
  /// **'流式帧'**
  String get previewStreamingFrame;

  /// No description provided for @previewDictIdPill.
  ///
  /// In zh, this message translates to:
  /// **'字典 ID {id}'**
  String previewDictIdPill(num id);

  /// No description provided for @previewSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索条目路径…'**
  String get previewSearchHint;

  /// No description provided for @previewClearSearch.
  ///
  /// In zh, this message translates to:
  /// **'清除搜索'**
  String get previewClearSearch;

  /// No description provided for @previewAllEntries.
  ///
  /// In zh, this message translates to:
  /// **'全部条目 · {count}'**
  String previewAllEntries(num count);

  /// No description provided for @previewMatches.
  ///
  /// In zh, this message translates to:
  /// **'找到 {count} 个匹配条目'**
  String previewMatches(num count);

  /// No description provided for @previewTapFile.
  ///
  /// In zh, this message translates to:
  /// **'点击文件即可预览内容'**
  String get previewTapFile;

  /// No description provided for @previewTruncated.
  ///
  /// In zh, this message translates to:
  /// **'归档条目超过 {count} 个，仅列出前 {count} 项；解压不受影响。'**
  String previewTruncated(num count);

  /// No description provided for @previewUnsafe.
  ///
  /// In zh, this message translates to:
  /// **'已忽略 {count} 个不安全或不支持的条目（如绝对路径、符号链接）。'**
  String previewUnsafe(num count);

  /// No description provided for @previewEmptyArchive.
  ///
  /// In zh, this message translates to:
  /// **'归档中没有可列出的文件'**
  String get previewEmptyArchive;

  /// No description provided for @previewNoMatch.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配“{query}”的条目'**
  String previewNoMatch(String query);

  /// No description provided for @previewEmptyArchiveDesc.
  ///
  /// In zh, this message translates to:
  /// **'这个归档可能是空目录。'**
  String get previewEmptyArchiveDesc;

  /// No description provided for @previewNoMatchDesc.
  ///
  /// In zh, this message translates to:
  /// **'试试更短的关键词，或清除搜索。'**
  String get previewNoMatchDesc;

  /// No description provided for @previewImageMeta.
  ///
  /// In zh, this message translates to:
  /// **'图片预览 · {size}{truncated}'**
  String previewImageMeta(String size, String truncated);

  /// No description provided for @previewImageTruncated.
  ///
  /// In zh, this message translates to:
  /// **'（数据不完整）'**
  String get previewImageTruncated;

  /// No description provided for @previewImageEmpty.
  ///
  /// In zh, this message translates to:
  /// **'图片内容为空'**
  String get previewImageEmpty;

  /// No description provided for @previewTextEmpty.
  ///
  /// In zh, this message translates to:
  /// **'（空文本）'**
  String get previewTextEmpty;

  /// No description provided for @previewTextTruncated.
  ///
  /// In zh, this message translates to:
  /// **'文本预览已截断 · 完整大小 {size}'**
  String previewTextTruncated(String size);

  /// No description provided for @previewTextContent.
  ///
  /// In zh, this message translates to:
  /// **'文本内容 · {size}'**
  String previewTextContent(String size);

  /// No description provided for @previewCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制预览文本'**
  String get previewCopied;

  /// No description provided for @previewBinaryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'（空内容）'**
  String get previewBinaryEmpty;

  /// No description provided for @previewBinaryMeta.
  ///
  /// In zh, this message translates to:
  /// **'二进制内容 · {size} · 仅显示前部字节的十六进制'**
  String previewBinaryMeta(String size);

  /// No description provided for @previewTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'内容超过预览上限（文本 64 KB / 图片 8 MB），请解压后查看完整内容。'**
  String get previewTooLarge;

  /// No description provided for @previewDirEntry.
  ///
  /// In zh, this message translates to:
  /// **'这是一个文件夹条目。'**
  String get previewDirEntry;

  /// No description provided for @previewUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'暂不支持预览此类型内容。'**
  String get previewUnsupported;

  /// No description provided for @previewFailed.
  ///
  /// In zh, this message translates to:
  /// **'预览失败：{error}'**
  String previewFailed(String error);

  /// No description provided for @previewEntryLoadingSem.
  ///
  /// In zh, this message translates to:
  /// **'加载条目预览'**
  String get previewEntryLoadingSem;

  /// No description provided for @previewEntryExtracting.
  ///
  /// In zh, this message translates to:
  /// **'正在解压并读取该条目…'**
  String get previewEntryExtracting;

  /// No description provided for @browserAppBrowser.
  ///
  /// In zh, this message translates to:
  /// **'应用内文件浏览'**
  String get browserAppBrowser;

  /// No description provided for @browserReading.
  ///
  /// In zh, this message translates to:
  /// **'正在读取…'**
  String get browserReading;

  /// No description provided for @browserFolderSummary.
  ///
  /// In zh, this message translates to:
  /// **'{name} · {count} 个文件夹'**
  String browserFolderSummary(String name, num count);

  /// No description provided for @browserFilesSummary.
  ///
  /// In zh, this message translates to:
  /// **'{name} · {folders} 个文件夹 · {files} 个文件'**
  String browserFilesSummary(String name, num folders, num files);

  /// No description provided for @browserUseSystemPicker.
  ///
  /// In zh, this message translates to:
  /// **'使用系统选择器'**
  String get browserUseSystemPicker;

  /// No description provided for @browserHideHidden.
  ///
  /// In zh, this message translates to:
  /// **'隐藏隐藏文件'**
  String get browserHideHidden;

  /// No description provided for @browserShowHidden.
  ///
  /// In zh, this message translates to:
  /// **'显示隐藏文件'**
  String get browserShowHidden;

  /// No description provided for @browserReadFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取文件夹失败：{error}'**
  String browserReadFailed(String error);

  /// No description provided for @browserRoot.
  ///
  /// In zh, this message translates to:
  /// **'根目录'**
  String get browserRoot;

  /// No description provided for @browserPermTitle.
  ///
  /// In zh, this message translates to:
  /// **'应用内浏览需要文件权限'**
  String get browserPermTitle;

  /// No description provided for @browserPermBody.
  ///
  /// In zh, this message translates to:
  /// **'授予“所有文件访问权限”后即可像文件管理器一样直接浏览并选择文件，无需经过系统文件选择器。'**
  String get browserPermBody;

  /// No description provided for @browserGrant.
  ///
  /// In zh, this message translates to:
  /// **'去授权'**
  String get browserGrant;

  /// No description provided for @browserReadingFolderSem.
  ///
  /// In zh, this message translates to:
  /// **'正在读取文件夹'**
  String get browserReadingFolderSem;

  /// No description provided for @browserReadingFolder.
  ///
  /// In zh, this message translates to:
  /// **'正在读取文件夹…'**
  String get browserReadingFolder;

  /// No description provided for @browserCannotRead.
  ///
  /// In zh, this message translates to:
  /// **'无法读取此文件夹'**
  String get browserCannotRead;

  /// No description provided for @browserBackToRoot.
  ///
  /// In zh, this message translates to:
  /// **'回到根目录'**
  String get browserBackToRoot;

  /// No description provided for @browserSystemPicker.
  ///
  /// In zh, this message translates to:
  /// **'系统选择器'**
  String get browserSystemPicker;

  /// No description provided for @browserNoSubfolders.
  ///
  /// In zh, this message translates to:
  /// **'这里没有子文件夹'**
  String get browserNoSubfolders;

  /// No description provided for @browserFolderEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这个文件夹是空的'**
  String get browserFolderEmpty;

  /// No description provided for @browserEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'可以使用上方按钮返回上一级或切换存储位置。'**
  String get browserEmptyHint;

  /// No description provided for @browserFolders.
  ///
  /// In zh, this message translates to:
  /// **'文件夹'**
  String get browserFolders;

  /// No description provided for @browserFiles.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get browserFiles;

  /// No description provided for @browserFileCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String browserFileCount(num count);

  /// No description provided for @browserParentFolder.
  ///
  /// In zh, this message translates to:
  /// **'上一级'**
  String get browserParentFolder;

  /// No description provided for @browserSelectedNone.
  ///
  /// In zh, this message translates to:
  /// **'尚未选择'**
  String get browserSelectedNone;

  /// No description provided for @browserSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 项'**
  String browserSelectedCount(num count);

  /// No description provided for @browserCurrentFolder.
  ///
  /// In zh, this message translates to:
  /// **'当前文件夹'**
  String get browserCurrentFolder;

  /// No description provided for @browserTapToSelect.
  ///
  /// In zh, this message translates to:
  /// **'点击文件进行选择'**
  String get browserTapToSelect;

  /// No description provided for @browserTapToDeselect.
  ///
  /// In zh, this message translates to:
  /// **'再次点击可取消选择'**
  String get browserTapToDeselect;

  /// No description provided for @browserSelectFolder.
  ///
  /// In zh, this message translates to:
  /// **'选择此文件夹'**
  String get browserSelectFolder;

  /// No description provided for @browserTypeZstd.
  ///
  /// In zh, this message translates to:
  /// **'Zstandard 归档'**
  String get browserTypeZstd;

  /// No description provided for @browserTypeImage.
  ///
  /// In zh, this message translates to:
  /// **'图片'**
  String get browserTypeImage;

  /// No description provided for @browserTypeAudio.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get browserTypeAudio;

  /// No description provided for @browserTypeVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get browserTypeVideo;

  /// No description provided for @browserTypeArchive.
  ///
  /// In zh, this message translates to:
  /// **'压缩包'**
  String get browserTypeArchive;

  /// No description provided for @browserTypePdf.
  ///
  /// In zh, this message translates to:
  /// **'PDF 文档'**
  String get browserTypePdf;

  /// No description provided for @browserTypeApk.
  ///
  /// In zh, this message translates to:
  /// **'安装包'**
  String get browserTypeApk;

  /// No description provided for @browserTypeDocument.
  ///
  /// In zh, this message translates to:
  /// **'文档'**
  String get browserTypeDocument;

  /// No description provided for @browserTypeFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get browserTypeFile;

  /// No description provided for @advTitle.
  ///
  /// In zh, this message translates to:
  /// **'高级压缩参数'**
  String get advTitle;

  /// No description provided for @advSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'精细控制 Zstandard 编码器行为'**
  String get advSubtitle;

  /// No description provided for @advReset.
  ///
  /// In zh, this message translates to:
  /// **'恢复推荐'**
  String get advReset;

  /// No description provided for @advGroupBasic.
  ///
  /// In zh, this message translates to:
  /// **'基础'**
  String get advGroupBasic;

  /// No description provided for @advChecksum.
  ///
  /// In zh, this message translates to:
  /// **'内容校验和'**
  String get advChecksum;

  /// No description provided for @advChecksumDesc.
  ///
  /// In zh, this message translates to:
  /// **'在帧尾写入 xxHash64 校验和，解压时自动校验完整性；会略微增加体积'**
  String get advChecksumDesc;

  /// No description provided for @advThreads.
  ///
  /// In zh, this message translates to:
  /// **'线程数'**
  String get advThreads;

  /// No description provided for @advThreadsSingle.
  ///
  /// In zh, this message translates to:
  /// **'1（单线程）'**
  String get advThreadsSingle;

  /// No description provided for @advThreadsValue.
  ///
  /// In zh, this message translates to:
  /// **'{count} 线程'**
  String advThreadsValue(num count);

  /// No description provided for @advThreadsDesc.
  ///
  /// In zh, this message translates to:
  /// **'按数据块并行压缩，通常更快；小文件收益有限'**
  String get advThreadsDesc;

  /// No description provided for @advIncludeHidden.
  ///
  /// In zh, this message translates to:
  /// **'包含隐藏文件'**
  String get advIncludeHidden;

  /// No description provided for @advIncludeHiddenDesc.
  ///
  /// In zh, this message translates to:
  /// **'打包文件夹时包含以 . 开头的文件与目录（仅 TAR 归档生效）'**
  String get advIncludeHiddenDesc;

  /// No description provided for @advGroupLdm.
  ///
  /// In zh, this message translates to:
  /// **'长距离匹配（LDM）'**
  String get advGroupLdm;

  /// No description provided for @advLdmEnable.
  ///
  /// In zh, this message translates to:
  /// **'启用长距离匹配'**
  String get advLdmEnable;

  /// No description provided for @advLdmEnableDesc.
  ///
  /// In zh, this message translates to:
  /// **'跨越大文件距离寻找重复数据，适合大归档或重复内容较多的数据；会占用更多内存'**
  String get advLdmEnableDesc;

  /// No description provided for @advLdmWindowLog.
  ///
  /// In zh, this message translates to:
  /// **'LDM 窗口日志'**
  String get advLdmWindowLog;

  /// No description provided for @advWindowValue.
  ///
  /// In zh, this message translates to:
  /// **'{log} · {size} 窗口'**
  String advWindowValue(num log, String size);

  /// No description provided for @advLdmWindowDesc.
  ///
  /// In zh, this message translates to:
  /// **'更大的窗口能发现更远的重复，但需要更多内存'**
  String get advLdmWindowDesc;

  /// No description provided for @advGroupWindow.
  ///
  /// In zh, this message translates to:
  /// **'窗口与策略'**
  String get advGroupWindow;

  /// No description provided for @advWindowLog.
  ///
  /// In zh, this message translates to:
  /// **'窗口日志（windowLog）'**
  String get advWindowLog;

  /// No description provided for @advWindowLogDesc.
  ///
  /// In zh, this message translates to:
  /// **'默认由压缩等级自动决定；手动设置后固定匹配窗口大小'**
  String get advWindowLogDesc;

  /// No description provided for @advStrategy.
  ///
  /// In zh, this message translates to:
  /// **'压缩策略'**
  String get advStrategy;

  /// No description provided for @advMatchStrategy.
  ///
  /// In zh, this message translates to:
  /// **'匹配策略'**
  String get advMatchStrategy;

  /// No description provided for @advExpert.
  ///
  /// In zh, this message translates to:
  /// **'专家调优'**
  String get advExpert;

  /// No description provided for @advExpertSub.
  ///
  /// In zh, this message translates to:
  /// **'手动覆盖哈希、搜索等内部参数'**
  String get advExpertSub;

  /// No description provided for @advHashLog.
  ///
  /// In zh, this message translates to:
  /// **'哈希日志（hashLog）'**
  String get advHashLog;

  /// No description provided for @advHashLogDesc.
  ///
  /// In zh, this message translates to:
  /// **'哈希表大小，越大越容易找到长匹配'**
  String get advHashLogDesc;

  /// No description provided for @advChainLog.
  ///
  /// In zh, this message translates to:
  /// **'链日志（chainLog）'**
  String get advChainLog;

  /// No description provided for @advChainLogDesc.
  ///
  /// In zh, this message translates to:
  /// **'匹配链大小，影响搜索深度与内存占用'**
  String get advChainLogDesc;

  /// No description provided for @advSearchLog.
  ///
  /// In zh, this message translates to:
  /// **'搜索日志（searchLog）'**
  String get advSearchLog;

  /// No description provided for @advSearchLogDesc.
  ///
  /// In zh, this message translates to:
  /// **'每步搜索的尝试次数，越大越慢但压缩率更高'**
  String get advSearchLogDesc;

  /// No description provided for @advMinMatch.
  ///
  /// In zh, this message translates to:
  /// **'最小匹配（minMatch）'**
  String get advMinMatch;

  /// No description provided for @advMinMatchDesc.
  ///
  /// In zh, this message translates to:
  /// **'允许的最小匹配长度，3–7'**
  String get advMinMatchDesc;

  /// No description provided for @advTargetLength.
  ///
  /// In zh, this message translates to:
  /// **'目标长度（targetLength）'**
  String get advTargetLength;

  /// No description provided for @advTargetLengthDesc.
  ///
  /// In zh, this message translates to:
  /// **'快速策略下提前结束匹配的长度，越大压缩率略高'**
  String get advTargetLengthDesc;

  /// No description provided for @advTargetLengthValue.
  ///
  /// In zh, this message translates to:
  /// **'{value} 字节'**
  String advTargetLengthValue(num value);

  /// No description provided for @advExpertNote.
  ///
  /// In zh, this message translates to:
  /// **'默认值因压缩等级而异。除非明确知道需要调什么，否则建议保持关闭。'**
  String get advExpertNote;

  /// No description provided for @advDictTitle.
  ///
  /// In zh, this message translates to:
  /// **'压缩字典'**
  String get advDictTitle;

  /// No description provided for @advDictNone.
  ///
  /// In zh, this message translates to:
  /// **'未使用字典（可选）'**
  String get advDictNone;

  /// No description provided for @advDictNote.
  ///
  /// In zh, this message translates to:
  /// **'压缩字典可提升小文件的压缩率；解压时必须使用同一份字典。字典不会写入归档文件。'**
  String get advDictNote;

  /// No description provided for @resultCompressDone.
  ///
  /// In zh, this message translates to:
  /// **'压缩完成'**
  String get resultCompressDone;

  /// No description provided for @resultGrew.
  ///
  /// In zh, this message translates to:
  /// **'体积增加 {percent}'**
  String resultGrew(String percent);

  /// No description provided for @resultSaved.
  ///
  /// In zh, this message translates to:
  /// **'节省 {percent}'**
  String resultSaved(String percent);

  /// No description provided for @resultOriginal.
  ///
  /// In zh, this message translates to:
  /// **'原始'**
  String get resultOriginal;

  /// No description provided for @resultOriginalSize.
  ///
  /// In zh, this message translates to:
  /// **'原始大小'**
  String get resultOriginalSize;

  /// No description provided for @resultCompressed.
  ///
  /// In zh, this message translates to:
  /// **'压缩后'**
  String get resultCompressed;

  /// No description provided for @resultElapsed.
  ///
  /// In zh, this message translates to:
  /// **'用时'**
  String get resultElapsed;

  /// No description provided for @resultAvgSpeed.
  ///
  /// In zh, this message translates to:
  /// **'平均速度'**
  String get resultAvgSpeed;

  /// No description provided for @resultArchiveInfo.
  ///
  /// In zh, this message translates to:
  /// **'归档信息'**
  String get resultArchiveInfo;

  /// No description provided for @resultLevel.
  ///
  /// In zh, this message translates to:
  /// **'等级 {level}'**
  String resultLevel(num level);

  /// No description provided for @resultFilesDirs.
  ///
  /// In zh, this message translates to:
  /// **'{files} 文件 · {dirs} 目录'**
  String resultFilesDirs(num files, num dirs);

  /// No description provided for @resultSingleFrame.
  ///
  /// In zh, this message translates to:
  /// **'单帧流式压缩'**
  String get resultSingleFrame;

  /// No description provided for @resultSavedLocation.
  ///
  /// In zh, this message translates to:
  /// **'保存位置'**
  String get resultSavedLocation;

  /// No description provided for @resultCopiedPath.
  ///
  /// In zh, this message translates to:
  /// **'已复制保存路径'**
  String get resultCopiedPath;

  /// No description provided for @resultExtractDone.
  ///
  /// In zh, this message translates to:
  /// **'解压完成'**
  String get resultExtractDone;

  /// No description provided for @resultExtractedTo.
  ///
  /// In zh, this message translates to:
  /// **'已解压到 {path}'**
  String resultExtractedTo(String path);

  /// No description provided for @resultFilesExtracted.
  ///
  /// In zh, this message translates to:
  /// **'文件已解压'**
  String get resultFilesExtracted;

  /// No description provided for @resultFilesCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String resultFilesCount(num count);

  /// No description provided for @resultExtractedFiles.
  ///
  /// In zh, this message translates to:
  /// **'解压文件'**
  String get resultExtractedFiles;

  /// No description provided for @resultExtractedSize.
  ///
  /// In zh, this message translates to:
  /// **'解压后大小'**
  String get resultExtractedSize;

  /// No description provided for @resultArchiveSize.
  ///
  /// In zh, this message translates to:
  /// **'归档大小'**
  String get resultArchiveSize;

  /// No description provided for @resultSkippedArchives.
  ///
  /// In zh, this message translates to:
  /// **'按策略跳过 {count} 个归档'**
  String resultSkippedArchives(num count);

  /// No description provided for @resultSkippedEntries.
  ///
  /// In zh, this message translates to:
  /// **'跳过 {count} 个同名、不安全或不支持的条目'**
  String resultSkippedEntries(num count);

  /// No description provided for @resultOutputs.
  ///
  /// In zh, this message translates to:
  /// **'输出内容'**
  String get resultOutputs;

  /// No description provided for @resultOutputsSub.
  ///
  /// In zh, this message translates to:
  /// **'{archives} 个归档 · {count} 个输出位置'**
  String resultOutputsSub(num archives, num count);

  /// No description provided for @resultOutputFallback.
  ///
  /// In zh, this message translates to:
  /// **'输出'**
  String get resultOutputFallback;

  /// No description provided for @resultOutputDirMeta.
  ///
  /// In zh, this message translates to:
  /// **'{files} 个文件 · {size} · {path}'**
  String resultOutputDirMeta(num files, String size, String path);

  /// No description provided for @progressPreparing.
  ///
  /// In zh, this message translates to:
  /// **'准备中'**
  String get progressPreparing;

  /// No description provided for @progressTaskSem.
  ///
  /// In zh, this message translates to:
  /// **'任务进度'**
  String get progressTaskSem;

  /// No description provided for @progressPrepareCompress.
  ///
  /// In zh, this message translates to:
  /// **'准备压缩参数'**
  String get progressPrepareCompress;

  /// No description provided for @progressPrepareExtract.
  ///
  /// In zh, this message translates to:
  /// **'准备解压归档'**
  String get progressPrepareExtract;

  /// No description provided for @progressCalculatingTotal.
  ///
  /// In zh, this message translates to:
  /// **'正在计算总量…'**
  String get progressCalculatingTotal;

  /// No description provided for @progressSpeed.
  ///
  /// In zh, this message translates to:
  /// **'速度'**
  String get progressSpeed;

  /// No description provided for @progressEta.
  ///
  /// In zh, this message translates to:
  /// **'预计剩余'**
  String get progressEta;

  /// No description provided for @progressCalculating.
  ///
  /// In zh, this message translates to:
  /// **'计算中'**
  String get progressCalculating;

  /// No description provided for @progressWritten.
  ///
  /// In zh, this message translates to:
  /// **'已写入'**
  String get progressWritten;

  /// No description provided for @progressExtractProgress.
  ///
  /// In zh, this message translates to:
  /// **'解压进度'**
  String get progressExtractProgress;

  /// No description provided for @progressNote.
  ///
  /// In zh, this message translates to:
  /// **'压缩与解压都在本机后台线程执行。关闭此面板不会中断任务，可从底部进度胶囊重新打开。'**
  String get progressNote;

  /// No description provided for @progressCancelling.
  ///
  /// In zh, this message translates to:
  /// **'正在取消…'**
  String get progressCancelling;

  /// No description provided for @progressCancelTask.
  ///
  /// In zh, this message translates to:
  /// **'取消任务'**
  String get progressCancelTask;

  /// No description provided for @progressTaskActiveSem.
  ///
  /// In zh, this message translates to:
  /// **'任务进行中'**
  String get progressTaskActiveSem;

  /// No description provided for @phasePreparing.
  ///
  /// In zh, this message translates to:
  /// **'正在准备'**
  String get phasePreparing;

  /// No description provided for @phaseScanning.
  ///
  /// In zh, this message translates to:
  /// **'正在准备文件'**
  String get phaseScanning;

  /// No description provided for @phaseCompressing.
  ///
  /// In zh, this message translates to:
  /// **'正在压缩'**
  String get phaseCompressing;

  /// No description provided for @phaseExtracting.
  ///
  /// In zh, this message translates to:
  /// **'正在解压'**
  String get phaseExtracting;

  /// No description provided for @phaseFinalizing.
  ///
  /// In zh, this message translates to:
  /// **'正在写入'**
  String get phaseFinalizing;

  /// No description provided for @phaseDone.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get phaseDone;

  /// No description provided for @phaseCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get phaseCancelled;

  /// No description provided for @phaseIdle.
  ///
  /// In zh, this message translates to:
  /// **'空闲'**
  String get phaseIdle;

  /// No description provided for @progressFoundFiles.
  ///
  /// In zh, this message translates to:
  /// **'已发现 {count} 个文件'**
  String progressFoundFiles(num count);

  /// No description provided for @speedTitle.
  ///
  /// In zh, this message translates to:
  /// **'开启高速模式'**
  String get speedTitle;

  /// No description provided for @speedDesc.
  ///
  /// In zh, this message translates to:
  /// **'授予“所有文件访问权限”后直接读写文件，压缩速度可提升 10 倍以上；未授权时自动回退到系统选择器通道。'**
  String get speedDesc;

  /// No description provided for @fmtDurationMs.
  ///
  /// In zh, this message translates to:
  /// **'{ms} 毫秒'**
  String fmtDurationMs(num ms);

  /// No description provided for @fmtDurationSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{seconds} 秒'**
  String fmtDurationSeconds(String seconds);

  /// No description provided for @fmtDurationMinutes.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分 {seconds} 秒'**
  String fmtDurationMinutes(num minutes, num seconds);

  /// No description provided for @fmtDurationHours.
  ///
  /// In zh, this message translates to:
  /// **'{hours} 小时 {minutes} 分'**
  String fmtDurationHours(num hours, num minutes);

  /// No description provided for @fmtEtaCalculating.
  ///
  /// In zh, this message translates to:
  /// **'计算中'**
  String get fmtEtaCalculating;

  /// No description provided for @fmtEtaUnderOneSecond.
  ///
  /// In zh, this message translates to:
  /// **'不到 1 秒'**
  String get fmtEtaUnderOneSecond;

  /// No description provided for @fmtEtaAbout.
  ///
  /// In zh, this message translates to:
  /// **'约 {duration}'**
  String fmtEtaAbout(String duration);

  /// No description provided for @fmtToday.
  ///
  /// In zh, this message translates to:
  /// **'今天 {time}'**
  String fmtToday(String time);

  /// No description provided for @fmtYesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天 {time}'**
  String fmtYesterday(String time);

  /// No description provided for @fmtMonthDay.
  ///
  /// In zh, this message translates to:
  /// **'{month}月{day}日 {time}'**
  String fmtMonthDay(num month, num day, String time);

  /// No description provided for @fmtYearMonthDay.
  ///
  /// In zh, this message translates to:
  /// **'{year}年{month}月{day}日 {time}'**
  String fmtYearMonthDay(num year, num month, num day, String time);

  /// No description provided for @nativeBusy.
  ///
  /// In zh, this message translates to:
  /// **'已有任务正在进行，请等待完成或取消'**
  String get nativeBusy;

  /// No description provided for @nativeCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get nativeCancelled;

  /// No description provided for @nativeOperationFailed.
  ///
  /// In zh, this message translates to:
  /// **'操作失败'**
  String get nativeOperationFailed;

  /// No description provided for @nativeUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'本地引擎不可用（仅支持 Android 设备）'**
  String get nativeUnavailable;

  /// No description provided for @nativeNoInput.
  ///
  /// In zh, this message translates to:
  /// **'还没有选择任何文件'**
  String get nativeNoInput;

  /// No description provided for @nativeNoArchive.
  ///
  /// In zh, this message translates to:
  /// **'还没有选择归档文件'**
  String get nativeNoArchive;

  /// No description provided for @nativeNothingToCompress.
  ///
  /// In zh, this message translates to:
  /// **'没有可压缩的内容'**
  String get nativeNothingToCompress;

  /// No description provided for @nativeNotZstd.
  ///
  /// In zh, this message translates to:
  /// **'这不是有效的 Zstandard 文件（缺少 zstd 魔数）'**
  String get nativeNotZstd;

  /// No description provided for @nativeChecksumMismatch.
  ///
  /// In zh, this message translates to:
  /// **'内容校验和不匹配，归档可能已损坏'**
  String get nativeChecksumMismatch;

  /// No description provided for @nativeDictMismatch.
  ///
  /// In zh, this message translates to:
  /// **'字典不匹配或缺失，请选择正确的字典'**
  String get nativeDictMismatch;

  /// No description provided for @nativeOutOfMemory.
  ///
  /// In zh, this message translates to:
  /// **'内存不足：请降低压缩等级、线程数或窗口日志后重试'**
  String get nativeOutOfMemory;

  /// No description provided for @nativeDictTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'字典文件过大（上限 16 MB）'**
  String get nativeDictTooLarge;

  /// No description provided for @nativeDictEmpty.
  ///
  /// In zh, this message translates to:
  /// **'字典文件为空'**
  String get nativeDictEmpty;

  /// No description provided for @nativeNeedAllFiles.
  ///
  /// In zh, this message translates to:
  /// **'需要“所有文件访问权限”才能在应用内浏览文件'**
  String get nativeNeedAllFiles;

  /// No description provided for @nativeFolderMissing.
  ///
  /// In zh, this message translates to:
  /// **'文件夹不存在'**
  String get nativeFolderMissing;

  /// No description provided for @nativeNotAFolder.
  ///
  /// In zh, this message translates to:
  /// **'不是有效的文件夹'**
  String get nativeNotAFolder;

  /// No description provided for @nativeFolderPermission.
  ///
  /// In zh, this message translates to:
  /// **'无法读取文件夹（权限不足）'**
  String get nativeFolderPermission;

  /// No description provided for @nativeCannotAccessFolder.
  ///
  /// In zh, this message translates to:
  /// **'无法访问所选文件夹，请重新选择'**
  String get nativeCannotAccessFolder;

  /// No description provided for @nativeImageDecode.
  ///
  /// In zh, this message translates to:
  /// **'无法解码所选图片'**
  String get nativeImageDecode;

  /// No description provided for @nativeBgSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存背景图失败'**
  String get nativeBgSaveFailed;

  /// No description provided for @nativeReadFolderFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取文件夹失败：{error}'**
  String nativeReadFolderFailed(String error);

  /// No description provided for @nativeCannotOpenFile.
  ///
  /// In zh, this message translates to:
  /// **'无法打开文件'**
  String get nativeCannotOpenFile;

  /// No description provided for @nativeCannotReadFile.
  ///
  /// In zh, this message translates to:
  /// **'无法读取文件：{error}'**
  String nativeCannotReadFile(String error);

  /// No description provided for @nativeCannotAccessSaveLocation.
  ///
  /// In zh, this message translates to:
  /// **'无法访问所选保存位置'**
  String get nativeCannotAccessSaveLocation;

  /// No description provided for @nativeCannotWriteLocation.
  ///
  /// In zh, this message translates to:
  /// **'无法写入所选保存位置，请重新选择文件夹'**
  String get nativeCannotWriteLocation;

  /// No description provided for @nativeCannotCreate.
  ///
  /// In zh, this message translates to:
  /// **'无法创建{kind}：{name}'**
  String nativeCannotCreate(String kind, String name);

  /// No description provided for @nativeCannotWriteFile.
  ///
  /// In zh, this message translates to:
  /// **'无法写入文件：{error}'**
  String nativeCannotWriteFile(String error);

  /// No description provided for @nativeArchiveFormatError.
  ///
  /// In zh, this message translates to:
  /// **'归档格式错误：{error}'**
  String nativeArchiveFormatError(String error);

  /// No description provided for @nativeZstdFailed.
  ///
  /// In zh, this message translates to:
  /// **'Zstandard 处理失败：{error}'**
  String nativeZstdFailed(String error);

  /// No description provided for @nativeIoFailed.
  ///
  /// In zh, this message translates to:
  /// **'读写失败：{error}'**
  String nativeIoFailed(String error);

  /// No description provided for @nativeInvalidData.
  ///
  /// In zh, this message translates to:
  /// **'Zstandard 数据无效或已损坏'**
  String get nativeInvalidData;

  /// No description provided for @nativeUnknownError.
  ///
  /// In zh, this message translates to:
  /// **'未知错误'**
  String get nativeUnknownError;

  /// No description provided for @nativeCheckStorage.
  ///
  /// In zh, this message translates to:
  /// **'请检查存储空间'**
  String get nativeCheckStorage;

  /// No description provided for @nativeDataCorrupted.
  ///
  /// In zh, this message translates to:
  /// **'数据已损坏'**
  String get nativeDataCorrupted;

  /// No description provided for @nativePermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'权限不足'**
  String get nativePermissionDenied;

  /// No description provided for @nativeStorageOrPermission.
  ///
  /// In zh, this message translates to:
  /// **'存储空间不足或权限不足'**
  String get nativeStorageOrPermission;

  /// No description provided for @storageInternal.
  ///
  /// In zh, this message translates to:
  /// **'内部存储'**
  String get storageInternal;

  /// No description provided for @storageDownloads.
  ///
  /// In zh, this message translates to:
  /// **'下载'**
  String get storageDownloads;

  /// No description provided for @storageDocuments.
  ///
  /// In zh, this message translates to:
  /// **'文档'**
  String get storageDocuments;

  /// No description provided for @storageAppFolder.
  ///
  /// In zh, this message translates to:
  /// **'应用目录'**
  String get storageAppFolder;

  /// No description provided for @storageCard.
  ///
  /// In zh, this message translates to:
  /// **'存储卡 {id}'**
  String storageCard(String id);

  /// No description provided for @storageGeneric.
  ///
  /// In zh, this message translates to:
  /// **'存储'**
  String get storageGeneric;

  /// No description provided for @nativeKindFolder.
  ///
  /// In zh, this message translates to:
  /// **'目录'**
  String get nativeKindFolder;

  /// No description provided for @nativeKindFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get nativeKindFile;

  /// No description provided for @nativeTarTruncated.
  ///
  /// In zh, this message translates to:
  /// **'tar 数据不完整'**
  String get nativeTarTruncated;

  /// No description provided for @nativeTarHeaderIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'tar 头部不完整'**
  String get nativeTarHeaderIncomplete;

  /// No description provided for @nativeTarHeaderChecksum.
  ///
  /// In zh, this message translates to:
  /// **'tar 头部校验和错误'**
  String get nativeTarHeaderChecksum;

  /// No description provided for @nativeTarExtHeaderTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'tar 扩展头过大'**
  String get nativeTarExtHeaderTooLarge;

  /// No description provided for @nativeTarInputEnded.
  ///
  /// In zh, this message translates to:
  /// **'输入文件在写入归档时提前结束'**
  String get nativeTarInputEnded;

  /// No description provided for @nativeInitFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法初始化解压器：{error}'**
  String nativeInitFailed(String error);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'MS':
            return AppLocalizationsZhMs();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
