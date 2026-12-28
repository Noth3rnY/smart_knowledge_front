import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/app_database.dart';

/// 导出结果元数据，供持久化写入 `export_records` 表使用。
typedef ExportResult = ({
  String fileName,
  int fileSizeBytes,
  int noteCount,
});

/// 笔记导出工具——将 Markdown 内容写入文件并唤起系统分享。
class ExportHelper {
  ExportHelper._();

  /// 将单篇笔记内容导出为 .md 文件并唤起系统分享，返回导出文件元数据。
  static Future<ExportResult> exportNote(String title, String content) async {
    final safeName = _sanitizeFileName(title);
    final fileName = '$safeName.md';

    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, fileName));

    await file.writeAsString(content);
    final fileSizeBytes = await file.length();

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: _singleLine(title),
      ),
    );
    return (fileName: fileName, fileSizeBytes: fileSizeBytes, noteCount: 1);
  }

  /// 将全部笔记合并导出为一份带时间戳的 Markdown 合集文件并唤起系统分享，返回导出文件元数据。
  static Future<ExportResult?> exportAllNotes({
    required List<Note> notes,
    required Map<int, List<String>> tagsByNoteId,
    required Map<int, String> folderNameByNoteId,
  }) async {
    if (notes.isEmpty) return null;

    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';

    final buf = StringBuffer()
      ..writeln('# SmartKnowledgeBase 知识库导出合集')
      ..writeln()
      ..writeln('- 导出时间：${_formatTime(now)}')
      ..writeln('- 笔记总数：${notes.length} 篇')
      ..writeln()
      ..writeln('---')
      ..writeln();

    for (var i = 0; i < notes.length; i++) {
      final note = notes[i];
      final cleanTitle = _singleLine(note.title);
      final folder = _singleLine(folderNameByNoteId[note.id] ?? '未分类');
      final tags = tagsByNoteId[note.id] ?? const <String>[];
      buf
        ..writeln('## ${i + 1}. $cleanTitle')
        ..writeln()
        ..writeln(
          '> 文件夹：$folder ｜ 更新时间：${_formatTime(note.updatedAt)}'
          '${tags.isNotEmpty ? ' ｜ 标签：${tags.join("、")}' : ''}',
        )
        ..writeln()
        ..writeln(note.content.isEmpty ? '（无正文）' : note.content)
        ..writeln()
        ..writeln('---')
        ..writeln();
    }

    final tempDir = await getTemporaryDirectory();
    final fileName = 'SmartKnowledgeBase_backup_$stamp.md';
    final file = File(p.join(tempDir.path, fileName));
    await file.writeAsString(buf.toString());
    final fileSizeBytes = await file.length();

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'SmartKnowledgeBase 知识库备份（共 ${notes.length} 篇）',
      ),
    );
    return (
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      noteCount: notes.length,
    );
  }

  static String _singleLine(String raw) {
    final collapsed = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    return collapsed.isEmpty ? '无标题' : collapsed;
  }

  /// 清理非法文件名字符并限制 UTF-8 字节长度（防止超出 Android/Linux 255 字节上限）。
  static String _sanitizeFileName(String raw) {
    final cleaned = _singleLine(raw).replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    const maxBytes = 120;
    final buf = StringBuffer();
    int byteCount = 0;
    for (final rune in cleaned.runes) {
      final ch = String.fromCharCode(rune);
      final chBytes = utf8.encode(ch).length;
      if (byteCount + chBytes > maxBytes) break;
      buf.write(ch);
      byteCount += chBytes;
    }
    final result = buf.toString().trim();
    return result.isEmpty ? 'note' : result;
  }

  static String _formatTime(DateTime dt) {
    final y = dt.year;
    final mo = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    return '$y-$mo-$d $h:$mi';
  }
}
