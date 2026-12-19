// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navCompress => '圧縮';

  @override
  String get navExtract => '解凍';

  @override
  String get navHistory => '履歴';

  @override
  String get navAppearance => '外観';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonClear => 'クリア';

  @override
  String get commonDone => '完了';

  @override
  String get commonRetry => '再試行';

  @override
  String get commonBack => '戻る';

  @override
  String get commonRemove => '削除';

  @override
  String get commonChange => '変更';

  @override
  String get commonSelect => '選択';

  @override
  String get commonCopy => 'コピー';

  @override
  String get commonOpen => '開く';

  @override
  String get commonShare => '共有';

  @override
  String get commonAdd => '追加';

  @override
  String get commonYes => 'はい';

  @override
  String get commonNo => 'いいえ';

  @override
  String get commonMore => 'その他';

  @override
  String get commonFile => 'ファイル';

  @override
  String get commonFolder => 'フォルダ';

  @override
  String get commonDictionary => '辞書';

  @override
  String get commonChecksumOn => 'チェックサム オン';

  @override
  String get commonChecksumOff => 'チェックサム オフ';

  @override
  String get commonLdm => 'LDM';

  @override
  String get commonAppearanceTooltip => '外観とテーマ';

  @override
  String get commonResetLocationTooltip => '既定の保存先に戻す';

  @override
  String get commonDefaultOutputLocation => 'アプリフォルダ/Zstify';

  @override
  String get commonCustomFolder => 'カスタムフォルダ';

  @override
  String get compressSubtitle => 'Zstandard 圧縮スタジオ';

  @override
  String get compressPickFilesTitle => '圧縮するファイルを選択';

  @override
  String get compressPickFolderTitle => '圧縮するフォルダを選択';

  @override
  String get compressAlreadyListed => 'これらの項目はすでにリストにあります';

  @override
  String get compressPickOutputTitle => '保存先を選択';

  @override
  String get compressBusy => '別のタスクを実行中です。しばらくお待ちください。';

  @override
  String get compressCancelled => '圧縮をキャンセルしました';

  @override
  String compressFailed(String error) {
    return '圧縮に失敗しました：$error';
  }

  @override
  String get compressEmptyTitle => '圧縮するものを選択';

  @override
  String get compressEmptyBody => 'ファイルは .zst に直接圧縮され、フォルダは .tar.zst にまとめられます';

  @override
  String get compressChooseFiles => 'ファイルを選択';

  @override
  String get compressChooseFolder => 'フォルダを選択';

  @override
  String get compressQueueTitle => '圧縮する項目';

  @override
  String compressItemCount(num count) {
    return '$count 件';
  }

  @override
  String compressExpandAll(num count) {
    return 'すべて表示（$count 件）';
  }

  @override
  String get compressCollapse => '折りたたむ';

  @override
  String get compressAddFiles => 'ファイルを追加';

  @override
  String get compressAddFolder => 'フォルダを追加';

  @override
  String get compressSingleFileHint => '単一の .zst ファイルに直接圧縮されます';

  @override
  String get compressArchiveHint => 'TAR アーカイブにまとめて Zstandard で圧縮されます';

  @override
  String get compressLevelTitle => '圧縮レベル';

  @override
  String compressLevelSliderLabel(num level) {
    return 'レベル $level';
  }

  @override
  String get compressLevelHint => 'レベル 1–22。高いほどサイズは小さくなりますが、時間がかかります。';

  @override
  String get compressHighLevelWarning =>
      'レベル 19 以上は大幅に遅くなり、メモリも多く使います。大きなファイル向けです。';

  @override
  String get compressOptionsTitle => '圧縮オプション';

  @override
  String get compressAdvanced => '詳細設定';

  @override
  String compressStrategyPill(String strategy) {
    return '戦略 $strategy';
  }

  @override
  String compressWindowPill(num log) {
    return 'ウィンドウ $log';
  }

  @override
  String get compressOutputName => '出力ファイル名';

  @override
  String get compressSaveTo => '保存先';

  @override
  String get compressStart => '圧縮を開始';

  @override
  String get compressPrivacyNote => 'すべて端末内で処理。通信もアップロードもありません';

  @override
  String get levelBolt => '最速';

  @override
  String get levelFast => '高速';

  @override
  String get levelBalanced => 'バランス';

  @override
  String get levelHigh => '高圧縮';

  @override
  String get levelExtreme => '極限';

  @override
  String get levelInsane => '限界';

  @override
  String get levelBoltDesc => '速度優先';

  @override
  String get levelFastDesc => '日常使いに最適';

  @override
  String get levelBalancedDesc => 'サイズと速度のバランス';

  @override
  String get levelHighDesc => 'より小さいサイズ';

  @override
  String get levelExtremeDesc => '遅いがより小さく';

  @override
  String get levelInsaneDesc => '圧縮の限界を追求';

  @override
  String get extractTitle => 'アーカイブを解凍';

  @override
  String get extractSubtitle => 'Zstandard 単一ファイルと TAR アーカイブ';

  @override
  String get extractPickArchivesTitle => 'アーカイブを選択';

  @override
  String get extractAlreadyListed => 'これらのアーカイブはすでにリストにあります';

  @override
  String get extractPickDictionaryTitle => '辞書を選択';

  @override
  String get extractPickOutputTitle => '展開先を選択';

  @override
  String get extractCancelled => '解凍をキャンセルしました';

  @override
  String extractFailed(String error) {
    return '解凍に失敗しました：$error';
  }

  @override
  String get extractEmptyTitle => '.zst または .tar.zst アーカイブを開く';

  @override
  String get extractEmptyBody => '.zst と .tar.zst に対応。複数まとめて解凍できます';

  @override
  String get extractQueueTitle => '解凍するアーカイブ';

  @override
  String extractArchiveCount(num count) {
    return '$count 個';
  }

  @override
  String get extractAddArchive => 'アーカイブを追加';

  @override
  String get extractTapHint => 'アーカイブをタップすると、構成やファイル内容、展開のプレビューを確認できます';

  @override
  String get extractOptionsTitle => '解凍オプション';

  @override
  String get extractConflictLabel => '同名ファイルの処理';

  @override
  String get extractDictionaryTitle => '解凍用辞書';

  @override
  String get extractDictionarySelected => '辞書を選択済み';

  @override
  String get extractDictionaryNone => '辞書なし（辞書で圧縮したアーカイブには必要）';

  @override
  String get extractRemoveDictionary => '辞書を削除';

  @override
  String get extractTo => '展開先';

  @override
  String get extractStart => '解凍を開始';

  @override
  String get extractSafetyNote => 'チェックサムは自動検証され、安全でない項目はスキップされます';

  @override
  String get conflictRename => '自動リネーム';

  @override
  String get conflictRenameDesc => '両方のファイルを残し、新しいファイルに番号を付けます';

  @override
  String get conflictOverwrite => '上書き';

  @override
  String get conflictOverwriteDesc => '展開したファイルで既存の同名ファイルを置き換えます';

  @override
  String get conflictSkip => 'スキップ';

  @override
  String get conflictSkipDesc => '既存のファイルを残し、同名項目は書き込みません';

  @override
  String get historyTitle => '履歴';

  @override
  String get historySubtitle => '最近の圧縮・解凍の記録';

  @override
  String get historyClearTitle => '履歴をすべて削除しますか？';

  @override
  String get historyClearBody => 'すべての圧縮・解凍の記録を削除します。実際のファイルは削除されません。';

  @override
  String get historyEmptyTitle => '履歴はまだありません';

  @override
  String get historyEmptyBody => '圧縮や解凍を完了すると、ここに記録されます';

  @override
  String get historyReportTitle => '圧縮レポート';

  @override
  String get historyTotalSaved => '累計削減量';

  @override
  String get historyAvgRatio => '平均圧縮率';

  @override
  String get historyTotalOps => '操作回数';

  @override
  String historySaved(String percent) {
    return '$percent 削減';
  }

  @override
  String historyIncreased(String percent) {
    return '$percent 増加';
  }

  @override
  String historyExtractedItems(num count) {
    return '$count 件を解凍';
  }

  @override
  String get historyMetricOriginal => '元のサイズ';

  @override
  String get historyMetricCompressed => '圧縮後';

  @override
  String get historyMetricRatio => '圧縮率';

  @override
  String get historyMetricSaved => '削減容量';

  @override
  String get historyMetricElapsed => '所要時間';

  @override
  String get historyMetricArchiveType => 'アーカイブ形式';

  @override
  String get historyMetricArchiveSize => 'アーカイブサイズ';

  @override
  String get historyMetricExtracted => '展開後';

  @override
  String get historyMetricOutputCount => '出力数';

  @override
  String get historyMetricResultType => '結果の種類';

  @override
  String get historyRecordCompress => '圧縮';

  @override
  String get historyRecordExtract => '解凍';

  @override
  String historyRecordHeader(String type, String time) {
    return '$type · $time';
  }

  @override
  String get historySavedLocation => '保存先';

  @override
  String get historyCopyPath => 'パスをコピー';

  @override
  String get historyPathCopied => 'パスをコピーしました';

  @override
  String get historyPreviewArchive => 'アーカイブをプレビュー';

  @override
  String get historyShareFile => 'ファイルを共有';

  @override
  String get historyOpenFile => 'ファイルを開く';

  @override
  String get historyDeleteRecord => 'この記録を削除';

  @override
  String get historyCannotShare => 'このファイルを共有できません';

  @override
  String get historyNoAppOpen => 'このファイルを開けるアプリがありません';

  @override
  String historyShareTitle(String name) {
    return '$name を共有';
  }

  @override
  String historyCountItems(num count) {
    return '$count 件';
  }

  @override
  String historyMultiOutput(num count) {
    return '$count 件の出力';
  }

  @override
  String get historyExtractDefault => '展開結果';

  @override
  String historyPathEtc(String path) {
    return '$path ほか';
  }

  @override
  String historySummaryExtractedFiles(num count) {
    return '$count 個のファイルを解凍';
  }

  @override
  String historySummaryConflict(String policy) {
    return '同名処理：$policy';
  }

  @override
  String get historySummaryUsedDictionary => '辞書を使用';

  @override
  String historySummarySkippedArchives(num count) {
    return '$count 個のアーカイブをスキップ';
  }

  @override
  String historySummarySkippedEntries(num count) {
    return '$count 項目をスキップ';
  }

  @override
  String get appearanceTitle => '外観とテーマ';

  @override
  String get appearanceSubtitle => '背景画像、ぼかし、Monet カラー';

  @override
  String get appearanceReset => '外観をリセット';

  @override
  String get appearanceResetTitle => '外観をリセットしますか？';

  @override
  String get appearanceResetBody =>
      '背景画像を削除し、プリセット配色・既定のぼかし・システム連動のダークモードに戻します。';

  @override
  String get appearanceRestored => '外観をリセットしました';

  @override
  String get appearanceImageUnreadable => '選択した画像を読み込めません';

  @override
  String get appearanceBgApplied => '背景画像を適用し、Monet で色を抽出しました';

  @override
  String get appearanceBgAppliedNoColor => '背景画像は適用しましたが、テーマカラーを抽出できませんでした';

  @override
  String get appearanceBgRemoved => '背景画像を削除しました';

  @override
  String get appearancePickBgFirst => '先に背景画像を選択してください';

  @override
  String get appearanceRecolored => '背景画像から色を再抽出しました';

  @override
  String get appearanceExtractFailed => '背景画像からテーマカラーを抽出できませんでした';

  @override
  String get appearanceDynamicUnsupported =>
      'この端末はダイナミックカラーに対応していません（Android 12 以上が必要）';

  @override
  String get appearancePickBgForMonet =>
      '先に背景画像を選択してください。Monet が画像からテーマカラーを抽出します';

  @override
  String get appearanceSectionBackground => '背景画像';

  @override
  String get appearanceSectionBackgroundSub => 'カスタム背景とリアルタイムのガウスぼかし';

  @override
  String get appearanceSectionColor => 'テーマカラー';

  @override
  String get appearanceSectionColorSub =>
      '背景画像から Monet 配色を抽出、またはプリセットやシステムのダイナミックカラーを選択';

  @override
  String get appearanceSectionDark => 'ダークモード';

  @override
  String get appearanceSectionDarkSub => 'ライト、ダーク、またはシステムに合わせる';

  @override
  String get appearanceSectionLanguage => '言語';

  @override
  String get appearanceSectionLanguageSub => '表示言語';

  @override
  String get appearanceSectionAbout => 'このアプリについて';

  @override
  String get appearanceSectionAboutSub => 'エンジンのバージョンとアプリ情報';

  @override
  String get appearancePreviewLive => 'ライブプレビュー';

  @override
  String appearancePreviewMeta(String blur, String dim, String source) {
    return 'ぼかし $blur σ · 暗転 $dim% · $source';
  }

  @override
  String get appearanceSourceWallpaper => '背景画像';

  @override
  String get appearanceSourceGradient => 'テーマのグラデーション';

  @override
  String get appearanceSampleButton => 'サンプルボタン';

  @override
  String get appearanceSecondaryAction => 'サブ操作';

  @override
  String get appearanceBgAppliedTitle => 'カスタム背景を適用済み';

  @override
  String get appearanceBgAppliedDesc => '画像はアプリ専用領域にコピーされ、ぼかしと暗転はリアルタイムで描画されます';

  @override
  String get appearanceBgNoneTitle => '背景画像が未選択です';

  @override
  String get appearanceBgNoneDesc => '既定ではテーマカラーのグラデーションを使用します';

  @override
  String get appearanceChangeImage => '画像を変更';

  @override
  String get appearanceChooseImage => '画像を選択';

  @override
  String get appearanceRemoveBg => '背景を削除';

  @override
  String get appearanceProcessing => '画像を処理してテーマカラーを抽出中…';

  @override
  String get appearanceBlur => 'ガウスぼかし';

  @override
  String get appearanceBlurDesc => '背景画像をリアルタイムでぼかします（0 でオフ）';

  @override
  String get appearanceDim => '暗転オーバーレイ';

  @override
  String get appearanceDimDesc => '背景を暗くして、文字やカードを見やすくします';

  @override
  String get appearanceBlurHint => '背景画像を選択すると、ガウスぼかしと暗転を調整できます。';

  @override
  String get appearanceDynamicNote => 'システムのダイナミックカラーには Android 12 以上が必要です。';

  @override
  String get appearanceDynamicBanner =>
      '現在の配色は壁紙のダイナミックカラー（Android 12 以上の Material You）によるものです。「背景から抽出」または「プリセット」を選ぶと、スタイルとコントラストを調整できます。';

  @override
  String get appearanceColorStyle => 'カラースタイル';

  @override
  String get appearanceStyleDisabledNote =>
      'ダイナミックカラーでは、スタイルとコントラストはシステムが決定します。';

  @override
  String get appearanceContrast => 'コントラスト';

  @override
  String get appearancePresetSeed => 'プリセットのシードカラー';

  @override
  String get appearanceMonetTitle => 'Monet テーマカラー';

  @override
  String appearanceMonetSeed(String color) {
    return 'シード $color · 背景画像から自動抽出';
  }

  @override
  String get appearanceMonetNone => '背景画像からまだ色を抽出していません';

  @override
  String get appearanceExtracting => '抽出中';

  @override
  String get appearanceRecolor => '再抽出';

  @override
  String get appearanceMonetHintRefresh => '「再抽出」をタップして、背景画像からテーマカラーを抽出します。';

  @override
  String get appearanceMonetHintPick => '先に背景画像を選択してください。Monet が自動で色を抽出します。';

  @override
  String get appearanceThemeSystem => 'システムに合わせる';

  @override
  String get appearanceThemeLight => 'ライト';

  @override
  String get appearanceThemeDark => 'ダーク';

  @override
  String get appearanceAboutApp => 'アプリ';

  @override
  String get appearanceAboutEngine => '圧縮エンジン';

  @override
  String get appearanceAboutUi => 'インターフェース';

  @override
  String get appearancePrivacy => '圧縮も解凍もすべて端末内で完了します。通信もアップロードもありません。';

  @override
  String get appearanceLicenses => 'オープンソースライセンス';

  @override
  String get appearanceLangSystem => 'システムに従う';

  @override
  String get appearanceLangChinese => '简体中文';

  @override
  String get appearanceLangEnglish => 'English';

  @override
  String get appearanceLangJapanese => '日本語';

  @override
  String get appearanceLangKorean => '한국어';

  @override
  String get appearanceLangMicrosoft => 'Microsoft風中国語';

  @override
  String get colorSourceMonet => '背景から抽出';

  @override
  String get colorSourceMonetDesc => 'Monet アルゴリズムが背景画像からテーマカラーを抽出します';

  @override
  String get colorSourcePreset => 'プリセット';

  @override
  String get colorSourcePresetDesc => '厳選された Material シードカラーから選択';

  @override
  String get colorSourceDynamic => 'システム';

  @override
  String get colorSourceDynamicDesc => 'Android 12 以上の壁紙に合わせて色を決定';

  @override
  String get variantTonalSpot => 'トーン';

  @override
  String get variantTonalSpotDesc => '定番の柔らかな Material You 配色';

  @override
  String get variantExpressive => '表現力';

  @override
  String get variantExpressiveDesc => '色相をずらした、遊び心のある配色';

  @override
  String get variantVibrant => 'ビビッド';

  @override
  String get variantVibrantDesc => '高彩度で大胆、鮮やか';

  @override
  String get variantContent => 'コンテンツ';

  @override
  String get variantContentDesc => 'シードカラーに忠実';

  @override
  String get variantFidelity => '忠実';

  @override
  String get variantFidelityDesc => '高い彩度を保ちながらシードカラーを維持';

  @override
  String get variantNeutral => 'ニュートラル';

  @override
  String get variantNeutralDesc => 'ほぼグレーで落ち着いた印象';

  @override
  String get variantMonochrome => 'モノクロ';

  @override
  String get variantMonochromeDesc => '純粋なグレースケールのミニマル配色';

  @override
  String get variantRainbow => 'レインボー';

  @override
  String get variantRainbowDesc => '弾けるような遊び心のある配色';

  @override
  String get variantFruitSalad => 'フルーツサラダ';

  @override
  String get variantFruitSaladDesc => '爽やかなコントラスト配色';

  @override
  String get contrastStandard => '標準';

  @override
  String get contrastMedium => '中';

  @override
  String get contrastHigh => '高';

  @override
  String get seedIndigo => 'インディゴ';

  @override
  String get seedBerry => 'ベリー';

  @override
  String get seedCoral => 'コーラル';

  @override
  String get seedAmber => 'アンバー';

  @override
  String get seedMoss => 'モスグリーン';

  @override
  String get seedTeal => 'ターコイズ';

  @override
  String get seedOcean => 'オーシャン';

  @override
  String get seedUltramarine => 'ウルトラマリン';

  @override
  String get seedViolet => 'バイオレット';

  @override
  String get seedRose => 'ローズ';

  @override
  String get seedMocha => 'モカ';

  @override
  String get seedOlive => 'オリーブ';

  @override
  String get strategyAuto => '自動';

  @override
  String get strategyAutoDesc => '圧縮レベルに任せます（推奨）';

  @override
  String get strategyFast => '高速 fast';

  @override
  String get strategyFastDesc => '最速だが圧縮率は低め';

  @override
  String get strategyDfast => 'ダブル高速 dfast';

  @override
  String get strategyDfastDesc => '高速で圧縮率はやや良好';

  @override
  String get strategyGreedy => '貪欲 greedy';

  @override
  String get strategyGreedyDesc => 'ブロックごとに良い一致を探す';

  @override
  String get strategyLazy => '遅延 lazy';

  @override
  String get strategyLazyDesc => '一歩先まで見て判断';

  @override
  String get strategyLazy2 => '遅延 2 lazy2';

  @override
  String get strategyLazy2Desc => '二歩先まで見て判断';

  @override
  String get strategyBtlazy2 => '二分木遅延 btlazy2';

  @override
  String get strategyBtlazy2Desc => '二分木探索＋遅延マッチング';

  @override
  String get strategyBtopt => '最適二分木 btopt';

  @override
  String get strategyBtoptDesc => '最適な解析を目指す';

  @override
  String get strategyBtultra => '超最適二分木 btultra';

  @override
  String get strategyBtultraDesc => 'より深い探索で低速';

  @override
  String get strategyBtultra2 => '極限二分木 btultra2';

  @override
  String get strategyBtultra2Desc => '最強の探索で最も低速';

  @override
  String get previewTitle => 'アーカイブプレビュー';

  @override
  String get previewFallbackArchive => 'アーカイブ';

  @override
  String get previewShare => 'アーカイブを共有';

  @override
  String get previewNoShareApp => '共有できるアプリがありません';

  @override
  String get previewReadingSem => 'アーカイブを読み込み中';

  @override
  String get previewReading => 'アーカイブの構成を読み込み中…';

  @override
  String get previewReadingDesc =>
      'TAR アーカイブは内容一覧のためにストリーム展開するため、大きいものは少しお待ちください。';

  @override
  String get previewCannot => 'このアーカイブをプレビューできません';

  @override
  String previewReadFailed(String error) {
    return 'アーカイブの読み込みに失敗しました：$error';
  }

  @override
  String get previewZstdSingle => 'Zstandard 単一ファイル';

  @override
  String get previewArchiveSize => 'アーカイブサイズ';

  @override
  String get previewExtractedSize => '展開後のサイズ';

  @override
  String get previewRatio => '圧縮率';

  @override
  String get previewContentUnknown => '不明（ストリーミングフレーム）';

  @override
  String get previewFrameHeader => 'フレームヘッダー';

  @override
  String get previewFrameHeaderSub =>
      'Zstandard のフレームヘッダー（RFC 8878）から展開せずに読み取れます';

  @override
  String get previewMagic => 'マジック';

  @override
  String get previewContentSize => 'フレーム内容サイズ';

  @override
  String previewContentSizeValue(String size, String bytes) {
    return '$size（$bytes バイト）';
  }

  @override
  String get previewNotInHeader => 'ヘッダーに未記録';

  @override
  String get previewChecksum => '内容チェックサム';

  @override
  String get previewChecksumEnabled => '有効（xxHash64）';

  @override
  String get previewDisabled => '無効';

  @override
  String get previewDictId => '辞書 ID';

  @override
  String get previewNoDictionary => '辞書なし';

  @override
  String get previewWindowSize => 'ウィンドウサイズ';

  @override
  String previewWindowSizeValue(String size, num log) {
    return '$size（ウィンドウログ $log）';
  }

  @override
  String get previewSingleSegment => 'シングルセグメント';

  @override
  String get previewYes => 'はい（単一セグメントフレーム）';

  @override
  String get previewContentPreview => '内容プレビュー';

  @override
  String get previewContentPreviewSub =>
      '展開後の先頭 64 KB のテキスト、または 8 MB の画像を読み込みます';

  @override
  String get previewContentPreviewSubLive => 'リアルタイムで展開し、内容の種類を判別';

  @override
  String get previewLoadingSem => '内容プレビューを読み込み中';

  @override
  String get previewExtracting => 'プレビューを展開中…';

  @override
  String get previewUnavailable => 'プレビューを生成できません';

  @override
  String get previewOutputName => '展開後のファイル名';

  @override
  String get previewTarArchive => 'TAR + Zstandard アーカイブ';

  @override
  String get previewArchiveShort => 'アーカイブ';

  @override
  String get previewAfterExtract => '展開後';

  @override
  String previewFileCount(num count) {
    return '$count 個のファイル';
  }

  @override
  String previewDirCount(num count) {
    return '$count 個のフォルダ';
  }

  @override
  String get previewChecksumPillOn => 'チェックサム有効';

  @override
  String get previewChecksumPillOff => 'チェックサム未記録';

  @override
  String get previewFrameSizeKnown => 'フレームサイズ既知';

  @override
  String get previewStreamingFrame => 'ストリーミングフレーム';

  @override
  String previewDictIdPill(num id) {
    return '辞書 ID $id';
  }

  @override
  String get previewSearchHint => 'パスを検索…';

  @override
  String get previewClearSearch => '検索をクリア';

  @override
  String previewAllEntries(num count) {
    return '全 $count 件';
  }

  @override
  String previewMatches(num count) {
    return '$count 件一致';
  }

  @override
  String get previewTapFile => 'ファイルをタップすると内容をプレビュー';

  @override
  String previewTruncated(num count) {
    return 'アーカイブの項目が $count 件を超えるため、先頭 $count 件のみ表示しています。展開には影響しません。';
  }

  @override
  String previewUnsafe(num count) {
    return '安全でない、または非対応の項目を $count 件無視しました（絶対パスやシンボリックリンクなど）。';
  }

  @override
  String get previewEmptyArchive => '一覧できるファイルがありません';

  @override
  String previewNoMatch(String query) {
    return '「$query」に一致する項目はありません';
  }

  @override
  String get previewEmptyArchiveDesc => '空のフォルダだけのアーカイブかもしれません。';

  @override
  String get previewNoMatchDesc => '短いキーワードを試すか、検索をクリアしてください。';

  @override
  String previewImageMeta(String size, String truncated) {
    return '画像プレビュー · $size$truncated';
  }

  @override
  String get previewImageTruncated => '（データ不完全）';

  @override
  String get previewImageEmpty => '画像データが空です';

  @override
  String get previewTextEmpty => '（空のテキスト）';

  @override
  String previewTextTruncated(String size) {
    return 'プレビューは省略されています · 全体サイズ $size';
  }

  @override
  String previewTextContent(String size) {
    return 'テキスト · $size';
  }

  @override
  String get previewCopied => 'プレビューテキストをコピーしました';

  @override
  String get previewBinaryEmpty => '（空）';

  @override
  String previewBinaryMeta(String size) {
    return 'バイナリ · $size · 先頭バイトのみ 16 進表示';
  }

  @override
  String get previewTooLarge =>
      'プレビュー上限（テキスト 64 KB / 画像 8 MB）を超えています。展開して全体を確認してください。';

  @override
  String get previewDirEntry => 'これはフォルダの項目です。';

  @override
  String get previewUnsupported => 'この種類の内容はまだプレビューできません。';

  @override
  String previewFailed(String error) {
    return 'プレビューに失敗しました：$error';
  }

  @override
  String get previewEntryLoadingSem => '項目のプレビューを読み込み中';

  @override
  String get previewEntryExtracting => 'この項目を展開して読み込み中…';

  @override
  String get browserAppBrowser => 'アプリ内ファイルブラウザ';

  @override
  String get browserReading => '読み込み中…';

  @override
  String browserFolderSummary(String name, num count) {
    return '$name · $count 個のフォルダ';
  }

  @override
  String browserFilesSummary(String name, num folders, num files) {
    return '$name · $folders 個のフォルダ · $files 個のファイル';
  }

  @override
  String get browserUseSystemPicker => 'システムの選択画面を使う';

  @override
  String get browserHideHidden => '隠しファイルを隠す';

  @override
  String get browserShowHidden => '隠しファイルを表示';

  @override
  String browserReadFailed(String error) {
    return 'フォルダの読み込みに失敗しました：$error';
  }

  @override
  String get browserRoot => 'ルート';

  @override
  String get browserPermTitle => 'アプリ内ブラウズにはファイル権限が必要です';

  @override
  String get browserPermBody =>
      '「すべてのファイルへのアクセス」を許可すると、システムの選択画面を経ずに、ファイルマネージャーのように直接閲覧・選択できます。';

  @override
  String get browserGrant => '許可する';

  @override
  String get browserReadingFolderSem => 'フォルダを読み込み中';

  @override
  String get browserReadingFolder => 'フォルダを読み込み中…';

  @override
  String get browserCannotRead => 'このフォルダを読み込めません';

  @override
  String get browserBackToRoot => 'ルートに戻る';

  @override
  String get browserSystemPicker => 'システムの選択画面';

  @override
  String get browserNoSubfolders => 'サブフォルダはありません';

  @override
  String get browserFolderEmpty => 'このフォルダは空です';

  @override
  String get browserEmptyHint => '上のボタンで一つ上に戻るか、保存場所を切り替えられます。';

  @override
  String get browserFolders => 'フォルダ';

  @override
  String get browserFiles => 'ファイル';

  @override
  String browserFileCount(num count) {
    return '$count 個';
  }

  @override
  String get browserParentFolder => '一つ上へ';

  @override
  String get browserSelectedNone => '未選択';

  @override
  String browserSelectedCount(num count) {
    return '$count 件選択中';
  }

  @override
  String get browserCurrentFolder => '現在のフォルダ';

  @override
  String get browserTapToSelect => 'ファイルをタップして選択';

  @override
  String get browserTapToDeselect => 'もう一度タップで選択解除';

  @override
  String get browserSelectFolder => 'このフォルダを選択';

  @override
  String get browserTypeZstd => 'Zstandard アーカイブ';

  @override
  String get browserTypeImage => '画像';

  @override
  String get browserTypeAudio => '音声';

  @override
  String get browserTypeVideo => '動画';

  @override
  String get browserTypeArchive => '圧縮ファイル';

  @override
  String get browserTypePdf => 'PDF';

  @override
  String get browserTypeApk => 'APK';

  @override
  String get browserTypeDocument => 'ドキュメント';

  @override
  String get browserTypeFile => 'ファイル';

  @override
  String get advTitle => '高度な圧縮設定';

  @override
  String get advSubtitle => 'Zstandard エンコーダーの動作を細かく調整';

  @override
  String get advReset => '推奨値に戻す';

  @override
  String get advGroupBasic => '基本';

  @override
  String get advChecksum => '内容チェックサム';

  @override
  String get advChecksumDesc =>
      'フレーム末尾に xxHash64 チェックサムを書き込み、解凍時に整合性を自動検証します。サイズはわずかに増えます';

  @override
  String get advThreads => 'スレッド数';

  @override
  String get advThreadsSingle => '1（シングルスレッド）';

  @override
  String advThreadsValue(num count) {
    return '$count スレッド';
  }

  @override
  String get advThreadsDesc => 'ブロック単位で並列圧縮するため通常は高速。小さいファイルでは効果が限定的です';

  @override
  String get advIncludeHidden => '隠しファイルを含める';

  @override
  String get advIncludeHiddenDesc =>
      'フォルダをまとめるときに . で始まるファイルとフォルダを含めます（TAR アーカイブのみ）';

  @override
  String get advGroupLdm => '長距離マッチング（LDM）';

  @override
  String get advLdmEnable => '長距離マッチングを有効にする';

  @override
  String get advLdmEnableDesc =>
      '大きなファイル内の離れた重複データを見つけます。大きなアーカイブや重複の多いデータ向けですが、メモリ使用量が増えます';

  @override
  String get advLdmWindowLog => 'LDM ウィンドウログ';

  @override
  String advWindowValue(num log, String size) {
    return '$log · $size ウィンドウ';
  }

  @override
  String get advLdmWindowDesc => 'ウィンドウを大きくすると、より遠くの重複を見つけられますが、メモリを多く使います';

  @override
  String get advGroupWindow => 'ウィンドウと戦略';

  @override
  String get advWindowLog => 'ウィンドウログ（windowLog）';

  @override
  String get advWindowLogDesc => '既定では圧縮レベルから自動決定。手動で設定するとマッチングウィンドウを固定します';

  @override
  String get advStrategy => '圧縮戦略';

  @override
  String get advMatchStrategy => 'マッチング戦略';

  @override
  String get advExpert => 'エキスパート調整';

  @override
  String get advExpertSub => 'ハッシュや探索などの内部パラメータを手動で上書き';

  @override
  String get advHashLog => 'ハッシュログ（hashLog）';

  @override
  String get advHashLogDesc => 'ハッシュテーブルの大きさ。大きいほど長い一致を見つけやすくなります';

  @override
  String get advChainLog => 'チェーンログ（chainLog）';

  @override
  String get advChainLogDesc => 'マッチチェーンの大きさ。探索の深さとメモリ使用量に影響します';

  @override
  String get advSearchLog => '探索ログ（searchLog）';

  @override
  String get advSearchLogDesc => '各探索ステップの試行回数。多いほど低速ですが圧縮率は向上します';

  @override
  String get advMinMatch => '最小一致長（minMatch）';

  @override
  String get advMinMatchDesc => '許容する最小の一致長（3–7）';

  @override
  String get advTargetLength => '目標長（targetLength）';

  @override
  String get advTargetLengthDesc => '高速戦略で一致探索を打ち切る長さ。大きいほど圧縮率がやや向上します';

  @override
  String advTargetLengthValue(num value) {
    return '$value バイト';
  }

  @override
  String get advExpertNote => '既定値は圧縮レベルによって異なります。調整内容が明確でない限りはオフのままを推奨します。';

  @override
  String get advDictTitle => '圧縮辞書';

  @override
  String get advDictNone => '辞書なし（任意）';

  @override
  String get advDictNote =>
      '辞書は小さいファイルの圧縮率を高めます。解凍時には同じ辞書が必要です。辞書はアーカイブに書き込まれません。';

  @override
  String get resultCompressDone => '圧縮が完了しました';

  @override
  String resultGrew(String percent) {
    return '$percent 増加';
  }

  @override
  String resultSaved(String percent) {
    return '$percent 削減';
  }

  @override
  String get resultOriginal => '元';

  @override
  String get resultOriginalSize => '元のサイズ';

  @override
  String get resultCompressed => '圧縮後';

  @override
  String get resultElapsed => '所要時間';

  @override
  String get resultAvgSpeed => '平均速度';

  @override
  String get resultArchiveInfo => 'アーカイブ情報';

  @override
  String resultLevel(num level) {
    return 'レベル $level';
  }

  @override
  String resultFilesDirs(num files, num dirs) {
    return '$files ファイル · $dirs フォルダ';
  }

  @override
  String get resultSingleFrame => '単一フレームのストリーム圧縮';

  @override
  String get resultSavedLocation => '保存先';

  @override
  String get resultCopiedPath => '保存先をコピーしました';

  @override
  String get resultExtractDone => '解凍が完了しました';

  @override
  String resultExtractedTo(String path) {
    return '$path に展開しました';
  }

  @override
  String get resultFilesExtracted => 'ファイルを展開しました';

  @override
  String resultFilesCount(num count) {
    return '$count 個';
  }

  @override
  String get resultExtractedFiles => '解凍したファイル';

  @override
  String get resultExtractedSize => '展開後のサイズ';

  @override
  String get resultArchiveSize => 'アーカイブサイズ';

  @override
  String resultSkippedArchives(num count) {
    return 'ポリシーにより $count 個のアーカイブをスキップ';
  }

  @override
  String resultSkippedEntries(num count) {
    return '同名・安全でない・非対応の項目を $count 件スキップ';
  }

  @override
  String get resultOutputs => '出力内容';

  @override
  String resultOutputsSub(num archives, num count) {
    return '$archives 個のアーカイブ · $count 件の出力';
  }

  @override
  String get resultOutputFallback => '出力';

  @override
  String resultOutputDirMeta(num files, String size, String path) {
    return '$files 個のファイル · $size · $path';
  }

  @override
  String get progressPreparing => '準備中';

  @override
  String get progressTaskSem => 'タスクの進捗';

  @override
  String get progressPrepareCompress => '圧縮の準備中';

  @override
  String get progressPrepareExtract => '解凍の準備中';

  @override
  String get progressCalculatingTotal => '合計を計算中…';

  @override
  String get progressSpeed => '速度';

  @override
  String get progressEta => '残り時間';

  @override
  String get progressCalculating => '計算中';

  @override
  String get progressWritten => '書き込み済み';

  @override
  String get progressExtractProgress => '解凍の進捗';

  @override
  String get progressNote =>
      '圧縮と解凍は端末内のバックグラウンドスレッドで実行されます。このパネルを閉じてもタスクは中断されません。下部の進捗ピルから再度開けます。';

  @override
  String get progressCancelling => 'キャンセル中…';

  @override
  String get progressCancelTask => 'タスクをキャンセル';

  @override
  String get progressTaskActiveSem => 'タスク実行中';

  @override
  String get phasePreparing => '準備中';

  @override
  String get phaseScanning => 'ファイルを準備中';

  @override
  String get phaseCompressing => '圧縮中';

  @override
  String get phaseExtracting => '解凍中';

  @override
  String get phaseFinalizing => '書き込み中';

  @override
  String get phaseDone => '完了';

  @override
  String get phaseCancelled => 'キャンセル済み';

  @override
  String get phaseIdle => '待機中';

  @override
  String progressFoundFiles(num count) {
    return '$count 個のファイルを検出';
  }

  @override
  String get speedTitle => '高速モードを有効にする';

  @override
  String get speedDesc =>
      '「すべてのファイルへのアクセス」を許可するとファイルを直接読み書きでき、圧縮速度が 10 倍以上になることがあります。未許可時はシステムの選択画面に切り替わります。';

  @override
  String fmtDurationMs(num ms) {
    return '$ms ミリ秒';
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
    return '$hours 時間 $minutes 分';
  }

  @override
  String get fmtEtaCalculating => '計算中';

  @override
  String get fmtEtaUnderOneSecond => '1 秒未満';

  @override
  String fmtEtaAbout(String duration) {
    return '約 $duration';
  }

  @override
  String fmtToday(String time) {
    return '今日 $time';
  }

  @override
  String fmtYesterday(String time) {
    return '昨日 $time';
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
  String get nativeBusy => '別のタスクを実行中です。完了を待つかキャンセルしてください。';

  @override
  String get nativeCancelled => 'キャンセルしました';

  @override
  String get nativeOperationFailed => '操作に失敗しました';

  @override
  String get nativeUnavailable => 'ローカルエンジンが利用できません（Android のみ対応）';

  @override
  String get nativeNoInput => 'ファイルがまだ選択されていません';

  @override
  String get nativeNoArchive => 'アーカイブがまだ選択されていません';

  @override
  String get nativeNothingToCompress => '圧縮する内容がありません';

  @override
  String get nativeNotZstd => '有効な Zstandard ファイルではありません（zstd マジックがありません）';

  @override
  String get nativeChecksumMismatch => '内容チェックサムが一致しません。アーカイブが破損している可能性があります';

  @override
  String get nativeDictMismatch => '辞書が一致しないか不足しています。正しい辞書を選択してください';

  @override
  String get nativeOutOfMemory => 'メモリ不足です。圧縮レベル、スレッド数、ウィンドウログを下げて再試行してください';

  @override
  String get nativeDictTooLarge => '辞書ファイルが大きすぎます（上限 16 MB）';

  @override
  String get nativeDictEmpty => '辞書ファイルが空です';

  @override
  String get nativeNeedAllFiles => 'アプリ内ブラウズには「すべてのファイルへのアクセス」権限が必要です';

  @override
  String get nativeFolderMissing => 'フォルダが存在しません';

  @override
  String get nativeNotAFolder => '有効なフォルダではありません';

  @override
  String get nativeFolderPermission => 'フォルダを読み込めません（権限不足）';

  @override
  String get nativeCannotAccessFolder => '選択したフォルダにアクセスできません。もう一度選択してください';

  @override
  String get nativeImageDecode => '選択した画像をデコードできません';

  @override
  String get nativeBgSaveFailed => '背景画像の保存に失敗しました';

  @override
  String nativeReadFolderFailed(String error) {
    return 'フォルダの読み込みに失敗しました：$error';
  }

  @override
  String get nativeCannotOpenFile => 'ファイルを開けません';

  @override
  String nativeCannotReadFile(String error) {
    return 'ファイルを読み込めません：$error';
  }

  @override
  String get nativeCannotAccessSaveLocation => '選択した保存先にアクセスできません';

  @override
  String get nativeCannotWriteLocation => '選択した保存先に書き込めません。フォルダをもう一度選択してください';

  @override
  String nativeCannotCreate(String kind, String name) {
    return '$kindを作成できません：$name';
  }

  @override
  String nativeCannotWriteFile(String error) {
    return 'ファイルに書き込めません：$error';
  }

  @override
  String nativeArchiveFormatError(String error) {
    return 'アーカイブ形式エラー：$error';
  }

  @override
  String nativeZstdFailed(String error) {
    return 'Zstandard の処理に失敗しました：$error';
  }

  @override
  String nativeIoFailed(String error) {
    return '読み書きに失敗しました：$error';
  }

  @override
  String get nativeInvalidData => 'Zstandard データが無効か破損しています';

  @override
  String get nativeUnknownError => '不明なエラー';

  @override
  String get nativeCheckStorage => '空き容量を確認してください';

  @override
  String get nativeDataCorrupted => 'データが破損しています';

  @override
  String get nativePermissionDenied => '権限が不足しています';

  @override
  String get nativeStorageOrPermission => '空き容量不足か権限不足です';

  @override
  String get storageInternal => '内部ストレージ';

  @override
  String get storageDownloads => 'ダウンロード';

  @override
  String get storageDocuments => 'ドキュメント';

  @override
  String get storageAppFolder => 'アプリフォルダ';

  @override
  String storageCard(String id) {
    return 'SD カード $id';
  }

  @override
  String get storageGeneric => 'ストレージ';

  @override
  String get nativeKindFolder => 'フォルダ';

  @override
  String get nativeKindFile => 'ファイル';

  @override
  String get nativeTarTruncated => 'tar データが不完全です';

  @override
  String get nativeTarHeaderIncomplete => 'tar ヘッダーが不完全です';

  @override
  String get nativeTarHeaderChecksum => 'tar ヘッダーのチェックサムが正しくありません';

  @override
  String get nativeTarExtHeaderTooLarge => 'tar 拡張ヘッダーが大きすぎます';

  @override
  String get nativeTarInputEnded => 'アーカイブ書き込み中に入力ファイルが途中で終了しました';

  @override
  String nativeInitFailed(String error) {
    return '解凍器を初期化できません：$error';
  }
}
