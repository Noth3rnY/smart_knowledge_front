import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart' hide ContextExtensionss;

import '../../core/database/app_database.dart';
import '../../core/enum/embedding_backend.dart';
import '../../routes/app_routes.dart';
import '../../shared/utils/url_launcher_helper.dart';
import '../../shared/widgets/frosted_container.dart';
import '../../theme/app_theme.dart';
import 'settings_controller.dart';

/// 设置页。
///
/// 管理 LLM API 配置、嵌入后端选择、自动标签开关。
/// 顶部标题在滚离顶部时淡出。
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final String _controllerTag;
  late final SettingsController _controller;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showTitle = ValueNotifier<bool>(true);
  static const double _kFadeThreshold = 40.0;

  @override
  void initState() {
    super.initState();
    _controllerTag = UniqueKey().toString();
    _controller = Get.put(SettingsController(), tag: _controllerTag);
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
    Get.delete<SettingsController>(tag: _controllerTag, force: true);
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

              return SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 52),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader(theme, 'LLM API'),
                    _buildApiKeyField(),
                    _buildBaseUrlField(),
                    _buildModelNameField(),
                    const FDivider(),
                    _buildSectionHeader(theme, '嵌入方案'),
                    _buildEmbeddingSelector(theme),
                    _buildSemanticIndexCard(theme),
                    const FDivider(),
                    _buildSectionHeader(theme, '标签'),
                    _buildAutoTagSwitch(theme),
                    const FDivider(),
                    _buildSectionHeader(theme, '数据管理'),
                    _buildTrashTile(theme),
                    _buildExportAllTile(theme),
                    _buildExportRecordsTile(theme),
                    const FDivider(),
                    _buildSectionHeader(theme, '关于'),
                    _buildAboutTile(theme),
                    SizedBox(height: AppTheme.spacing.xxl),
                  ],
                ),
              );
            }),
            _buildTopBar(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(FThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 12, right: 16),
      child: Row(
        children: [
          _buildFrostedCircleBtn(
            theme: theme,
            onTap: () => Get.back(closeOverlays: true),
            child: Icon(
              FLucideIcons.chevronLeft,
              size: 18,
              color: theme.colors.foreground,
            ),
          ),
          const SizedBox(width: 10),
          ValueListenableBuilder<bool>(
            valueListenable: _showTitle,
            builder: (_, show, child) => AnimatedOpacity(
              opacity: show ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: child,
            ),
            child: Text(
              '设置',
              style: theme.typography.md.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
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

  Widget _buildSectionHeader(FThemeData theme, String title) {
    return Padding(
      padding: AppTheme.edgeInsets.sectionHeader,
      child: Text(
        title,
        style: theme.typography.md.copyWith(
          color: theme.colors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildApiKeyField() {
    return Padding(
      padding: AppTheme.edgeInsets.fieldPadding,
      child: FTextField(
        control: .managed(
          controller: _controller.apiKeyController,
          onChange: (v) => _controller.saveApiKey(v.text),
        ),
        label: const Text('API Key'),
        hint: 'sk-xxxxxxxxxxxx',
        description: const Text('用于 LLM 自动打标签和 API 嵌入降级'),
        obscureText: true,
        keyboardType: TextInputType.visiblePassword,
        size: .md,
      ),
    );
  }

  Widget _buildBaseUrlField() {
    return Padding(
      padding: AppTheme.edgeInsets.fieldPadding,
      child: FTextField(
        control: .managed(
          controller: _controller.baseUrlController,
          onChange: (v) => _controller.saveBaseUrl(v.text),
        ),
        label: const Text('API Base URL'),
        hint: 'https://api.deepseek.com/v1',
        keyboardType: TextInputType.url,
        size: .md,
      ),
    );
  }

  Widget _buildModelNameField() {
    return Padding(
      padding: AppTheme.edgeInsets.fieldPadding,
      child: FTextField(
        control: .managed(
          controller: _controller.modelNameController,
          onChange: (v) => _controller.saveModelName(v.text),
        ),
        label: const Text('模型名称'),
        hint: 'deepseek-v4-flash',
        size: .md,
      ),
    );
  }

  Widget _buildEmbeddingSelector(FThemeData theme) {
    const backends = EmbeddingBackend.values;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Obx(() {
        final currentBackend = _backendFromString(_controller.embeddingBackend);
        final currentIndex =
            backends.indexOf(currentBackend).clamp(0, backends.length - 1);
        final locked =
            _controller.isRebuildingIndex || _controller.isSwitchingBackend;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IgnorePointer(
              ignoring: locked,
              child: Opacity(
                opacity: locked ? 0.5 : 1.0,
                child: FTabs(
                  control: .lifted(
                    index: currentIndex,
                    onChange: (index) {
                      _controller.changeEmbeddingBackend(backends[index].value);
                    },
                  ),
                  children: [
                    for (final b in backends)
                      FTabEntry(
                        label: Text(b.displayName),
                        child: const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppTheme.spacing.sm),
            Text(
              currentBackend.description,
              style: theme.typography.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSemanticIndexCard(FThemeData theme) {
    return Obx(() {
      final ready = _controller.isEmbeddingReady;
      final rebuilding = _controller.isRebuildingIndex;
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colors.secondary,
          borderRadius: BorderRadius.circular(AppTheme.radius.lg),
          border: Border.all(
            color: theme.colors.border.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: ready
                        ? const Color(0xFF10B981)
                        : theme.colors.mutedForeground,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _controller.activeBackendLabel,
                    style: theme.typography.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '已建语义索引：${_controller.indexedNoteCount} / ${_controller.totalNoteCount} 篇笔记',
              style: theme.typography.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FButton(
                variant: ready ? .primary : .outline,
                size: .sm,
                onPress: ready && !rebuilding && !_controller.isSwitchingBackend
                    ? _controller.rebuildAllEmbeddings
                    : null,
                prefix: rebuilding
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: FCircularProgress(size: .sm),
                      )
                    : const Icon(FLucideIcons.refreshCw, size: 14),
                child: Flexible(
                  child: Text(
                    rebuilding
                        ? (_controller.rebuildProgressText.isEmpty
                            ? '正在后台重建索引...'
                            : _controller.rebuildProgressText)
                        : '一键重建全部笔记语义索引',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAutoTagSwitch(FThemeData theme) {
    return Padding(
      padding: AppTheme.edgeInsets.fieldPadding,
      child: Obx(
        () => FSwitch(
          label: const Text('保存时自动生成标签'),
          description: const Text('调用 LLM API 分析笔记内容并生成标签'),
          value: _controller.autoTag,
          onChange: _controller.toggleAutoTag,
        ),
      ),
    );
  }

  Widget _buildTrashTile(FThemeData theme) {
    return GestureDetector(
      onTap: () async {
        await Get.toNamed(Routes.trash);
        await _controller.refreshIndexStats();
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: AppTheme.edgeInsets.card,
        child: Row(
          children: [
            const Icon(FLucideIcons.trash2),
            SizedBox(width: AppTheme.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('回收站'),
                  Text(
                    '查看或一键恢复 30 天内删除的笔记',
                    style: theme.typography.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              FLucideIcons.chevronRight,
              size: 16,
              color: theme.colors.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportAllTile(FThemeData theme) {
    return Obx(() {
      final exporting = _controller.isExportingAll;
      return GestureDetector(
        onTap: exporting ? null : _controller.exportAllNotes,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: AppTheme.edgeInsets.card,
          child: Row(
            children: [
              const Icon(FLucideIcons.download),
              SizedBox(width: AppTheme.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('导出全部笔记（Markdown 合集）'),
                    Text(
                      '将 ${_controller.totalNoteCount} 篇有效笔记打包为单个 .md 文件分享备份',
                      style: theme.typography.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (exporting)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: FCircularProgress(size: .sm),
                )
              else
                Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildExportRecordsTile(FThemeData theme) {
    return Obx(() {
      final count = _controller.exportRecords.length;
      return GestureDetector(
        onTap: () => _showExportRecordsDialog(context),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: AppTheme.edgeInsets.card,
          child: Row(
            children: [
              const Icon(FLucideIcons.fileClock),
              SizedBox(width: AppTheme.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('导出与备份记录'),
                    Text(
                      count == 0 ? '暂无导出记录' : '已记录 $count 次本地导出备份流水',
                      style: theme.typography.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      );
    });
  }

  void _showExportRecordsDialog(BuildContext context) {
    final records = _controller.exportRecords.toList();
    showFDialog(
      context: context,
      builder: (ctx, style, animation) {
        final theme = ctx.theme;
        return FTheme(
          data: theme,
          child: FDialog(
            style: style,
            animation: animation,
            title: Text('导出与备份记录（${records.length}）'),
            body: records.isEmpty
                ? Text(
                    '暂无记录。分享单篇笔记或导出全库 Markdown 合集时，会自动在此留存流水。',
                    style: theme.typography.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  )
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: records
                            .map((r) => _buildExportRecordRow(theme, r))
                            .toList(),
                      ),
                    ),
                  ),
            actions: [
              if (records.isNotEmpty)
                FButton(
                  variant: .outline,
                  size: .sm,
                  onPress: () {
                    Navigator.of(ctx).pop();
                    _controller.clearExportRecords();
                  },
                  child: const Text('清空记录'),
                ),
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

  Widget _buildExportRecordRow(FThemeData theme, ExportRecord r) {
    final scopeLabel = r.exportScope == 'all' ? '全库备份' : '单篇分享';
    final sizeKb = (r.fileSizeBytes / 1024).toStringAsFixed(1);
    final dt = r.exportedAt;
    final timeStr =
        '${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(AppTheme.radius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$scopeLabel · ${r.noteCount} 篇 · ${sizeKb}KB',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.xs.copyWith(
                    color: theme.colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timeStr,
                style: theme.typography.xs3.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            r.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutTile(FThemeData theme) {
    return GestureDetector(
      onTap: () => openUrlWithConfirm(
        context,
        'https://github.com/Noth3rn/smart_knowledge_base',
      ),
      child: Padding(
        padding: AppTheme.edgeInsets.card,
        child: Row(
          children: [
            const Icon(FLucideIcons.info),
            SizedBox(width: AppTheme.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('SmartKnowledgeBase'),
                  Text(
                    'v1.0.0 — 个人知识管理工具',
                    style: theme.typography.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  EmbeddingBackend _backendFromString(String backend) {
    return switch (backend) {
      'litert' => EmbeddingBackend.litert,
      'api' => EmbeddingBackend.api,
      _ => EmbeddingBackend.auto,
    };
  }
}
