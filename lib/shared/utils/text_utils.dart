/// UTF-16 代理对安全截断与笔记摘要生成工具。
///
/// 防止 `String.substring` 切裂 4 字节 Emoji 或扩展汉字的 UTF-16 高低位代理对，
/// 避免在 `ParagraphBuilder.addText` 渲染阶段抛出非法 UTF-16 异常。
class TextUtils {
  TextUtils._();

  /// 按最大 UTF-16 码元数安全截断，若末尾落入高位代理（0xD800..0xDBFF）则回退 1 位。
  static String safeTruncateUtf16(String input, int maxCodeUnits) {
    if (input.length <= maxCodeUnits) return input;
    var end = maxCodeUnits.clamp(0, input.length);
    if (end > 0 && end < input.length) {
      final lastUnit = input.codeUnitAt(end - 1);
      if (lastUnit >= 0xD800 && lastUnit <= 0xDBFF) {
        end -= 1;
      }
    }
    return input.substring(0, end);
  }

  /// 先在 O(1) 窗口内安全截断，再仅对短片段折叠换行，避免对长正文全量拷贝与非法 UTF-16 崩溃。
  static String buildSafePreview(
    String content,
    int maxCodeUnits, {
    String emptyFallback = '',
  }) {
    if (content.isEmpty) return emptyFallback;

    final windowLimit = (maxCodeUnits + 32).clamp(0, content.length);
    final windowSlice = safeTruncateUtf16(content, windowLimit);
    final singleLine = windowSlice.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    if (singleLine.isEmpty) return emptyFallback;

    if (singleLine.length <= maxCodeUnits &&
        windowSlice.length == content.length) {
      return singleLine;
    }
    final clipped = safeTruncateUtf16(singleLine, maxCodeUnits);
    return '$clipped...';
  }
}
