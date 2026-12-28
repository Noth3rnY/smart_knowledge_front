import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:smart_knowledge_base/app.dart';
import 'package:smart_knowledge_base/core/database/app_database.dart';
import 'package:smart_knowledge_base/core/embedding/embedding_service.dart';
import 'package:smart_knowledge_base/core/embedding/unavailable_embedding_service.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    Get.testMode = true;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    Get.put<AppDatabase>(db, permanent: true);
    Get.put<EmbeddingService>(UnavailableEmbeddingService(), permanent: true);
  });

  tearDown(() async {
    await db.close();
    Get.reset();
  });

  testWidgets('App renders note list page with ForUI theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    // 验证首页显示标题与空状态引导
    expect(find.text('笔记'), findsOneWidget);
    expect(find.text('还没有笔记'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
