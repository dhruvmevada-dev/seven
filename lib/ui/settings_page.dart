import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/pillar.dart';
import '../services/json_storage_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.storage,
  });

  final JsonStorageService storage;

  Future<void> _copyToClipboard(
    BuildContext context,
    String label,
    String jsonContent,
  ) async {
    await Clipboard.setData(ClipboardData(text: jsonContent));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _exportAll(BuildContext context) async {
    final path = await storage.exportAllFilesToDisk();
    if (!context.mounted) return;
    if (path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Exported all 7 JSON files to $path'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      await _copyToClipboard(
        context,
        'All 7 pillars JSON',
        storage.exportAllCombinedJson(),
      );
    }
  }

  Future<void> _exportSingle(
    BuildContext context,
    PillarConfig pillar,
  ) async {
    final path = await storage.exportSingleFileToDisk(pillar.type);
    if (!context.mounted) return;
    if (path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Exported ${pillar.fileName} to $path'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      await _copyToClipboard(
        context,
        pillar.fileName,
        storage.exportPillarJson(pillar.type),
      );
    }
  }

  void _previewJson(BuildContext context, PillarConfig pillar) {
    final jsonString = storage.exportPillarJson(pillar.type);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF13131A),
        title: Row(
          children: [
            Icon(pillar.icon, color: pillar.accentColor, size: 20),
            const SizedBox(width: 8),
            Text(
              pillar.fileName,
              style: pillar.headingStyle(size: 16),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              jsonString,
              style: const TextStyle(
                fontFamily: 'Menlo',
                fontFamilyFallback: ['monospace'],
                fontSize: 12,
                color: Color(0xFFE5E7EB),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: jsonString));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${pillar.fileName} copied to clipboard'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text(
              'Copy',
              style: TextStyle(color: pillar.accentColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF13131A),
        title: const Text('Reset to Default Assets?'),
        content: const Text(
          'This will overwrite your current tasks, habits, and notes with the default JSON files in assets/data/.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await storage.resetAllToAssets();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restored all 7 pillars from assets/data/'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0F),
        title: const Text(
          'SETTINGS & EXPORT',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: storage,
        builder: (context, _) {
          final dirText = storage.storageDirPath ?? 'In-memory (Web session)';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StorageInfoCard(
                dirPath: dirText,
                isAssetsDir: storage.isUsingProjectAssetsDir,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _exportAll(context),
                      icon: const Icon(Icons.download_rounded, size: 19),
                      label: const Text(
                        'Export All JSON',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _copyToClipboard(
                      context,
                      'All 7 pillars JSON',
                      storage.exportAllCombinedJson(),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy All'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'PILLAR JSON FILES',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 10),
              ...sevenPillars.map((pillar) {
                final data = storage.dataFor(pillar.type);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF13131A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: pillar.accentColor.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(pillar.icon, color: pillar.accentColor, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pillar.fileName,
                              style: pillar.headingStyle(size: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${data.tasks.length} tasks • ${data.habits.length} habits • ${data.notes.length} notes',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.code_rounded, size: 19),
                        tooltip: 'Preview JSON',
                        onPressed: () => _previewJson(context, pillar),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        tooltip: 'Copy JSON',
                        onPressed: () => _copyToClipboard(
                          context,
                          pillar.fileName,
                          storage.exportPillarJson(pillar.type),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.file_download_outlined,
                          size: 20,
                          color: pillar.accentColor,
                        ),
                        tooltip: 'Export ${pillar.fileName}',
                        onPressed: () => _exportSingle(context, pillar),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () => _confirmReset(context),
                icon: const Icon(
                  Icons.restore_rounded,
                  color: Color(0xFFEF4444),
                  size: 18,
                ),
                label: const Text(
                  'Reset All Data to Default Assets',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StorageInfoCard extends StatelessWidget {
  const _StorageInfoCard({
    required this.dirPath,
    required this.isAssetsDir,
  });

  final String dirPath;
  final bool isAssetsDir;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF13131A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.folder_open_rounded,
                size: 18,
                color: Colors.white70,
              ),
              const SizedBox(width: 8),
              Text(
                isAssetsDir
                    ? 'Active Storage: assets/data/'
                    : 'Active Storage Directory',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            dirPath,
            style: TextStyle(
              fontFamily: 'Menlo',
              fontFamilyFallback: const ['monospace'],
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}
