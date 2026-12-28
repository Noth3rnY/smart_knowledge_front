/// 笔记列表排序方式。
enum NoteSortMode {
  /// 按最近编辑时间倒序（默认，按时间段分组）。
  updatedAt('按最近编辑'),

  /// 按创建时间倒序。
  createdAt('按创建时间'),

  /// 按标题字符序升序。
  title('按标题排序');

  const NoteSortMode(this.label);

  /// 界面展示名称。
  final String label;
}
