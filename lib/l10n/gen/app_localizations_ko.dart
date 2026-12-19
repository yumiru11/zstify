// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get navCompress => '압축';

  @override
  String get navExtract => '압축 풀기';

  @override
  String get navHistory => '기록';

  @override
  String get navAppearance => '모양';

  @override
  String get commonCancel => '취소';

  @override
  String get commonClear => '비우기';

  @override
  String get commonDone => '완료';

  @override
  String get commonRetry => '다시 시도';

  @override
  String get commonBack => '뒤로';

  @override
  String get commonRemove => '제거';

  @override
  String get commonChange => '변경';

  @override
  String get commonSelect => '선택';

  @override
  String get commonCopy => '복사';

  @override
  String get commonOpen => '열기';

  @override
  String get commonShare => '공유';

  @override
  String get commonAdd => '추가';

  @override
  String get commonYes => '예';

  @override
  String get commonNo => '아니요';

  @override
  String get commonMore => '더보기';

  @override
  String get commonFile => '파일';

  @override
  String get commonFolder => '폴더';

  @override
  String get commonDictionary => '사전';

  @override
  String get commonChecksumOn => '체크섬 켜짐';

  @override
  String get commonChecksumOff => '체크섬 꺼짐';

  @override
  String get commonLdm => 'LDM';

  @override
  String get commonAppearanceTooltip => '모양 및 테마';

  @override
  String get commonResetLocationTooltip => '기본 위치로 되돌리기';

  @override
  String get commonDefaultOutputLocation => '앱 폴더/Zstify';

  @override
  String get commonCustomFolder => '사용자 지정 폴더';

  @override
  String get compressSubtitle => 'Zstandard 압축 스튜디오';

  @override
  String get compressPickFilesTitle => '압축할 파일 선택';

  @override
  String get compressPickFolderTitle => '압축할 폴더 선택';

  @override
  String get compressAlreadyListed => '이미 목록에 있는 항목입니다';

  @override
  String get compressPickOutputTitle => '저장 위치 선택';

  @override
  String get compressBusy => '다른 작업이 진행 중입니다. 잠시 기다려 주세요.';

  @override
  String get compressCancelled => '압축을 취소했습니다';

  @override
  String compressFailed(String error) {
    return '압축 실패: $error';
  }

  @override
  String get compressEmptyTitle => '압축할 항목 선택';

  @override
  String get compressEmptyBody => '파일은 .zst로 바로 압축되고, 폴더는 .tar.zst로 묶입니다';

  @override
  String get compressChooseFiles => '파일 선택';

  @override
  String get compressChooseFolder => '폴더 선택';

  @override
  String get compressQueueTitle => '압축할 항목';

  @override
  String compressItemCount(num count) {
    return '$count개';
  }

  @override
  String compressExpandAll(num count) {
    return '모두 펼치기($count개)';
  }

  @override
  String get compressCollapse => '접기';

  @override
  String get compressAddFiles => '파일 추가';

  @override
  String get compressAddFolder => '폴더 추가';

  @override
  String get compressSingleFileHint => '단일 .zst 파일로 바로 압축됩니다';

  @override
  String get compressArchiveHint => 'TAR 아카이브로 묶어 Zstandard로 압축합니다';

  @override
  String get compressLevelTitle => '압축 레벨';

  @override
  String compressLevelSliderLabel(num level) {
    return '레벨 $level';
  }

  @override
  String get compressLevelHint => '레벨 1–22. 높을수록 용량은 줄지만 시간이 더 걸립니다.';

  @override
  String get compressHighLevelWarning =>
      '레벨 19 이상은 크게 느려지고 메모리를 더 많이 사용하므로 큰 파일에만 권장합니다.';

  @override
  String get compressOptionsTitle => '압축 옵션';

  @override
  String get compressAdvanced => '고급 설정';

  @override
  String compressStrategyPill(String strategy) {
    return '전략 $strategy';
  }

  @override
  String compressWindowPill(num log) {
    return '윈도우 $log';
  }

  @override
  String get compressOutputName => '출력 파일 이름';

  @override
  String get compressSaveTo => '저장 위치';

  @override
  String get compressStart => '압축 시작';

  @override
  String get compressPrivacyNote => '모두 기기에서 처리되며 네트워크나 업로드를 사용하지 않습니다';

  @override
  String get levelBolt => '최속';

  @override
  String get levelFast => '고속';

  @override
  String get levelBalanced => '균형';

  @override
  String get levelHigh => '고압축';

  @override
  String get levelExtreme => '극한';

  @override
  String get levelInsane => '한계';

  @override
  String get levelBoltDesc => '속도 우선';

  @override
  String get levelFastDesc => '일상적인 기본값';

  @override
  String get levelBalancedDesc => '용량과 속도의 균형';

  @override
  String get levelHighDesc => '더 작은 용량';

  @override
  String get levelExtremeDesc => '느리지만 더 작게';

  @override
  String get levelInsaneDesc => '압축 한계를 추구';

  @override
  String get extractTitle => '압축 풀기';

  @override
  String get extractSubtitle => 'Zstandard 단일 파일 및 TAR 아카이브';

  @override
  String get extractPickArchivesTitle => '압축 파일 선택';

  @override
  String get extractAlreadyListed => '이미 목록에 있는 압축 파일입니다';

  @override
  String get extractPickDictionaryTitle => '사전 선택';

  @override
  String get extractPickOutputTitle => '압축을 풀 위치 선택';

  @override
  String get extractCancelled => '압축 풀기를 취소했습니다';

  @override
  String extractFailed(String error) {
    return '압축 풀기 실패: $error';
  }

  @override
  String get extractEmptyTitle => '.zst 또는 .tar.zst 파일 열기';

  @override
  String get extractEmptyBody => '.zst와 .tar.zst를 지원하며 한 번에 여러 개를 풀 수 있습니다';

  @override
  String get extractQueueTitle => '압축을 풀 항목';

  @override
  String extractArchiveCount(num count) {
    return '$count개';
  }

  @override
  String get extractAddArchive => '압축 파일 추가';

  @override
  String get extractTapHint => '압축 파일을 탭하면 구조, 파일 내용, 압축 해제 미리 보기를 확인할 수 있습니다';

  @override
  String get extractOptionsTitle => '압축 풀기 옵션';

  @override
  String get extractConflictLabel => '같은 이름의 파일이 있을 때';

  @override
  String get extractDictionaryTitle => '압축 풀기 사전';

  @override
  String get extractDictionarySelected => '사전 선택됨';

  @override
  String get extractDictionaryNone => '사전 없음(사전으로 압축한 파일에는 필요)';

  @override
  String get extractRemoveDictionary => '사전 제거';

  @override
  String get extractTo => '압축 풀 위치';

  @override
  String get extractStart => '압축 풀기 시작';

  @override
  String get extractSafetyNote => '체크섬은 자동으로 검증되며 안전하지 않은 항목은 건너뜁니다';

  @override
  String get conflictRename => '자동 이름 변경';

  @override
  String get conflictRenameDesc => '두 파일을 모두 남기고 새 파일에 번호를 붙입니다';

  @override
  String get conflictOverwrite => '덮어쓰기';

  @override
  String get conflictOverwriteDesc => '압축을 푼 파일로 기존 파일을 바꿉니다';

  @override
  String get conflictSkip => '건너뛰기';

  @override
  String get conflictSkipDesc => '기존 파일을 남기고 같은 이름 항목은 쓰지 않습니다';

  @override
  String get historyTitle => '기록';

  @override
  String get historySubtitle => '최근 압축 및 압축 풀기 기록';

  @override
  String get historyClearTitle => '기록을 모두 지울까요?';

  @override
  String get historyClearBody => '모든 압축 및 압축 풀기 기록을 삭제합니다. 실제 파일은 삭제되지 않습니다.';

  @override
  String get historyEmptyTitle => '아직 기록이 없습니다';

  @override
  String get historyEmptyBody => '압축이나 압축 풀기를 마치면 여기에 표시됩니다';

  @override
  String get historyReportTitle => '압축 리포트';

  @override
  String get historyTotalSaved => '누적 절감';

  @override
  String get historyAvgRatio => '평균 압축률';

  @override
  String get historyTotalOps => '작업 횟수';

  @override
  String historySaved(String percent) {
    return '$percent 절감';
  }

  @override
  String historyIncreased(String percent) {
    return '$percent 증가';
  }

  @override
  String historyExtractedItems(num count) {
    return '$count개 압축 풀기';
  }

  @override
  String get historyMetricOriginal => '원본 크기';

  @override
  String get historyMetricCompressed => '압축 후';

  @override
  String get historyMetricRatio => '압축률';

  @override
  String get historyMetricSaved => '절약한 공간';

  @override
  String get historyMetricElapsed => '소요 시간';

  @override
  String get historyMetricArchiveType => '아카이브 형식';

  @override
  String get historyMetricArchiveSize => '압축 파일 크기';

  @override
  String get historyMetricExtracted => '압축 해제 후';

  @override
  String get historyMetricOutputCount => '출력 수';

  @override
  String get historyMetricResultType => '결과 유형';

  @override
  String get historyRecordCompress => '압축 기록';

  @override
  String get historyRecordExtract => '압축 풀기 기록';

  @override
  String historyRecordHeader(String type, String time) {
    return '$type · $time';
  }

  @override
  String get historySavedLocation => '저장 위치';

  @override
  String get historyCopyPath => '경로 복사';

  @override
  String get historyPathCopied => '경로를 복사했습니다';

  @override
  String get historyPreviewArchive => '압축 파일 미리 보기';

  @override
  String get historyShareFile => '파일 공유';

  @override
  String get historyOpenFile => '파일 열기';

  @override
  String get historyDeleteRecord => '이 기록 삭제';

  @override
  String get historyCannotShare => '이 파일을 공유할 수 없습니다';

  @override
  String get historyNoAppOpen => '이 파일을 열 수 있는 앱이 없습니다';

  @override
  String historyShareTitle(String name) {
    return '$name 공유';
  }

  @override
  String historyCountItems(num count) {
    return '$count개';
  }

  @override
  String historyMultiOutput(num count) {
    return '출력 $count개';
  }

  @override
  String get historyExtractDefault => '압축 풀기 결과';

  @override
  String historyPathEtc(String path) {
    return '$path 외';
  }

  @override
  String historySummaryExtractedFiles(num count) {
    return '파일 $count개 압축 풀기';
  }

  @override
  String historySummaryConflict(String policy) {
    return '충돌 처리: $policy';
  }

  @override
  String get historySummaryUsedDictionary => '사전 사용';

  @override
  String historySummarySkippedArchives(num count) {
    return '압축 파일 $count개 건너뜀';
  }

  @override
  String historySummarySkippedEntries(num count) {
    return '항목 $count개 건너뜀';
  }

  @override
  String get appearanceTitle => '모양 및 테마';

  @override
  String get appearanceSubtitle => '배경 이미지, 흐림, Monet 색상';

  @override
  String get appearanceReset => '모양 초기화';

  @override
  String get appearanceResetTitle => '모양을 초기화할까요?';

  @override
  String get appearanceResetBody =>
      '배경 이미지를 제거하고 프리셋 색상, 기본 흐림, 시스템 다크 모드로 되돌립니다.';

  @override
  String get appearanceRestored => '모양을 초기화했습니다';

  @override
  String get appearanceImageUnreadable => '선택한 이미지를 읽을 수 없습니다';

  @override
  String get appearanceBgApplied => '배경 이미지를 적용하고 Monet으로 색상을 추출했습니다';

  @override
  String get appearanceBgAppliedNoColor => '배경 이미지는 적용했지만 테마 색상을 추출하지 못했습니다';

  @override
  String get appearanceBgRemoved => '배경 이미지를 제거했습니다';

  @override
  String get appearancePickBgFirst => '먼저 배경 이미지를 선택하세요';

  @override
  String get appearanceRecolored => '배경 이미지에서 색상을 다시 추출했습니다';

  @override
  String get appearanceExtractFailed => '배경 이미지에서 테마 색상을 추출하지 못했습니다';

  @override
  String get appearanceDynamicUnsupported =>
      '이 기기는 동적 색상을 지원하지 않습니다(Android 12 이상 필요)';

  @override
  String get appearancePickBgForMonet =>
      '먼저 배경 이미지를 선택하세요. Monet이 이미지에서 테마 색상을 추출합니다';

  @override
  String get appearanceSectionBackground => '배경 이미지';

  @override
  String get appearanceSectionBackgroundSub => '사용자 배경과 실시간 가우시안 흐림';

  @override
  String get appearanceSectionColor => '테마 색상';

  @override
  String get appearanceSectionColorSub =>
      '배경 이미지에서 Monet 색상 추출, 또는 프리셋과 시스템 동적 색상 선택';

  @override
  String get appearanceSectionDark => '다크 모드';

  @override
  String get appearanceSectionDarkSub => '라이트, 다크 또는 시스템 설정';

  @override
  String get appearanceSectionLanguage => '언어';

  @override
  String get appearanceSectionLanguageSub => '표시 언어';

  @override
  String get appearanceSectionAbout => '정보';

  @override
  String get appearanceSectionAboutSub => '엔진 버전 및 앱 정보';

  @override
  String get appearancePreviewLive => '실시간 미리 보기';

  @override
  String appearancePreviewMeta(String blur, String dim, String source) {
    return '흐림 $blur σ · 어둡게 $dim% · $source';
  }

  @override
  String get appearanceSourceWallpaper => '배경 이미지';

  @override
  String get appearanceSourceGradient => '테마 그라데이션';

  @override
  String get appearanceSampleButton => '예시 버튼';

  @override
  String get appearanceSecondaryAction => '보조 작업';

  @override
  String get appearanceBgAppliedTitle => '사용자 배경 적용됨';

  @override
  String get appearanceBgAppliedDesc =>
      '이미지는 앱 전용 폴더에 복사되며 흐림과 어둡게 처리가 실시간으로 적용됩니다';

  @override
  String get appearanceBgNoneTitle => '선택한 배경 이미지 없음';

  @override
  String get appearanceBgNoneDesc => '기본으로 테마 색상 그라데이션을 사용합니다';

  @override
  String get appearanceChangeImage => '이미지 변경';

  @override
  String get appearanceChooseImage => '이미지 선택';

  @override
  String get appearanceRemoveBg => '배경 제거';

  @override
  String get appearanceProcessing => '이미지를 처리하고 테마 색상을 추출하는 중…';

  @override
  String get appearanceBlur => '가우시안 흐림';

  @override
  String get appearanceBlurDesc => '배경 이미지를 실시간으로 흐리게 합니다(0은 끔)';

  @override
  String get appearanceDim => '어둡게 덮개';

  @override
  String get appearanceDimDesc => '배경을 어둡게 해 텍스트와 카드를 더 선명하게 합니다';

  @override
  String get appearanceBlurHint => '배경 이미지를 선택하면 가우시안 흐림과 어둡게를 조절할 수 있습니다.';

  @override
  String get appearanceDynamicNote => '시스템 동적 색상은 Android 12 이상이 필요합니다.';

  @override
  String get appearanceDynamicBanner =>
      '현재 색상은 배경화면의 동적 색상(Android 12 이상 Material You)을 따릅니다. ‘배경에서 추출’ 또는 ‘프리셋’을 선택하면 스타일과 대비를 바꿀 수 있습니다.';

  @override
  String get appearanceColorStyle => '색상 스타일';

  @override
  String get appearanceStyleDisabledNote => '동적 색상에서는 스타일과 대비가 시스템에 의해 결정됩니다.';

  @override
  String get appearanceContrast => '대비';

  @override
  String get appearancePresetSeed => '프리셋 시드 색상';

  @override
  String get appearanceMonetTitle => 'Monet 테마 색상';

  @override
  String appearanceMonetSeed(String color) {
    return '시드 $color · 배경 이미지에서 자동 추출';
  }

  @override
  String get appearanceMonetNone => '아직 배경 이미지에서 색상을 추출하지 않았습니다';

  @override
  String get appearanceExtracting => '추출 중';

  @override
  String get appearanceRecolor => '다시 추출';

  @override
  String get appearanceMonetHintRefresh => '‘다시 추출’을 눌러 배경 이미지에서 테마 색상을 추출하세요.';

  @override
  String get appearanceMonetHintPick =>
      '먼저 배경 이미지를 선택하세요. Monet이 이미지에서 자동으로 색상을 추출합니다.';

  @override
  String get appearanceThemeSystem => '시스템 설정';

  @override
  String get appearanceThemeLight => '라이트';

  @override
  String get appearanceThemeDark => '다크';

  @override
  String get appearanceAboutApp => '앱';

  @override
  String get appearanceAboutEngine => '압축 엔진';

  @override
  String get appearanceAboutUi => '인터페이스';

  @override
  String get appearancePrivacy =>
      '모든 압축과 압축 풀기는 기기에서 처리되며 네트워크나 업로드를 사용하지 않습니다.';

  @override
  String get appearanceLicenses => '오픈소스 라이선스';

  @override
  String get appearanceLangSystem => '시스템 설정';

  @override
  String get appearanceLangChinese => '简体中文';

  @override
  String get appearanceLangEnglish => 'English';

  @override
  String get appearanceLangJapanese => '日本語';

  @override
  String get appearanceLangKorean => '한국어';

  @override
  String get appearanceLangMicrosoft => '마이크로소프트식 중국어';

  @override
  String get colorSourceMonet => '배경에서 추출';

  @override
  String get colorSourceMonetDesc => 'Monet 알고리즘이 배경 이미지에서 테마 색상을 추출합니다';

  @override
  String get colorSourcePreset => '프리셋';

  @override
  String get colorSourcePresetDesc => '엄선된 Material 시드 색상 중에서 선택';

  @override
  String get colorSourceDynamic => '시스템 동적';

  @override
  String get colorSourceDynamicDesc => 'Android 12 이상 배경화면에 맞춰 색상 결정';

  @override
  String get variantTonalSpot => '톤';

  @override
  String get variantTonalSpotDesc => '클래식한 부드러운 Material You 배색';

  @override
  String get variantExpressive => '표현력';

  @override
  String get variantExpressiveDesc => '색상을 비틀어 활기차고 재미있게';

  @override
  String get variantVibrant => '생동감';

  @override
  String get variantVibrantDesc => '높은 채도로 대담하고 선명하게';

  @override
  String get variantContent => '콘텐츠';

  @override
  String get variantContentDesc => '시드 색상에 가깝게';

  @override
  String get variantFidelity => '충실도';

  @override
  String get variantFidelityDesc => '높은 채도를 유지하며 시드 색상 보존';

  @override
  String get variantNeutral => '중립';

  @override
  String get variantNeutralDesc => '거의 회색조로 절제되고 조용하게';

  @override
  String get variantMonochrome => '단색';

  @override
  String get variantMonochromeDesc => '순수 회색조의 미니멀 배색';

  @override
  String get variantRainbow => '레인보우';

  @override
  String get variantRainbowDesc => '튀는 듯 재미있는 배색';

  @override
  String get variantFruitSalad => '후르츠 샐러드';

  @override
  String get variantFruitSaladDesc => '상쾌한 대비 색 조합';

  @override
  String get contrastStandard => '표준';

  @override
  String get contrastMedium => '중간';

  @override
  String get contrastHigh => '높음';

  @override
  String get seedIndigo => '인디고';

  @override
  String get seedBerry => '베리';

  @override
  String get seedCoral => '코럴';

  @override
  String get seedAmber => '앰버';

  @override
  String get seedMoss => '모스';

  @override
  String get seedTeal => '터콰이즈';

  @override
  String get seedOcean => '오션';

  @override
  String get seedUltramarine => '울트라마린';

  @override
  String get seedViolet => '바이올렛';

  @override
  String get seedRose => '로즈';

  @override
  String get seedMocha => '모카';

  @override
  String get seedOlive => '올리브';

  @override
  String get strategyAuto => '자동';

  @override
  String get strategyAutoDesc => '압축 레벨이 결정합니다(권장)';

  @override
  String get strategyFast => '빠름 fast';

  @override
  String get strategyFastDesc => '가장 빠르지만 압축률은 낮음';

  @override
  String get strategyDfast => '더블 빠름 dfast';

  @override
  String get strategyDfastDesc => '빠르면서 압축률이 조금 더 좋음';

  @override
  String get strategyGreedy => '탐욕 greedy';

  @override
  String get strategyGreedyDesc => '블록마다 더 나은 일치를 탐색';

  @override
  String get strategyLazy => '지연 lazy';

  @override
  String get strategyLazyDesc => '한 단계 앞까지 내다봄';

  @override
  String get strategyLazy2 => '지연 2 lazy2';

  @override
  String get strategyLazy2Desc => '두 단계 앞까지 내다봄';

  @override
  String get strategyBtlazy2 => '이진 트리 지연 btlazy2';

  @override
  String get strategyBtlazy2Desc => '이진 트리 탐색 + 지연 매칭';

  @override
  String get strategyBtopt => '최적 이진 트리 btopt';

  @override
  String get strategyBtoptDesc => '최적 파싱을 목표로 함';

  @override
  String get strategyBtultra => '울트라 이진 트리 btultra';

  @override
  String get strategyBtultraDesc => '더 깊은 탐색으로 느려짐';

  @override
  String get strategyBtultra2 => '극한 이진 트리 btultra2';

  @override
  String get strategyBtultra2Desc => '가장 강력한 탐색, 가장 느림';

  @override
  String get previewTitle => '압축 파일 미리 보기';

  @override
  String get previewFallbackArchive => '압축 파일';

  @override
  String get previewShare => '압축 파일 공유';

  @override
  String get previewNoShareApp => '공유할 수 있는 앱이 없습니다';

  @override
  String get previewReadingSem => '압축 파일 읽는 중';

  @override
  String get previewReading => '압축 파일 구조를 읽는 중…';

  @override
  String get previewReadingDesc =>
      'TAR 압축 파일은 목록을 만들기 위해 스트림으로 풀기 때문에 큰 파일은 잠시 걸릴 수 있습니다.';

  @override
  String get previewCannot => '이 압축 파일을 미리 볼 수 없습니다';

  @override
  String previewReadFailed(String error) {
    return '압축 파일을 읽지 못했습니다: $error';
  }

  @override
  String get previewZstdSingle => 'Zstandard 단일 파일';

  @override
  String get previewArchiveSize => '압축 파일 크기';

  @override
  String get previewExtractedSize => '압축 해제 후 크기';

  @override
  String get previewRatio => '압축률';

  @override
  String get previewContentUnknown => '알 수 없음(스트리밍 프레임)';

  @override
  String get previewFrameHeader => '프레임 헤더';

  @override
  String get previewFrameHeaderSub =>
      'Zstandard 프레임 헤더(RFC 8878)에서 압축을 풀지 않고 바로 읽습니다';

  @override
  String get previewMagic => '매직';

  @override
  String get previewContentSize => '프레임 내용 크기';

  @override
  String previewContentSizeValue(String size, String bytes) {
    return '$size ($bytes바이트)';
  }

  @override
  String get previewNotInHeader => '헤더에 없음';

  @override
  String get previewChecksum => '내용 체크섬';

  @override
  String get previewChecksumEnabled => '사용(xxHash64)';

  @override
  String get previewDisabled => '사용 안 함';

  @override
  String get previewDictId => '사전 ID';

  @override
  String get previewNoDictionary => '사전 없음';

  @override
  String get previewWindowSize => '윈도우 크기';

  @override
  String previewWindowSizeValue(String size, num log) {
    return '$size (윈도우 로그 $log)';
  }

  @override
  String get previewSingleSegment => '단일 세그먼트';

  @override
  String get previewYes => '예(단일 세그먼트 프레임)';

  @override
  String get previewContentPreview => '내용 미리 보기';

  @override
  String get previewContentPreviewSub => '압축 해제 후 텍스트 64KB 또는 이미지 8MB까지 읽습니다';

  @override
  String get previewContentPreviewSubLive => '실시간으로 압축을 풀어 내용 종류를 판별';

  @override
  String get previewLoadingSem => '내용 미리 보기 불러오는 중';

  @override
  String get previewExtracting => '미리 보기 압축을 푸는 중…';

  @override
  String get previewUnavailable => '미리 보기를 만들 수 없습니다';

  @override
  String get previewOutputName => '압축 해제 후 파일 이름';

  @override
  String get previewTarArchive => 'TAR + Zstandard 압축 파일';

  @override
  String get previewArchiveShort => '압축 파일';

  @override
  String get previewAfterExtract => '압축 해제 후';

  @override
  String previewFileCount(num count) {
    return '파일 $count개';
  }

  @override
  String previewDirCount(num count) {
    return '폴더 $count개';
  }

  @override
  String get previewChecksumPillOn => '체크섬 사용';

  @override
  String get previewChecksumPillOff => '체크섬이 헤더에 없음';

  @override
  String get previewFrameSizeKnown => '프레임 크기 알 수 있음';

  @override
  String get previewStreamingFrame => '스트리밍 프레임';

  @override
  String previewDictIdPill(num id) {
    return '사전 ID $id';
  }

  @override
  String get previewSearchHint => '항목 경로 검색…';

  @override
  String get previewClearSearch => '검색 지우기';

  @override
  String previewAllEntries(num count) {
    return '전체 항목 · $count';
  }

  @override
  String previewMatches(num count) {
    return '$count개 일치';
  }

  @override
  String get previewTapFile => '파일을 탭하면 내용을 미리 볼 수 있습니다';

  @override
  String previewTruncated(num count) {
    return '압축 파일 항목이 $count개를 넘어 앞의 $count개만 표시합니다. 압축 풀기에는 영향이 없습니다.';
  }

  @override
  String previewUnsafe(num count) {
    return '안전하지 않거나 지원되지 않는 항목 $count개를 무시했습니다(절대 경로, 심볼릭 링크 등).';
  }

  @override
  String get previewEmptyArchive => '나열할 파일이 없습니다';

  @override
  String previewNoMatch(String query) {
    return '‘$query’와 일치하는 항목이 없습니다';
  }

  @override
  String get previewEmptyArchiveDesc => '빈 폴더만 있는 압축 파일일 수 있습니다.';

  @override
  String get previewNoMatchDesc => '더 짧은 검색어를 입력하거나 검색을 지워 보세요.';

  @override
  String previewImageMeta(String size, String truncated) {
    return '이미지 미리 보기 · $size$truncated';
  }

  @override
  String get previewImageTruncated => ' (데이터 불완전)';

  @override
  String get previewImageEmpty => '이미지 내용이 비어 있습니다';

  @override
  String get previewTextEmpty => '(빈 텍스트)';

  @override
  String previewTextTruncated(String size) {
    return '미리 보기가 잘렸습니다 · 전체 크기 $size';
  }

  @override
  String previewTextContent(String size) {
    return '텍스트 · $size';
  }

  @override
  String get previewCopied => '미리 보기 텍스트를 복사했습니다';

  @override
  String get previewBinaryEmpty => '(비어 있음)';

  @override
  String previewBinaryMeta(String size) {
    return '바이너리 · $size · 앞부분 바이트만 16진수로 표시';
  }

  @override
  String get previewTooLarge =>
      '미리 보기 한도(텍스트 64KB / 이미지 8MB)를 넘습니다. 압축을 풀어 전체 내용을 확인하세요.';

  @override
  String get previewDirEntry => '폴더 항목입니다.';

  @override
  String get previewUnsupported => '이 유형은 아직 미리 보기를 지원하지 않습니다.';

  @override
  String previewFailed(String error) {
    return '미리 보기 실패: $error';
  }

  @override
  String get previewEntryLoadingSem => '항목 미리 보기 불러오는 중';

  @override
  String get previewEntryExtracting => '이 항목의 압축을 풀어 읽는 중…';

  @override
  String get browserAppBrowser => '앱 내 파일 탐색기';

  @override
  String get browserReading => '불러오는 중…';

  @override
  String browserFolderSummary(String name, num count) {
    return '$name · 폴더 $count개';
  }

  @override
  String browserFilesSummary(String name, num folders, num files) {
    return '$name · 폴더 $folders개 · 파일 $files개';
  }

  @override
  String get browserUseSystemPicker => '시스템 선택기 사용';

  @override
  String get browserHideHidden => '숨김 파일 숨기기';

  @override
  String get browserShowHidden => '숨김 파일 표시';

  @override
  String browserReadFailed(String error) {
    return '폴더를 읽지 못했습니다: $error';
  }

  @override
  String get browserRoot => '루트';

  @override
  String get browserPermTitle => '앱 내 탐색에는 파일 권한이 필요합니다';

  @override
  String get browserPermBody =>
      '‘모든 파일 접근’ 권한을 허용하면 시스템 선택기를 거치지 않고 파일 관리자처럼 바로 탐색하고 선택할 수 있습니다.';

  @override
  String get browserGrant => '권한 허용';

  @override
  String get browserReadingFolderSem => '폴더 읽는 중';

  @override
  String get browserReadingFolder => '폴더를 읽는 중…';

  @override
  String get browserCannotRead => '이 폴더를 읽을 수 없습니다';

  @override
  String get browserBackToRoot => '루트로 이동';

  @override
  String get browserSystemPicker => '시스템 선택기';

  @override
  String get browserNoSubfolders => '하위 폴더가 없습니다';

  @override
  String get browserFolderEmpty => '이 폴더는 비어 있습니다';

  @override
  String get browserEmptyHint => '위 버튼으로 상위 폴더로 가거나 저장 위치를 바꿀 수 있습니다.';

  @override
  String get browserFolders => '폴더';

  @override
  String get browserFiles => '파일';

  @override
  String browserFileCount(num count) {
    return '$count개';
  }

  @override
  String get browserParentFolder => '상위 폴더';

  @override
  String get browserSelectedNone => '선택된 항목 없음';

  @override
  String browserSelectedCount(num count) {
    return '$count개 선택됨';
  }

  @override
  String get browserCurrentFolder => '현재 폴더';

  @override
  String get browserTapToSelect => '파일을 탭해 선택하세요';

  @override
  String get browserTapToDeselect => '다시 탭하면 선택 해제';

  @override
  String get browserSelectFolder => '이 폴더 선택';

  @override
  String get browserTypeZstd => 'Zstandard 압축 파일';

  @override
  String get browserTypeImage => '이미지';

  @override
  String get browserTypeAudio => '오디오';

  @override
  String get browserTypeVideo => '동영상';

  @override
  String get browserTypeArchive => '압축 파일';

  @override
  String get browserTypePdf => 'PDF';

  @override
  String get browserTypeApk => 'APK';

  @override
  String get browserTypeDocument => '문서';

  @override
  String get browserTypeFile => '파일';

  @override
  String get advTitle => '고급 압축 설정';

  @override
  String get advSubtitle => 'Zstandard 인코더 동작을 세밀하게 제어';

  @override
  String get advReset => '권장값 복원';

  @override
  String get advGroupBasic => '기본';

  @override
  String get advChecksum => '내용 체크섬';

  @override
  String get advChecksumDesc =>
      '프레임 끝에 xxHash64 체크섬을 기록해 압축 풀 때 무결성을 자동 검증합니다. 크기가 약간 늘어납니다';

  @override
  String get advThreads => '스레드 수';

  @override
  String get advThreadsSingle => '1(단일 스레드)';

  @override
  String advThreadsValue(num count) {
    return '스레드 $count개';
  }

  @override
  String get advThreadsDesc => '블록 단위로 병렬 압축해 보통 더 빠르지만 작은 파일에서는 효과가 제한적입니다';

  @override
  String get advIncludeHidden => '숨김 파일 포함';

  @override
  String get advIncludeHiddenDesc =>
      '폴더를 묶을 때 점(.)으로 시작하는 파일과 폴더를 포함합니다(TAR 전용)';

  @override
  String get advGroupLdm => '장거리 매칭(LDM)';

  @override
  String get advLdmEnable => '장거리 매칭 사용';

  @override
  String get advLdmEnableDesc =>
      '큰 파일에서 멀리 떨어진 중복 데이터를 찾습니다. 큰 압축 파일이나 중복이 많은 데이터에 적합하지만 메모리를 더 사용합니다';

  @override
  String get advLdmWindowLog => 'LDM 윈도우 로그';

  @override
  String advWindowValue(num log, String size) {
    return '$log · $size 윈도우';
  }

  @override
  String get advLdmWindowDesc => '윈도우가 클수록 더 먼 중복을 찾지만 메모리를 더 사용합니다';

  @override
  String get advGroupWindow => '윈도우 및 전략';

  @override
  String get advWindowLog => '윈도우 로그(windowLog)';

  @override
  String get advWindowLogDesc =>
      '기본적으로 압축 레벨이 자동 결정하며, 직접 설정하면 매칭 윈도우 크기가 고정됩니다';

  @override
  String get advStrategy => '압축 전략';

  @override
  String get advMatchStrategy => '매칭 전략';

  @override
  String get advExpert => '전문가 튜닝';

  @override
  String get advExpertSub => '해시, 탐색 등 내부 매개변수를 직접 덮어쓰기';

  @override
  String get advHashLog => '해시 로그(hashLog)';

  @override
  String get advHashLogDesc => '해시 테이블 크기. 클수록 긴 일치를 찾기 쉬움';

  @override
  String get advChainLog => '체인 로그(chainLog)';

  @override
  String get advChainLogDesc => '매칭 체인 크기. 탐색 깊이와 메모리 사용량에 영향';

  @override
  String get advSearchLog => '탐색 로그(searchLog)';

  @override
  String get advSearchLogDesc => '탐색 단계당 시도 횟수. 많을수록 느리지만 압축률이 높아짐';

  @override
  String get advMinMatch => '최소 일치(minMatch)';

  @override
  String get advMinMatchDesc => '허용되는 최소 일치 길이, 3–7';

  @override
  String get advTargetLength => '목표 길이(targetLength)';

  @override
  String get advTargetLengthDesc =>
      '빠른 전략에서 일치 탐색을 조기 종료하는 길이. 클수록 압축률이 약간 높아짐';

  @override
  String advTargetLengthValue(num value) {
    return '$value바이트';
  }

  @override
  String get advExpertNote =>
      '기본값은 압축 레벨마다 다릅니다. 무엇을 조정할지 확실하지 않다면 꺼 두는 것을 권장합니다.';

  @override
  String get advDictTitle => '압축 사전';

  @override
  String get advDictNone => '사전 없음(선택 사항)';

  @override
  String get advDictNote =>
      '사전은 작은 파일의 압축률을 높입니다. 압축을 풀 때 같은 사전이 필요하며, 사전은 압축 파일에 기록되지 않습니다.';

  @override
  String get resultCompressDone => '압축 완료';

  @override
  String resultGrew(String percent) {
    return '$percent 증가';
  }

  @override
  String resultSaved(String percent) {
    return '$percent 절감';
  }

  @override
  String get resultOriginal => '원본';

  @override
  String get resultOriginalSize => '원본 크기';

  @override
  String get resultCompressed => '압축 후';

  @override
  String get resultElapsed => '소요 시간';

  @override
  String get resultAvgSpeed => '평균 속도';

  @override
  String get resultArchiveInfo => '압축 파일 정보';

  @override
  String resultLevel(num level) {
    return '레벨 $level';
  }

  @override
  String resultFilesDirs(num files, num dirs) {
    return '파일 $files개 · 폴더 $dirs개';
  }

  @override
  String get resultSingleFrame => '단일 프레임 스트림 압축';

  @override
  String get resultSavedLocation => '저장 위치';

  @override
  String get resultCopiedPath => '저장 경로를 복사했습니다';

  @override
  String get resultExtractDone => '압축 풀기 완료';

  @override
  String resultExtractedTo(String path) {
    return '$path에 압축을 풀었습니다';
  }

  @override
  String get resultFilesExtracted => '파일 압축을 풀었습니다';

  @override
  String resultFilesCount(num count) {
    return '$count개';
  }

  @override
  String get resultExtractedFiles => '압축 푼 파일';

  @override
  String get resultExtractedSize => '압축 해제 후 크기';

  @override
  String get resultArchiveSize => '압축 파일 크기';

  @override
  String resultSkippedArchives(num count) {
    return '정책에 따라 압축 파일 $count개를 건너뜀';
  }

  @override
  String resultSkippedEntries(num count) {
    return '중복, 안전하지 않거나 지원되지 않는 항목 $count개를 건너뜀';
  }

  @override
  String get resultOutputs => '출력 내용';

  @override
  String resultOutputsSub(num archives, num count) {
    return '압축 파일 $archives개 · 출력 $count개';
  }

  @override
  String get resultOutputFallback => '출력';

  @override
  String resultOutputDirMeta(num files, String size, String path) {
    return '파일 $files개 · $size · $path';
  }

  @override
  String get progressPreparing => '준비 중';

  @override
  String get progressTaskSem => '작업 진행률';

  @override
  String get progressPrepareCompress => '압축 준비 중';

  @override
  String get progressPrepareExtract => '압축 풀기 준비 중';

  @override
  String get progressCalculatingTotal => '전체 크기 계산 중…';

  @override
  String get progressSpeed => '속도';

  @override
  String get progressEta => '남은 시간';

  @override
  String get progressCalculating => '계산 중';

  @override
  String get progressWritten => '기록됨';

  @override
  String get progressExtractProgress => '압축 풀기 진행률';

  @override
  String get progressNote =>
      '압축과 압축 풀기는 기기 내 백그라운드 스레드에서 실행됩니다. 이 패널을 닫아도 작업은 중단되지 않으며 하단 진행 알약에서 다시 열 수 있습니다.';

  @override
  String get progressCancelling => '취소 중…';

  @override
  String get progressCancelTask => '작업 취소';

  @override
  String get progressTaskActiveSem => '작업 진행 중';

  @override
  String get phasePreparing => '준비 중';

  @override
  String get phaseScanning => '파일 준비 중';

  @override
  String get phaseCompressing => '압축 중';

  @override
  String get phaseExtracting => '압축 푸는 중';

  @override
  String get phaseFinalizing => '기록 중';

  @override
  String get phaseDone => '완료';

  @override
  String get phaseCancelled => '취소됨';

  @override
  String get phaseIdle => '대기 중';

  @override
  String progressFoundFiles(num count) {
    return '파일 $count개 발견';
  }

  @override
  String get speedTitle => '고속 모드 사용';

  @override
  String get speedDesc =>
      '‘모든 파일 접근’ 권한을 허용하면 파일을 직접 읽고 써서 압축 속도가 10배 이상 빨라질 수 있습니다. 권한이 없으면 시스템 선택기로 자동 전환됩니다.';

  @override
  String fmtDurationMs(num ms) {
    return '$ms밀리초';
  }

  @override
  String fmtDurationSeconds(String seconds) {
    return '$seconds초';
  }

  @override
  String fmtDurationMinutes(num minutes, num seconds) {
    return '$minutes분 $seconds초';
  }

  @override
  String fmtDurationHours(num hours, num minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String get fmtEtaCalculating => '계산 중';

  @override
  String get fmtEtaUnderOneSecond => '1초 미만';

  @override
  String fmtEtaAbout(String duration) {
    return '약 $duration';
  }

  @override
  String fmtToday(String time) {
    return '오늘 $time';
  }

  @override
  String fmtYesterday(String time) {
    return '어제 $time';
  }

  @override
  String fmtMonthDay(num month, num day, String time) {
    return '$month월 $day일 $time';
  }

  @override
  String fmtYearMonthDay(num year, num month, num day, String time) {
    return '$year년 $month월 $day일 $time';
  }

  @override
  String get nativeBusy => '다른 작업이 진행 중입니다. 완료되기를 기다리거나 취소하세요.';

  @override
  String get nativeCancelled => '취소됨';

  @override
  String get nativeOperationFailed => '작업 실패';

  @override
  String get nativeUnavailable => '로컬 엔진을 사용할 수 없습니다(Android 전용)';

  @override
  String get nativeNoInput => '아직 선택한 파일이 없습니다';

  @override
  String get nativeNoArchive => '아직 선택한 압축 파일이 없습니다';

  @override
  String get nativeNothingToCompress => '압축할 내용이 없습니다';

  @override
  String get nativeNotZstd => '유효한 Zstandard 파일이 아닙니다(zstd 매직 없음)';

  @override
  String get nativeChecksumMismatch => '내용 체크섬이 일치하지 않습니다. 압축 파일이 손상되었을 수 있습니다';

  @override
  String get nativeDictMismatch => '사전이 일치하지 않거나 없습니다. 올바른 사전을 선택하세요';

  @override
  String get nativeOutOfMemory =>
      '메모리가 부족합니다. 압축 레벨, 스레드 수, 윈도우 로그를 낮춘 뒤 다시 시도하세요';

  @override
  String get nativeDictTooLarge => '사전 파일이 너무 큽니다(최대 16MB)';

  @override
  String get nativeDictEmpty => '사전 파일이 비어 있습니다';

  @override
  String get nativeNeedAllFiles => '앱 내 탐색에는 ‘모든 파일 접근’ 권한이 필요합니다';

  @override
  String get nativeFolderMissing => '폴더가 존재하지 않습니다';

  @override
  String get nativeNotAFolder => '유효한 폴더가 아닙니다';

  @override
  String get nativeFolderPermission => '폴더를 읽을 수 없습니다(권한 부족)';

  @override
  String get nativeCannotAccessFolder => '선택한 폴더에 접근할 수 없습니다. 다시 선택하세요';

  @override
  String get nativeImageDecode => '선택한 이미지를 디코딩할 수 없습니다';

  @override
  String get nativeBgSaveFailed => '배경 이미지를 저장하지 못했습니다';

  @override
  String nativeReadFolderFailed(String error) {
    return '폴더를 읽지 못했습니다: $error';
  }

  @override
  String get nativeCannotOpenFile => '파일을 열 수 없습니다';

  @override
  String nativeCannotReadFile(String error) {
    return '파일을 읽을 수 없습니다: $error';
  }

  @override
  String get nativeCannotAccessSaveLocation => '선택한 저장 위치에 접근할 수 없습니다';

  @override
  String get nativeCannotWriteLocation => '선택한 저장 위치에 쓸 수 없습니다. 폴더를 다시 선택하세요';

  @override
  String nativeCannotCreate(String kind, String name) {
    return '$kind 생성에 실패했습니다: $name';
  }

  @override
  String nativeCannotWriteFile(String error) {
    return '파일에 쓸 수 없습니다: $error';
  }

  @override
  String nativeArchiveFormatError(String error) {
    return '아카이브 형식 오류: $error';
  }

  @override
  String nativeZstdFailed(String error) {
    return 'Zstandard 처리 실패: $error';
  }

  @override
  String nativeIoFailed(String error) {
    return '읽기/쓰기 실패: $error';
  }

  @override
  String get nativeInvalidData => 'Zstandard 데이터가 유효하지 않거나 손상되었습니다';

  @override
  String get nativeUnknownError => '알 수 없는 오류';

  @override
  String get nativeCheckStorage => '저장 공간을 확인하세요';

  @override
  String get nativeDataCorrupted => '데이터가 손상되었습니다';

  @override
  String get nativePermissionDenied => '권한이 부족합니다';

  @override
  String get nativeStorageOrPermission => '저장 공간 부족 또는 권한 부족';

  @override
  String get storageInternal => '내부 저장소';

  @override
  String get storageDownloads => '다운로드';

  @override
  String get storageDocuments => '문서';

  @override
  String get storageAppFolder => '앱 폴더';

  @override
  String storageCard(String id) {
    return 'SD 카드 $id';
  }

  @override
  String get storageGeneric => '저장소';

  @override
  String get nativeKindFolder => '폴더';

  @override
  String get nativeKindFile => '파일';

  @override
  String get nativeTarTruncated => 'tar 데이터가 불완전합니다';

  @override
  String get nativeTarHeaderIncomplete => 'tar 헤더가 불완전합니다';

  @override
  String get nativeTarHeaderChecksum => 'tar 헤더 체크섬이 올바르지 않습니다';

  @override
  String get nativeTarExtHeaderTooLarge => 'tar 확장 헤더가 너무 큽니다';

  @override
  String get nativeTarInputEnded => '아카이브를 쓰는 중 입력 파일이 일찍 끝났습니다';

  @override
  String nativeInitFailed(String error) {
    return '압축 해제기를 초기화할 수 없습니다: $error';
  }
}
