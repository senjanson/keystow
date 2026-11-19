import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/platform/app_error_handling.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// B5：全局错误兜底。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('installGlobalErrorHandlers', () {
    late void Function(FlutterErrorDetails)? savedOnError;
    late ErrorWidgetBuilder savedBuilder;
    late bool Function(Object, StackTrace)? savedPlatformOnError;

    setUp(() {
      savedOnError = FlutterError.onError;
      savedBuilder = ErrorWidget.builder;
      savedPlatformOnError = PlatformDispatcher.instance.onError;
    });

    tearDown(() {
      FlutterError.onError = savedOnError;
      ErrorWidget.builder = savedBuilder;
      PlatformDispatcher.instance.onError = savedPlatformOnError;
    });

    test('release：界面出错用友好提示替换默认 ErrorWidget，原来的处理不再收到', () {
      var forwarded = 0;
      FlutterError.onError = (_) => forwarded++;

      installGlobalErrorHandlers(release: true);

      final widget = ErrorWidget.builder(
        FlutterErrorDetails(exception: StateError('raw secret detail')),
      );
      expect(widget, isA<FriendlyErrorWidget>());

      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('boom')),
      );
      expect(forwarded, 0);
    });

    test('debug：保留默认 ErrorWidget，框架错误照常交给原来的处理', () {
      var forwarded = 0;
      FlutterError.onError = (_) => forwarded++;
      final before = ErrorWidget.builder;

      installGlobalErrorHandlers(release: false);

      expect(ErrorWidget.builder, same(before));
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('boom')),
      );
      expect(forwarded, 1);
    });

    test('未捕获的异步异常记日志后算已处理，不让 App 崩溃', () {
      installGlobalErrorHandlers(release: true);

      final handled = PlatformDispatcher.instance.onError!(
        StateError('async boom'),
        StackTrace.current,
      );
      expect(handled, isTrue);
    });
  });

  testWidgets('友好提示显示本地化文案，不显示异常内容', (tester) async {
    final loc = lookupAppLocalizations(const Locale('zh'));
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: FriendlyErrorWidget()),
      ),
    );

    expect(find.text(loc.appErrorTitle), findsOneWidget);
    expect(find.text(loc.appErrorBody), findsOneWidget);
  });

  testWidgets('在 MaterialApp 之外（没有本地化和文字方向）也能显示', (tester) async {
    await tester.pumpWidget(const FriendlyErrorWidget());

    expect(tester.takeException(), isNull);
    expect(find.byType(Text), findsNWidgets(2));
  });

  testWidgets('很小的空间里也不溢出', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(width: 60, height: 20, child: FriendlyErrorWidget()),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
