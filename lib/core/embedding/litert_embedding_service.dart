import 'dart:async';

import 'package:flutter_gemma/flutter_gemma.dart';

import '../../shared/utils/text_utils.dart';
import 'embedding_service.dart';
import 'embedding_constants.dart';

/// 设备端 LiteRT 嵌入服务——使用 flutter_gemma + flutter_gemma_embeddings
/// 在本地运行 Gecko/EmbeddingGemma 模型进行文本向量化。
///
/// 通过异步链式互斥锁串行化原生推理与销毁，防止 C++ Interpreter 并发冲突。
class LiteRtEmbeddingService implements EmbeddingService {
  EmbeddingModel? _model;
  bool _initialized = false;
  Future<void> _opChain = Future<void>.value();

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _opChain = _opChain.whenComplete(() async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  @override
  bool get isAvailable => _model != null;

  @override
  bool get isInitialized => _initialized;

  @override
  String get backendName => EmbeddingConstants.backendLiteRt;

  @override
  Future<void> initialize() {
    return _synchronized(() async {
      _initialized = true;

      if (!FlutterGemma.hasActiveEmbedder()) {
        _model = null;
        return;
      }

      try {
        _model = await FlutterGemma.getActiveEmbedder();
      } catch (e) {
        _model = null;
        rethrow;
      }
    });
  }

  /// 在模型下载成功后重新初始化，先安全释放旧模型实例再获取新模型。
  Future<void> reinitialize() {
    return _synchronized(() async {
      final prev = _model;
      _model = null;
      if (prev != null) {
        try {
          await prev.close();
        } catch (_) {}
      }
      if (!FlutterGemma.hasActiveEmbedder()) {
        _initialized = false;
        throw StateError('No active embedding model after download.');
      }
      _model = await FlutterGemma.getActiveEmbedder();
      _initialized = true;
    });
  }

  @override
  Future<List<double>> embed(String text) {
    return _synchronized(() async {
      final model = _model;
      if (model == null) {
        throw StateError(
          'LiteRtEmbeddingService is not available. '
          'Install an embedding model first.',
        );
      }

      // 安全截断过长文本（保护 UTF-16 代理对，避免超出模型上下文窗口）
      final truncated =
          TextUtils.safeTruncateUtf16(text, EmbeddingConstants.maxEmbeddingChars);

      if (truncated.trim().isEmpty) {
        throw ArgumentError('Cannot embed empty text.');
      }

      return model.generateEmbedding(
        truncated,
        taskType: TaskType.retrievalDocument,
      );
    });
  }

  @override
  Future<void> dispose() {
    return _synchronized(() async {
      final model = _model;
      _model = null;
      _initialized = false;
      if (model != null) {
        await model.close();
      }
    });
  }
}
