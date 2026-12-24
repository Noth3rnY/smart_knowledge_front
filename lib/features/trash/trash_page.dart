import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart' hide ContextExtensionss;

import '../../core/database/app_database.dart';
import '../../shared/utils/text_utils.dart';
import '../../shared/widgets/frosted_container.dart';
import '../../theme/app_theme.dart';
import 'trash_controller.dart';

/// 本地回收站页面。
///
/// 展示 30 天内删除的笔记快照，支持一键事务恢复或彻底删除。
class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  late final String _controllerTag;
  late final TrashController _controller;

  @override
  void initState() {
    super.initState();
    _controllerTag = UniqueKey().toString();
    _controller = Get.put(TrashController(), tag: _controllerTag);
  }

  @override
  void dispose() {
    Get.delete<TrashController>(tag: _controllerTag, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return FScaffold(
      child: SafeArea(
        child: Stack(
          children: [
            Obx(() {
              if (_controller.isLoading) {
                return const Center(child: FCircularProgress());
              }
              if (_controller.trashNotes.isEmpty) {
                return _buildEmptyState(theme);
              }
              return ListView.builder(
                padding: const EdgeInsets.only(top: 60, bottom: 32),
                itemCount: _controller.trashNotes.length,
                itemBuilder: (context, index) => _buildTrashCard(
                  context: context,
                  item: _controller.trashNotes[index],
                  controller: _controller,
                  theme: theme,
                ),
              );
            }),
            _buildTopBar(context, _controller, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    TrashController controller,
    FThemeData theme,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 12, right: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(closeOverlays: true),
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
              child: Icon(
                FLucideIcons.chevronLeft,
                size: 18,
                color: theme.colors.foreground,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '回收站',
            style: theme.typography.md.copyWith(fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          Obx(() {
            if (controller.trashNotes.isEmpty) {
              return const SizedBox.shrink();
            }
            return GestureDetector(
              onTap: () => _showClearAllDialog(context, controller),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Text(
                  '清空',
                  style: theme.typography.xs.copyWith(
                    color: theme.colors.destructive,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(FThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            FLucideIcons.trash2,
            size: 52,
            color: theme.colors.mutedForeground,
          ),
          SizedBox(height: AppTheme.spacing.md),
          Text(
            '回收站为空',
            style: theme.typography.lg.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: AppTheme.spacing.xs),
          Text(
            '删除的笔记会保留 30 天，随时可以一键恢复',
            style: theme.typography.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrashCard({
    required BuildContext context,
    required TrashNote item,
    required TrashController controller,
    required FThemeData theme,
  }) {
    final tags = controller.decodeTags(item.tagsSnapshot);
    final daysLeft = controller.remainingDays(item.expireAt);
    final summary = TextUtils.buildSafePreview(
      item.content,
      AppTheme.constants.summaryMaxChars,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
              Expanded(
                child: Text(
                  '删除于 ${_formatDateTime(item.deletedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '剩余 $daysLeft 天',
                style: theme.typography.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.md.copyWith(fontWeight: FontWeight.w600),
          ),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: tags
                  .map(
                    (t) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colors.primary.withValues(alpha: 0.12),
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
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                FButton(
                  variant: .outline,
                  size: .sm,
                  mainAxisSize: .min,
                  onPress: () => _showDeleteOneDialog(context, controller, item),
                  child: Text(
                    '彻底删除',
                    style: TextStyle(color: theme.colors.destructive),
                  ),
                ),
                FButton(
                  variant: .primary,
                  size: .sm,
                  mainAxisSize: .min,
                  onPress: () => controller.restoreNote(item),
                  child: const Text('一键恢复'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final mo = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    return '$mo/$d $h:$mi';
  }

  void _showDeleteOneDialog(
    BuildContext context,
    TrashController controller,
    TrashNote item,
  ) {
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: const Text('彻底删除'),
          body: Text('确定要永久删除「${item.title}」吗？删除后无法恢复。'),
          actions: [
            FButton(
              variant: .outline,
              size: .sm,
              onPress: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
            FButton(
              variant: .destructive,
              size: .sm,
              onPress: () {
                Navigator.of(ctx).pop();
                controller.deletePermanently(item);
              },
              child: const Text('彻底删除'),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, TrashController controller) {
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => FTheme(
        data: ctx.theme,
        child: FDialog(
          style: style,
          animation: animation,
          title: const Text('清空回收站'),
          body: const Text('确定要永久删除回收站中的全部笔记吗？此操作不可撤销。'),
          actions: [
            FButton(
              variant: .outline,
              size: .sm,
              onPress: () => Navigator.of(ctx).pop(),
              child: const Text('取消'),
            ),
            FButton(
              variant: .destructive,
              size: .sm,
              onPress: () {
                Navigator.of(ctx).pop();
                controller.clearAll();
              },
              child: const Text('清空'),
            ),
          ],
        ),
      ),
    );
  }
}
