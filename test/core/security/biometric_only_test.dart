import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:password_vault/core/security/biometric_service.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';
import 'package:password_vault/l10n/line_break.dart';

/// B2：生物识别不降级到手机锁屏密码。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('plugins.flutter.io/local_auth');

  late List<MethodCall> calls;
  Object? result;

  setUp(() {
    calls = [];
    result = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (result is PlatformException) throw result as PlatformException;
      return result;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('只允许生物识别', () async {
    expect(await BiometricService.authenticate(reason: 'unlock'), isTrue);

    final call = calls.singleWhere((c) => c.method == 'authenticate');
    final args = call.arguments as Map<Object?, Object?>;
    expect(args['biometricOnly'], isTrue);
    expect(args['localizedReason'], 'unlock');
  });

  test('用户取消或认证失败时返回 false，由调用方回到主密码', () async {
    result = false;
    expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
  });

  test('平台报错（比如没录入生物识别）时返回 false，不抛出', () async {
    result = PlatformException(code: 'NotEnrolled');
    expect(await BiometricService.authenticate(reason: 'unlock'), isFalse);
  });

  test('Windows、Linux 上不提供，也不去问系统', () async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(await BiometricService.isAvailable(), isFalse);
    }
    expect(calls, isEmpty);
  });

  test('交给系统弹窗的文字不带断行控制符', () async {
    for (final code in ['ko', 'ja']) {
      final loc = wrapLineBreak(lookupAppLocalizations(Locale(code)));
      expect(loc.bioPromptTitle, contains(wordJoiner), reason: code);
      BiometricService.localize(loc);
      calls.clear();
      await BiometricService.authenticate(reason: loc.authLockBiometricReason);
      final call = calls.singleWhere((c) => c.method == 'authenticate');
      expect(call.arguments.toString(), isNot(contains(wordJoiner)),
          reason: code);
    }
  });
}
