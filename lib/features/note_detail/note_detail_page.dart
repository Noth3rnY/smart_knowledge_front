import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart' hide ContextExtensionss;

import '../../core/database/app_database.dart';
import '../../routes/app_routes.dart';
import '../../shared/utils/text_utils.dart';
import '../../shared/utils/url_launcher_helper.dart';
import '../../shared/widgets/frosted_container.dart';
import '../../theme/app_theme.dart';
import 'note_detail_controller.dart';

/// 笔记详情页。
///
/// 正文顶部展示大标题，顶部标题在滚离顶部时淡出，
/// 底部毛玻璃浮动工具栏。
class NoteDetailPage extends StatefulWidget {
  const NoteDetailPage({super.key});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  late final String _controllerTag;
  late final NoteDetailController _controller;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showTitle = ValueNotifier<bool>(true);
  static const double _kFadeThreshold = 40.0;

  @override
  void initState() {
    super.initState();
    _controllerTag = UniqueKey().toString();
    _controller = Get.put(NoteDetailController(), tag: _controllerTag);
    final id = Get.parameters[Routes.paramId];
    final parsedId = int.tryParse(id ?? '');
    if (parsedId != null && _controller.note?.id != parsedId) {
      _controller.loadNote(parsedId);
    }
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
    Get.delete<NoteDetailController>(tag: _controllerTag, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        canPop: !_controller.hasHistory,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final handled = await _controller.handleBack();
          if (!mounted) return;
          if (handled) {
            _scrollToTop();
          } else {
            Get.back(closeOverlays: true);
          }
        },
        child: FScaffold(
          child: SafeArea(
            child: _buildScaffoldBody(context),
          ),
        ),
      ),
    );
  }

  void _scrollToTop() {
    if (!_showTitle.value) {
      _showTitle.value = true;
    }
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _buildScaffoldBody(BuildContext context) {
    final theme = context.theme;
    if (_controller.isLoading) {
      return const Center(child: FCircularProgress());
    }

    final note = _controller.note;
    if (note == null) {
      return Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  FLucideIcons.fileX,
                  size: 48,
                  color: theme.colors.mutedForeground,
                ),
                const SizedBox(height: 12),
                Text(
                  '该笔记不存在或已被移除',
                  style: theme.typography.md.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          _buildTopBar(theme, showCopy: false),
        ],
      );
    }

    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      style: theme.typography.xl2.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _controller.estimatedReadMinutes > 0
                              ? '${_formatDateTime(note.updatedAt)} · '
                                  '约 ${_controller.wordCount} 字 · '
                                  '阅读 ${_controller.estimatedReadMinutes} 分钟'
                              : '${_formatDateTime(note.updatedAt)} · 暂无正文',
                          style: theme.typography.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _showFolderPicker(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colors.secondary,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radius.full,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  FLucideIcons.folder,
                                  size: 11,
                                  color: theme.colors.mutedForeground,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _controller.currentFolder?.name ?? '未分类',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.typography.xs3.copyWith(
                                      color: theme.colors.mutedForeground,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_controller.isIndexed)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radius.full,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  FLucideIcons.sparkles,
                                  size: 11,
                                  color: Color(0xFF10B981),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '已建语义索引',
                                  style: theme.typography.xs3.copyWith(
                                    color: const Color(0xFF10B981),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),

                    if (_controller.tags.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: AppTheme.spacing.sm,
                        runSpacing: AppTheme.spacing.xs,
                        children: _controller.tags
                            .map(
                              (t) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colors.secondary,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radius.full,
                                  ),
                                ),
                                child: Text(
                                  t.name,
                                  style: theme.typography.xs.copyWith(
                                    color: theme.colors.secondaryForeground,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],

                    const SizedBox(height: 20),
                    Container(
                      height: 0.5,
                      color: theme.colors.border,
                    ),
                    const SizedBox(height: 16),

                    if (note.content.isNotEmpty)
                      RepaintBoundary(
                        child: MarkdownBody(
                          data: note.content,
                          styleSheet: _buildMarkdownStyle(theme),
                          onTapLink: (text, href, title) {
                            if (href != null) {
                              openUrlWithConfirm(context, href);
                            }
                          },
                        ),
                      )
                    else
                      Text(
                        '暂无内容',
                        style: theme.typography.md.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),

                    if (_controller.relatedNotes.isNotEmpty)
                      _buildRelatedNotesSection(theme),

                    const SizedBox(height: 84),
                  ],
                ),
              ),
            ),
          ],
        ),

        _buildTopBar(theme),

        _buildFloatingBottomBar(theme),
      ],
    );
  }

  Widget _buildRelatedNotesSection(FThemeData theme) {
    final related = _controller.relatedNotes;
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 0.5, color: theme.colors.border),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                FLucideIcons.sparkles,
                size: 14,
                color: theme.colors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '语义相关笔记（离线 AI 推荐）',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.sm.copyWith(
                    color: theme.colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...related.map(
            (item) => GestureDetector(
              onTap: () async {
                await _controller.openRelatedNote(item.note.id);
                _scrollToTop();
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: theme.colors.secondary,
                  borderRadius: BorderRadius.circular(AppTheme.radius.lg),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.note.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.sm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (item.note.content.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              TextUtils.buildSafePreview(
                                item.note.content,
                                AppTheme.constants.summaryMaxChars,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.xs.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppTheme.radius.sm),
                      ),
                      child: Text(
                        '${(item.similarity * 100).toStringAsFixed(0)}%',
                        style: theme.typography.xs3.copyWith(
                          color: theme.colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(FThemeData theme, {bool showCopy = true}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 12, right: 12),
      child: Row(
        children: [
          _buildFrostedCircleBtn(
            theme: theme,
            onTap: () async {
              final handled = await _controller.handleBack();
              if (!mounted) return;
              if (handled) {
                _scrollToTop();
              } else {
                Get.back(closeOverlays: true);
              }
            },
            child: Icon(
              FLucideIcons.chevronLeft,
              size: 18,
              color: theme.colors.foreground,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ValueListenableBuilder<bool>(
              valueListenable: _showTitle,
              builder: (_, show, child) => AnimatedOpacity(
                opacity: show ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: child,
              ),
              child: Text(
                _controller.note?.title ?? '笔记详情',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.md.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (showCopy) ...[
            const SizedBox(width: 8),
            _buildFrostedCircleBtn(
              theme: theme,
              onTap: () => _showRevisionsDialog(context),
              child: Icon(
                FLucideIcons.history,
                size: 16,
                color: _controller.revisionCount > 0
                    ? theme.colors.primary
                    : theme.colors.foreground,
              ),
            ),
            const SizedBox(width: 8),
            _buildFrostedCircleBtn(
              theme: theme,
              onTap: _copyFullNote,
              child: Icon(
                FLucideIcons.copy,
                size: 16,
                color: theme.colors.foreground,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _copyFullNote() async {
    final note = _controller.note;
    if (note == null) return;
    final text = note.content.isEmpty
        ? '# ${note.title}'
        : '# ${note.title}\n\n${note.content}';
    await Clipboard.setData(ClipboardData(text: text));
    Get.snackbar(
      '已复制',
      '笔记全文已复制到剪贴板',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Widget _buildFloatingBottomBar(FThemeData theme) {
    return Positioned(
      bottom: AppTheme.frost.barBottomMargin,
      left: AppTheme.frost.barHorizontalMargin,
      right: AppTheme.frost.barHorizontalMargin,
      child: FrostedContainer(
        blurSigma: AppTheme.frost.blurSigma,
        backgroundColor: theme.colors.background.withValues(
          alpha: AppTheme.frost.barAlpha,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radius.full),
        border: Border.all(
          color: theme.colors.border.withValues(alpha: 0.35),
          width: AppTheme.frost.borderWidth,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Flexible(
              child: _ToolbarAction(
                icon: FLucideIcons.pin,
                label: _controller.isPinned ? '已置顶' : '置顶',
                isHighlighted: _controller.isPinned,
                onTap: _controller.togglePinned,
                theme: theme,
              ),
            ),
            Flexible(
              child: _ToolbarAction(
                icon: FLucideIcons.star,
                label: _controller.isFavorite ? '已收藏' : '收藏',
                isHighlighted: _controller.isFavorite,
                onTap: _controller.toggleFavorite,
                theme: theme,
              ),
            ),
            Flexible(
              child: _ToolbarAction(
                icon: FLucideIcons.pencil,
                label: '编辑',
                onTap: () async {
                  final noteId = _controller.note?.id;
                  if (noteId != null) {
                    await Get.toNamed(
                      Routes.noteEditor,
                      parameters: {Routes.paramId: '$noteId'},
                    );
                    if (!mounted) return;
                    _controller.loadNote(noteId);
                  }
                },
                theme: theme,
              ),
            ),
            Flexible(
              child: _ToolbarAction(
                icon: FLucideIcons.share2,
                label: '分享',
                onTap: _controller.exportCurrentNote,
                theme: theme,
              ),
            ),
            Flexible(
              child: _ToolbarAction(
                icon: FLucideIcons.trash2,
                label: '删除',
                onTap: () => _showDeleteDialog(context),
                isDestructive: true,
                theme: theme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrostedCircleBtn({
    required FThemeData theme,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: FrostedContainer(
        width: 40,
        height: 40,
        blurSigma: AppTheme.frost.blurSigma,
        backgroundColor: theme.colors.background.withValues(
          alpha: AppTheme.frost.btnAlpha,
        ),
        border: Border.all(
          color: theme.colors.border.withValues(alpha: 0.35),
          width: AppTheme.frost.borderWidth,
        ),
        shape: BoxShape.circle,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final y = dt.year;
    final mo = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    return '$y/$mo/$d $h:$mi';
  }

  MarkdownStyleSheet _buildMarkdownStyle(FThemeData theme) {
    final base = theme.typography.md;
    final muted = base.copyWith(color: theme.colors.mutedForeground);

    return MarkdownStyleSheet(
      p: base,
      h1: theme.typography.xl2.copyWith(fontWeight: FontWeight.w700),
      h2: theme.typography.xl.copyWith(fontWeight: FontWeight.w700),
      h3: theme.typography.lg.copyWith(fontWeight: FontWeight.w600),
      h4: theme.typography.md.copyWith(fontWeight: FontWeight.w600),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: theme.colors.border, width: 3),
        ),
      ),
      blockquotePadding: const EdgeInsets.only(left: 12),
      code: theme.typography.sm.copyWith(
        fontFamily: 'monospace',
        color: theme.colors.foreground,
        backgroundColor: theme.colors.secondary,
      ),
      codeblockDecoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(AppTheme.radius.md),
      ),
      listBullet: muted,
    );
  }

  void _showFolderPicker(BuildContext context) {
    final currentId = _controller.noteMark?.folderId;
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: const Text('移动到文件夹'),
          body: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FButton(
                    variant: currentId == null ? .primary : .outline,
                    size: .sm,
                    onPress: () {
                      Navigator.of(ctx).pop();
                      _controller.assignFolder(null);
                    },
                    child: const Text('未分类'),
                  ),
                  ..._controller.folders.map(
                    (folder) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: FButton(
                        variant: currentId == folder.id ? .primary : .outline,
                        size: .sm,
                        onPress: () {
                          Navigator.of(ctx).pop();
                          _controller.assignFolder(folder.id);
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

  Future<void> _showRevisionsDialog(BuildContext context) async {
    final revisions = await _controller.loadRevisionsForCurrentNote();
    if (!context.mounted) return;
    showFDialog(
      context: context,
      builder: (ctx, style, animation) {
        final theme = ctx.theme;
        return FTheme(
          data: theme,
          child: FDialog(
            style: style,
            animation: animation,
            title: Text('历史版本（${revisions.length}）'),
            body: revisions.isEmpty
                ? Text(
                    '暂无历史版本。每次修改并保存笔记时，系统会自动留存旧版快照供随时回滚。',
                    style: theme.typography.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  )
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 340),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: revisions
                            .map((rev) => _buildRevisionItem(ctx, theme, rev))
                            .toList(),
                      ),
                    ),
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
        );
      },
    );
  }

  Widget _buildRevisionItem(
    BuildContext dialogCtx,
    FThemeData theme,
    NoteRevision rev,
  ) {
    final preview = TextUtils.buildSafePreview(
      rev.contentSnapshot,
      60,
      emptyFallback: '（无正文）',
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(AppTheme.radius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'v${rev.revisionNo} · ${rev.wordCount} 字',
                style: theme.typography.xs.copyWith(
                  color: theme.colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _formatDateTime(rev.createdAt),
                style: theme.typography.xs3.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            rev.titleSnapshot,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.sm.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  rev.changeSummary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.xs3.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FButton(
                variant: .outline,
                size: .sm,
                mainAxisSize: .min,
                onPress: () {
                  Navigator.of(dialogCtx).pop();
                  _controller.restoreRevision(rev);
                },
                child: const Text('恢复此版'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: const Text('移入回收站'),
          body: Text('确定要将「${_controller.note?.title}」移入回收站吗？30 天内可随时恢复。'),
          actions: [
            FButton(
              variant: .outline,
              size: .sm,
              child: const Text('取消'),
              onPress: () => Navigator.of(ctx).pop(),
            ),
            FButton(
              variant: .destructive,
              size: .sm,
              child: const Text('移入回收站'),
              onPress: () {
                Navigator.of(ctx).pop();
                _controller.deleteNote();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 底部工具栏单个操作按钮（缩小版）。
class _ToolbarAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool isHighlighted;
  final FThemeData theme;

  const _ToolbarAction({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.theme,
    this.isDestructive = false,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? theme.colors.destructive
        : isHighlighted
            ? theme.colors.primary
            : theme.colors.foreground;
    final labelColor = isDestructive
        ? theme.colors.destructive
        : isHighlighted
            ? theme.colors.primary
            : theme.colors.mutedForeground;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color).paddingAll(2),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.xs2.copyWith(color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
