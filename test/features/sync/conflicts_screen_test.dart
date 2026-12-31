import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/features/sync/domain/sync_models.dart';
import 'package:password_vault/features/sync/presentation/conflict/conflicts_screen.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../../support/desktop.dart';
import '../../support/duo.dart';
import '../../support/shot.dart';
import 'fake_sync_service.dart';
import 'sync_harness.dart';

const _pw = r'Vq7!mZ2p@Lk9xT4c';

void main() {
  setUpAll(loadAppFonts);
  final zh = lookupAppLocalizations(const Locale('zh'));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  FakeSyncService service({int n = 2}) => FakeSyncService(
        state: FakeSync.twoPeers(conflicts: n),
        conflicts: FakeSync.conflicts().take(n).toList(),
      );

  bool showsPassword(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .any((r) => r.text.toPlainText().replaceAll('\n', '') == _pw);

  testWidgets('手机：多个先看列表，处理完一个到下一个，全部处理完返回', (tester) async {
    useDesignScreen(tester);
    final s = service();
    await pumpSync(tester, s, const ConflictsScreen());
    expect(find.text(zh.syncDesktopConflictTitle), findsOneWidget);
    await tester.tap(find.text('GitHub'));
    await settle(tester);
    expect(find.text(zh.syncDesktopConflictSub), findsOneWidget);

    await tester.tap(find.text(zh.syncDesktopConflictUse));
    await settle(tester);
    expect(s.calls, contains('resolveConflict(c1, useOther)'));
    expect(find.text('家里的 Wi-Fi'), findsOneWidget);
    expect(find.text(zh.syncDesktopConflictSub), findsOneWidget);

    await tester.tap(find.text(zh.syncDesktopConflictBoth));
    await settle(tester);
    expect(s.calls, contains('resolveConflict(c2, keepBoth)'));
    expect(find.text('上一页'), findsOneWidget);
    await leaveSync(tester);
  });

  testWidgets('手机：只有一个直接打开；继续用现在的', (tester) async {
    useDesignScreen(tester);
    final s = service(n: 1);
    await pumpSync(tester, s, const ConflictsScreen());
    await tester.tap(find.text(zh.syncDesktopConflictKeepShort));
    await settle(tester);
    expect(s.calls, contains('resolveConflict(c1, keepCurrent)'));
    expect(find.text('上一页'), findsOneWidget);
    await leaveSync(tester);
  });

  testWidgets('多个时，返回先回到列表', (tester) async {
    useDesignScreen(tester);
    await pumpSync(tester, service(), const ConflictsScreen());
    await tester.tap(find.text('GitHub'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(zh.syncDesktopConflictTitle), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('上一页'), findsOneWidget);
    await leaveSync(tester);
  });

  testWidgets('密码默认遮住，点眼睛才显示；换条目后又遮住', (tester) async {
    useDesignScreen(tester);
    await pumpSync(tester, service(n: 1), const ConflictsScreen());
    expect(showsPassword(tester), isFalse);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await settle(tester);
    expect(showsPassword(tester), isTrue);
    await leaveSync(tester);
  });

  testWidgets('选的时候条目又变了：提示、换成新内容，还能再选', (tester) async {
    useDesignScreen(tester);
    final s = service(n: 1);
    await pumpSync(tester, s, const ConflictsScreen());
    final old = s.conflictList.single;
    s.conflictList[0] = ItemConflict(
      id: old.id,
      itemId: old.itemId,
      title: old.title,
      revision: 'r2',
      current: ConflictVersion(
        deviceName: old.current.deviceName,
        isSelf: old.current.isSelf,
        platform: old.current.platform,
        updatedAt: old.current.updatedAt,
        fields: const [ConflictField('username', '刚同步来的')],
      ),
      other: old.other,
    );
    await tester.tap(find.text(zh.syncDesktopConflictUse));
    await settle(tester);
    expect(find.text(zh.syncConflictChanged), findsOneWidget);
    expect(find.text('刚同步来的'), findsOneWidget);
    expect(s.conflictList, hasLength(1));

    await tester.tap(find.text(zh.syncDesktopConflictUse));
    await settle(tester);
    expect(s.conflictList, isEmpty);
    await leaveSync(tester);
  });

  testWidgets('条数没变、内容变了，页面跟着换', (tester) async {
    useDesignScreen(tester);
    final s = service(n: 1);
    await pumpSync(tester, s, const ConflictsScreen());
    s.conflictList[0] = FakeSync.conflicts()[1];
    s.state.value = s.state.value.copyWith(conflictsRevision: 'x');
    await settle(tester);
    expect(find.text('home-5G'), findsOneWidget);
    await leaveSync(tester);
  });

  testWidgets('没处理成时提示，条目还在', (tester) async {
    useDesignScreen(tester);
    final s = service(n: 1)..nextError = null;
    await pumpSync(tester, s, const ConflictsScreen());
    s.nextError = StateError('x');
    await tester.tap(find.text(zh.syncDesktopConflictUse));
    await settle(tester);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(s.conflictList, hasLength(1));
    expect(find.text(zh.syncDesktopConflictSub), findsOneWidget);
    // 能再试
    await tester.tap(find.text(zh.syncDesktopConflictUse));
    await settle(tester);
    expect(s.conflictList, isEmpty);
    await leaveSync(tester);
  });

  testWidgets('没有冲突时说明，点完成返回', (tester) async {
    useDesignScreen(tester);
    await pumpSync(tester, service(n: 0), const ConflictsScreen());
    expect(find.text(zh.syncDesktopConflictDone), findsOneWidget);
    await tester.tap(find.text(zh.commonDone));
    await settle(tester);
    expect(find.text('上一页'), findsOneWidget);
    await leaveSync(tester);
  });

  testDesktop('电脑：左页列表换条目，右页三种选择', (tester) async {
    await setDesktopWindow(tester, kDesktopWindow);
    final s = service();
    await pumpSync(tester, s, const ConflictsScreen());
    expect(find.text('GitHub'), findsNWidgets(2));
    await tester.tap(find.text('家里的 Wi-Fi'));
    await settle(tester);
    expect(find.text('home-5G'), findsWidgets);
    await tester.tap(find.text(zh.syncDesktopConflictKeep));
    await settle(tester);
    expect(s.calls, contains('resolveConflict(c2, keepCurrent)'));
    expect(find.text('GitHub'), findsNWidgets(2));
    await leaveSync(tester);
  });

  // ── 出图 ──

  for (final dark in [false, true]) {
    final tag = dark ? '_深' : '';
    for (final locale in ['zh', 'en', 'ar']) {
      testWidgets('出图 P8 $locale$tag', (tester) async {
        useDesignScreen(tester);
        await pumpSync(tester, service(n: 1), const ConflictsScreen(),
            dark: dark, locale: Locale(locale));
        await tester.tap(find.byIcon(Icons.visibility_outlined));
        await settle(tester);
        await saveShot(tester, 'sync_P8_$locale$tag');
        await leaveSync(tester);
      });
    }
    testWidgets('出图 P8 列表$tag', (tester) async {
      useDesignScreen(tester);
      await pumpSync(tester, service(), const ConflictsScreen(), dark: dark);
      await saveShot(tester, 'sync_P8_列表$tag');
      await leaveSync(tester);
    });
    for (final pose in DuoPose.values) {
      testDuo('出图 P8 Duo ${pose.name}$tag', (tester) async {
        await setDuoPose(tester, pose);
        final many = pose == DuoPose.open || pose == DuoPose.book;
        await pumpSync(
            tester, service(n: many ? 2 : 1), const ConflictsScreen(),
            dark: dark);
        await saveShot(tester, 'sync_P8_duo_${pose.name}$tag');
        await leaveSync(tester);
      });
    }
    for (final size in [kDesktopWindow, kDesktopMinWindow]) {
      testDesktop('出图 D6 ${size.width}$tag', (tester) async {
        await setDesktopWindow(tester, size);
        await pumpSync(tester, service(), const ConflictsScreen(), dark: dark);
        await tester.tap(find.byIcon(Icons.visibility_outlined));
        await settle(tester);
        await saveShot(tester, 'sync_D6_${size.width.toInt()}$tag');
        await leaveSync(tester);
      });
    }
  }
}
