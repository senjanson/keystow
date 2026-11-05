import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/app.dart';
import 'package:password_vault/core/security/clipboard_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String?> writes;

  setUp(() {
    writes = [];
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        writes.add((call.arguments as Map)['text'] as String?);
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('到期后才清除', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');
    expect(writes, ['secret']);

    await tester.pump(const Duration(seconds: 29));
    expect(writes, ['secret']);

    await tester.pump(const Duration(seconds: 2));
    expect(writes.last, '');
  });

  testWidgets('未到期时回到前台不清除', (tester) async {
    await ClipboardService.copyWithAutoClear('secret');

    await ClipboardService.onAppResumed();
    expect(writes, ['secret']);

    await ClipboardService.clear();
  });

  testWidgets('没有复制过时回到前台不碰剪贴板', (tester) async {
    await ClipboardService.onAppResumed();

    expect(writes, isEmpty);
  });

  testWidgets('切到后台不清除，否则无法粘贴到其他 App', (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pump();

    await ClipboardService.copyWithAutoClear('secret');
    writes.clear();

    Future<void> moveThrough(List<AppLifecycleState> states) async {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
    }

    await moveThrough(const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    expect(writes, isEmpty);

    await moveThrough(const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    expect(writes, isEmpty);

    await ClipboardService.clear();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
