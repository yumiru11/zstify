import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../pages/file_browser_page.dart';
import 'app_scope.dart';
import 'native_service.dart';

/// Opens the in-app file browser when direct storage access is available,
/// otherwise falls back to the system document picker.
Future<List<PickedItem>> pickFilesSmart(
  BuildContext context, {
  bool multiple = true,
  String? title,
}) async {
  final granted = await NativeService.instance.hasAllFilesAccess();
  if (!context.mounted) return const [];
  if (!granted) {
    return NativeService.instance.pickFiles(multiple: multiple);
  }
  final lastPath = AppScope.of(context).settings.lastPickerPath;
  final result = await Navigator.of(context).push<List<PickedItem>>(
    MaterialPageRoute(
      builder: (_) => FileBrowserPage(
        mode: FilePickerMode.files,
        multiple: multiple,
        title: title,
        initialPath: lastPath,
      ),
    ),
  );
  return result ?? const [];
}

/// Picks a folder, preferring the in-app browser for a direct filesystem path.
Future<PickedItem?> pickDirectorySmart(BuildContext context, {String? title}) async {
  final granted = await NativeService.instance.hasAllFilesAccess();
  if (!context.mounted) return null;
  if (!granted) {
    return NativeService.instance.pickDirectory();
  }
  final lastPath = AppScope.of(context).settings.lastPickerPath;
  final result = await Navigator.of(context).push<List<PickedItem>>(
    MaterialPageRoute(
      builder: (_) => FileBrowserPage(
        mode: FilePickerMode.folder,
        title: title,
        initialPath: lastPath,
      ),
    ),
  );
  if (result == null || result.isEmpty) return null;
  return result.first;
}
