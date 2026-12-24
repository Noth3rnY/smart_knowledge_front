import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart' hide ContextExtensionss;

import '../../core/database/app_database.dart';
import '../../core/enum/note_filter_mode.dart';
import '../../core/enum/note_sort_mode.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/frosted_container.dart';
import '../../theme/app_theme.dart';
import 'note_list_controller.dart';

/// 笔记列表首页——Samsung Notes 风格。
///
/// 支持文件夹分类、收藏筛选、置顶分组与防误删回收站入口。
class NoteListPage extends StatefulWidget {
  const NoteListPage({super.key});

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  late final NoteListController _controller;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showTitle = ValueNotifier<bool>(true);
  static const double _kFadeThreshold = 40.0;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(NoteListController());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final shouldShow = !_scrollController.hasClients ||
        _scrollController.offset < _kFadeThreshold;
    if (_showTitle.value != shouldShow) {
      _showTitle.value = shouldShow;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _showTitle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return FScaffold(
      child: SafeArea(
        child: Obx(() {
          if (_controller.isLoading) {
            return const Center(child: FCircularProgress());
          }

          final groups = _controller.noteGroups;
          return Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 52),
                  _buildFolderFilterBar(context, theme),
                  Expanded(
                    child: groups.isEmpty
                        ? _buildEmptyState(theme)
                        : _buildGroupedList(context, theme, groups),
                  ),
                ],
              ),
              Positioned(
                bottom: 24,
                right: 24,
                child: _buildFrostedFab(theme),
              ),
              _buildTopBar(theme),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildTopBar(FThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 16, right: 12),
      child: Row(
        children: [
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _showTitle,
              builder: (_, show, child) => AnimatedOpacity(
                opacity: show ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: child,
              ),
              child: Text(
                '笔记',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.xl.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FrostedContainer(
            blurSigma: AppTheme.frost.blurSigma,
            backgroundColor: theme.colors.background.withValues(
              alpha: AppTheme.frost.barAlpha,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radius.full),
            border: Border.all(
              color: theme.colors.border.withValues(alpha: 0.35),
              width: AppTheme.frost.borderWidth,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => Get.toNamed(Routes.search),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Icon(
                      FLucideIcons.search,
                      size: 18,
                      color: theme.colors.foreground,
                    ),
                  ),
                ),
                Container(
                  width: 0.5,
                  height: 20,
                  color: theme.colors.border.withValues(alpha: 0.35),
                ),
                GestureDetector(
                  onTap: () => _showSortDialog(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Icon(
                      FLucideIcons.arrowUpDown,
                      size: 18,
                      color: _controller.sortMode != NoteSortMode.updatedAt
                          ? theme.colors.primary
                          : theme.colors.foreground,
                    ),
                  ),
                ),
                Container(
                  width: 0.5,
                  height: 20,
                  color: theme.colors.border.withValues(alpha: 0.35),
                ),
                GestureDetector(
                  onTap: () async {
                    await Get.toNamed(Routes.trash);
                    _controller.loadNotes();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          FLucideIcons.trash2,
                          size: 18,
                          color: theme.colors.foreground,
                        ),
                        if (_controller.trashCount > 0) ...[
                          const SizedBox(width: 4),
                          Text(
                            '${_controller.trashCount}',
                            style: theme.typography.xs3.copyWith(
                              color: theme.colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 0.5,
                  height: 20,
                  color: theme.colors.border.withValues(alpha: 0.35),
                ),
                GestureDetector(
                  onTap: () async {
                    await Get.toNamed(Routes.settings);
                    _controller.loadNotes();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Icon(
                      FLucideIcons.settings,
                      size: 18,
                      color: theme.colors.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 顶部横向文件夹与收藏筛选条（自适应大字体高度，不写死 44px 防裁切）。
  Widget _buildFolderFilterBar(BuildContext context, FThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
          _buildFilterChip(
            theme: theme,
            label: '全部 (${_controller.notes.length})',
            selected: _controller.filterMode == NoteFilterMode.all,
            onTap: _controller.selectAllFilter,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            theme: theme,
            label: '收藏',
            icon: FLucideIcons.star,
            selected: _controller.filterMode == NoteFilterMode.favorites,
            onTap: _controller.selectFavoritesFilter,
          ),
          ..._controller.folders.map((folder) {
            final selected = _controller.filterMode == NoteFilterMode.folder &&
                _controller.selectedFolderId == folder.id;
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildFilterChip(
                theme: theme,
                label: folder.name,
                dotColor: _parseColor(folder.colorHex, theme.colors.primary),
                selected: selected,
                onTap: () => _controller.selectFolderFilter(folder.id),
                onLongPress: () => _showManageFolderDialog(context, folder),
              ),
            );
          }),
          const SizedBox(width: 8),
          _buildFilterChip(
            theme: theme,
            label: '新建文件夹',
            icon: FLucideIcons.folderPlus,
            selected: false,
            onTap: () => _showCreateFolderDialog(context),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildFilterChip({
    required FThemeData theme,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    IconData? icon,
    Color? dotColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? theme.colors.primary.withValues(alpha: 0.22)
              : theme.colors.secondary,
          borderRadius: BorderRadius.circular(AppTheme.radius.full),
          border: Border.all(
            color: selected
                ? theme.colors.primary.withValues(alpha: 0.6)
                : theme.colors.border.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ] else if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: selected
                    ? theme.colors.primary
                    : theme.colors.mutedForeground,
              ),
              const SizedBox(width: 5),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.xs.copyWith(
                  color:
                      selected ? theme.colors.primary : theme.colors.foreground,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(FThemeData theme) {
    final bool isFiltered = _controller.filterMode != NoteFilterMode.all;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFiltered ? FLucideIcons.folderOpen : FLucideIcons.notebookPen,
            size: 56,
            color: theme.colors.mutedForeground,
          ),
          SizedBox(height: AppTheme.spacing.lg),
          Text(
            isFiltered ? '当前分组下暂无笔记' : '还没有笔记',
            style: theme.typography.lg.copyWith(
              color: theme.colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppTheme.spacing.sm),
          Text(
            isFiltered ? '长按任意笔记卡片可将其移入文件夹或加入收藏' : '点击右下角按钮创建第一条笔记',
            style: theme.typography.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    FThemeData theme,
    List<NoteGroup> groups,
  ) {
    final List<_ListItem> items = [];
    for (final group in groups) {
      items.add(_ListItem.header(group.title));
      for (final note in group.notes) {
        items.add(_ListItem.note(note));
      }
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.only(top: 4, bottom: 88),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item.isHeader) {
          return _buildSectionHeader(item.title!, theme);
        }
        return _buildNoteCard(context, item.note!, theme);
      },
    );
  }

  Widget _buildSectionHeader(String title, FThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          if (title == '置顶') ...[
            Icon(
              FLucideIcons.pin,
              size: 13,
              color: theme.colors.primary,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            title,
            style: theme.typography.sm.copyWith(
              color: title == '置顶'
                  ? theme.colors.primary
                  : theme.colors.mutedForeground,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(
    BuildContext context,
    Note note,
    FThemeData theme,
  ) {
    final preview = _controller.notePreview(note);
    final isCreatedSort = _controller.sortMode == NoteSortMode.createdAt;
    final timeStr = isCreatedSort
        ? '创建于 ${_formatNoteTime(note.createdAt)}'
        : _formatNoteTime(note.updatedAt);
    final pinned = _controller.isPinned(note.id);
    final favorite = _controller.isFavorite(note.id);
    final folder = _controller.folderForNote(note.id);

    return GestureDetector(
      onTap: () async {
        await Get.toNamed(
          Routes.noteDetail,
          parameters: {Routes.paramId: '${note.id}'},
        );
        _controller.loadNotes();
      },
      onLongPress: () => _showNoteActionDialog(context, note),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colors.secondary,
          borderRadius: BorderRadius.circular(AppTheme.radius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  timeStr,
                  style: theme.typography.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                if (folder != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _parseColor(folder.colorHex, theme.colors.primary)
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppTheme.radius.sm),
                        ),
                        child: Text(
                          folder.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.xs3.copyWith(
                            color: _parseColor(
                              folder.colorHex,
                              theme.colors.primary,
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else
                  const Spacer(),
                if (pinned)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(
                      FLucideIcons.pin,
                      size: 13,
                      color: theme.colors.primary,
                    ),
                  ),
                if (favorite)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(
                      FLucideIcons.star,
                      size: 13,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.md.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (preview != '无内容') ...[
              const SizedBox(height: 4),
              Text(
                preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
            if (_controller.tagsForNote(note.id).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _controller
                      .tagsForNote(note.id)
                      .map((t) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colors.primary
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radius.full,
                              ),
                            ),
                            child: Text(
                              t,
                              style: theme.typography.xs3.copyWith(
                                color: theme.colors.primary,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrostedFab(FThemeData theme) {
    return GestureDetector(
      onTap: () async {
        await Get.toNamed(Routes.noteEditor);
        _controller.loadNotes();
      },
      child: FrostedContainer(
        width: 58,
        height: 58,
        blurSigma: 0,
        backgroundColor: theme.colors.primary.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        alignment: Alignment.center,
        child: Icon(
          FLucideIcons.plus,
          color: theme.colors.primaryForeground,
          size: 26,
        ),
      ),
    );
  }

  Color _parseColor(String hex, Color fallback) {
    try {
      final clean = hex.replaceFirst('#', '');
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      }
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  String _formatNoteTime(DateTime dt) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final noteDay = DateTime(dt.year, dt.month, dt.day);

    if (!noteDay.isBefore(todayStart)) {
      final period = dt.hour >= 12 ? '下午' : '上午';
      final h = dt.hour > 12
          ? dt.hour - 12
          : (dt.hour == 0 ? 12 : dt.hour);
      final m = dt.minute.toString().padLeft(2, '0');
      return '$period $h:$m';
    }
    return '${dt.month}月${dt.day}日';
  }

  /// 排序方式选择弹窗。
  void _showSortDialog(BuildContext context) {
    final current = _controller.sortMode;
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: const Text('排序方式'),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: NoteSortMode.values.map((mode) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FButton(
                  variant: current == mode ? .primary : .outline,
                  size: .sm,
                  onPress: () {
                    Navigator.of(ctx).pop();
                    _controller.setSortMode(mode);
                  },
                  child: Text(mode.label),
                ),
              );
            }).toList(),
          ),
          actions: [
            FButton(
              variant: .ghost,
              size: .sm,
              onPress: () => Navigator.of(ctx).pop(),
              child: const Text('关闭'),
            ),
          ],
        ),
      ),
    );
  }

  /// 长按笔记卡片弹出快捷菜单（置顶 / 收藏 / 移入文件夹 / 创建副本 / 移入回收站）。
  void _showNoteActionDialog(BuildContext context, Note note) {
    final pinned = _controller.isPinned(note.id);
    final favorite = _controller.isFavorite(note.id);
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: Text(
            note.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FButton(
                variant: .outline,
                size: .sm,
                onPress: () {
                  Navigator.of(ctx).pop();
                  _controller.togglePinned(note.id);
                },
                child: Text(pinned ? '取消置顶' : '置顶笔记'),
              ),
              const SizedBox(height: 8),
              FButton(
                variant: .outline,
                size: .sm,
                onPress: () {
                  Navigator.of(ctx).pop();
                  _controller.toggleFavorite(note.id);
                },
                child: Text(favorite ? '取消收藏' : '加入收藏'),
              ),
              const SizedBox(height: 8),
              FButton(
                variant: .outline,
                size: .sm,
                onPress: () {
                  Navigator.of(ctx).pop();
                  _showAssignFolderDialog(context, note);
                },
                child: const Text('移动到文件夹'),
              ),
              const SizedBox(height: 8),
              FButton(
                variant: .outline,
                size: .sm,
                onPress: () {
                  Navigator.of(ctx).pop();
                  _controller.duplicateNote(note.id);
                },
                child: const Text('创建副本'),
              ),
              const SizedBox(height: 8),
              FButton(
                variant: .destructive,
                size: .sm,
                onPress: () {
                  Navigator.of(ctx).pop();
                  _controller.deleteNote(note.id);
                },
                child: const Text('移入回收站'),
              ),
            ],
          ),
          actions: [
            FButton(
              variant: .ghost,
              size: .sm,
              onPress: () => Navigator.of(ctx).pop(),
              child: const Text('关闭'),
            ),
          ],
        ),
      ),
    );
  }

  /// 选择笔记目标文件夹。
  void _showAssignFolderDialog(BuildContext context, Note note) {
    final currentFolderId = _controller.markForNote(note.id)?.folderId;
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: const Text('选择文件夹'),
          body: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FButton(
                    variant: currentFolderId == null ? .primary : .outline,
                    size: .sm,
                    onPress: () {
                      Navigator.of(ctx).pop();
                      _controller.assignFolder(noteId: note.id, folderId: null);
                    },
                    child: const Text('未分类'),
                  ),
                  ..._controller.folders.map(
                    (folder) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: FButton(
                        variant:
                            currentFolderId == folder.id ? .primary : .outline,
                        size: .sm,
                        onPress: () {
                          Navigator.of(ctx).pop();
                          _controller.assignFolder(
                            noteId: note.id,
                            folderId: folder.id,
                          );
                        },
                        child: Flexible(
                          child: Text(
                            folder.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            FButton(
              variant: .ghost,
              size: .sm,
              onPress: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
          ],
        ),
      ),
    );
  }

  /// 新建文件夹弹窗。
  void _showCreateFolderDialog(BuildContext context) {
    String folderName = '';
    String selectedColor = NoteListController.folderColorPresets.first;
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => StatefulBuilder(
        builder: (innerCtx, setDialogState) => FTheme(
          data: innerCtx.theme,
          child: FDialog(
            style: style,
            animation: animation,
            title: const Text('新建文件夹'),
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FTextField(
                  control: .managed(
                    initial: TextEditingValue.empty,
                    onChange: (v) => folderName = v.text,
                  ),
                  hint: '例如：数据库复习、读书笔记',
                  autofocus: true,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: NoteListController.folderColorPresets.map((hex) {
                    final color = _parseColor(hex, innerCtx.theme.colors.primary);
                    final isSelected = selectedColor == hex;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedColor = hex),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: innerCtx.theme.colors.foreground,
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            actions: [
              FButton(
                variant: .outline,
                size: .sm,
                onPress: () => Navigator.of(ctx).pop(),
                child: const Text('取消'),
              ),
              FButton(
                variant: .primary,
                size: .sm,
                onPress: () async {
                  final ok = await _controller.createFolder(
                    name: folderName,
                    colorHex: selectedColor,
                  );
                  if (ok && ctx.mounted) {
                    Navigator.of(ctx).pop();
                  }
                },
                child: const Text('创建'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 长按文件夹弹窗（重命名 / 删除）。
  void _showManageFolderDialog(BuildContext context, Folder folder) {
    String renamed = folder.name;
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: Text('管理文件夹「${folder.name}」'),
          body: FTextField(
            control: .managed(
              initial: TextEditingValue(text: folder.name),
              onChange: (v) => renamed = v.text,
            ),
            hint: '输入新文件夹名称',
          ),
          actions: [
            FButton(
              variant: .ghost,
              size: .sm,
              onPress: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
            FButton(
              variant: .destructive,
              size: .sm,
              onPress: () {
                Navigator.of(ctx).pop();
                _controller.deleteFolder(folder.id);
              },
              child: const Text('删除'),
            ),
            FButton(
              variant: .primary,
              size: .sm,
              onPress: () async {
                final ok = await _controller.renameFolder(
                  folderId: folder.id,
                  newName: renamed,
                );
                if (ok && ctx.mounted) {
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListItem {
  final bool isHeader;
  final String? title;
  final Note? note;

  const _ListItem.header(this.title)
      : isHeader = true,
        note = null;

  const _ListItem.note(this.note)
      : isHeader = false,
        title = null;
}
