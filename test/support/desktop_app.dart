import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/core/desktop/desktop_shell.dart';
import 'package:password_vault/core/router/app_router.dart';
import 'package:password_vault/core/security/session_manager.dart';
import 'package:password_vault/features/auth/providers/auth_provider.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/providers/password_health_provider.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

import '../features/sync/fake_sync_service.dart';
import 'biometrics.dart';
import 'desktop.dart';
import 'duo.dart';
import 'shot.dart';

/// 电脑版的完整 App：真的路由和密码库（内存里），假的会话、同步和电脑外壳。
class DesktopApp {
  final WidgetTester tester;
  final AppDatabase db;
  final VaultRepository repo;
  final ProviderContainer container;
  final FakeSession session;
  final FakeSyncService sync;
  final FakeDesktopShell shell;

  DesktopApp._(
    this.tester,
    this.db,
    this.repo,
    this.container,
    this.session,
    this.sync,
    this.shell,
  );

  GoRouter get router => container.read(routerProvider);
  String get path => router.state.uri.toString();

  /// 数据库、解密要真的等，所以真时间和假时间一起走
  Future<void> settle() => settleApp(tester);

  Future<void> go(String location) async {
    router.go(location);
    await settle();
  }

  Future<void> press(LogicalKeyboardKey key, {bool meta = false}) async {
    if (meta) await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(key);
    if (meta) await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await settle();
  }

  Future<VaultItemDetail> detail(String id) async =>
      (await tester.runAsync(() => repo.getDetail(id)))!;

  Future<void> close() async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(seconds: 31));
    await tester.runAsync(db.close);
  }
}

Future<void> settleApp(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 80));
  }
}

class FakeSession extends SessionManager {
  FakeSession(this._status, {this.biometric = true});

  VaultStatus _status;
  bool biometric;

  @override
  VaultStatus get status => _status;

  @override
  AppDatabase? get database => null;

  @override
  Uint8List? get fieldKey => _status == VaultStatus.unlocked
      ? Uint8List.fromList(List<int>.filled(32, 4))
      : null;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> lock() async => _status = VaultStatus.locked;

  /// 解锁要等它完成：算密钥要一会儿
  Completer<void>? unlocking;

  @override
  Future<Duration?> unlockWaitRemaining() async => null;

  @override
  Future<bool> unlockWithPassword(String password) async {
    await unlocking?.future;
    _status = VaultStatus.unlocked;
    return true;
  }

  @override
  Future<bool> hasBiometricKey() async => biometric;

  @override
  Future<void> setupMasterPassword(String password) async =>
      _status = VaultStatus.unlocked;
}

class FakeDesktopShell implements DesktopShell {
  @override
  final ValueNotifier<DesktopSettings> settings =
      ValueNotifier(const DesktopSettings());

  final calls = <String>[];

  void _set({
    bool? openAtLogin,
    bool? showInMenuBar,
    String? hotkey,
    bool? closeAfterCopy,
    bool? allowScreenCapture,
  }) {
    final s = settings.value;
    settings.value = DesktopSettings(
      openAtLogin: openAtLogin ?? s.openAtLogin,
      showInMenuBar: showInMenuBar ?? s.showInMenuBar,
      hotkey: hotkey ?? s.hotkey,
      closeAfterCopy: closeAfterCopy ?? s.closeAfterCopy,
      allowScreenCapture: allowScreenCapture ?? s.allowScreenCapture,
    );
  }

  @override
  Future<void> setOpenAtLogin(bool value) async {
    calls.add('openAtLogin $value');
    _set(openAtLogin: value);
  }

  @override
  Future<void> setShowInMenuBar(bool value) async {
    calls.add('showInMenuBar $value');
    _set(showInMenuBar: value);
  }

  /// 假装 ⌥⌘T 被别的 App 占用
  @override
  Future<bool> setHotkey(String value) async {
    calls.add('hotkey $value');
    if (value == 'alt+meta+t') return false;
    _set(hotkey: value);
    return true;
  }

  @override
  Future<void> setCloseAfterCopy(bool value) async {
    calls.add('closeAfterCopy $value');
    _set(closeAfterCopy: value);
  }

  @override
  Future<void> setAllowScreenCapture(bool value) async {
    calls.add('allowScreenCapture $value');
    _set(allowScreenCapture: value);
  }

  @override
  Future<void> showMainWindow() async => calls.add('showMainWindow');
}

final _now = DateTime.now().millisecondsSinceEpoch;

VaultItemModel _item(
  String key,
  String title,
  String subtitle, {
  int? usedMinutesAgo,
  String? category,
  bool favorite = false,
  VaultItemType type = VaultItemType.login,
  bool brand = true,
}) =>
    VaultItemModel(
      id: key,
      type: type,
      title: title,
      subtitle: subtitle,
      iconType: brand ? VaultIconType.preset : VaultIconType.auto,
      iconValue: brand ? key : null,
      categoryId: category,
      isFavorite: favorite,
      createdAt: _now,
      updatedAt: _now,
      lastUsedAt: usedMinutesAgo == null ? null : _now - usedMinutesAgo * 60000,
      useCount: 0,
    );

/// 界面稿里的条目
final desktopDemo = [
  _item('github', 'GitHub', 'linyi@example.com',
      usedMinutesAgo: 0, favorite: true),
  _item('notion', 'Notion', 'linyi@example.com', category: 'work'),
  _item('figma', 'Figma', 'linyi@example.com', category: 'work'),
  _item('cmb', '招商银行', '尾号 6411', category: 'card', type: VaultItemType.card),
  _item('bilibili', '哔哩哔哩', 'linyi_88', category: 'media'),
  _item('spotify', 'Spotify', 'linyi@example.com', category: 'media'),
  _item('wechat', '微信', 'linyi_88', category: 'home'),
  _item('note', '家里的 Wi-Fi', '路由器背面',
      type: VaultItemType.secureNote, brand: false),
  _item('me', '林一', 'linyi@example.com',
      type: VaultItemType.identity, brand: false),
];

const desktopDemoPassword = 'k7#Qm-9TzxR4!vLp';

String _data(VaultItemModel i) => jsonEncode(switch (i.type) {
      VaultItemType.login => const LoginData(
          username: 'linyi@example.com',
          password: desktopDemoPassword,
          urls: ['github.com/login'],
          totp: 'JBSWY3DPEHPK3PXP',
          notes: '工作账号。恢复代码打印了一份，放在书房抽屉里。',
        ).toJson(),
      VaultItemType.card => const CardData(
          cardholderName: 'LIN YI',
          number: '6225880212346411',
          expMonth: '08',
          expYear: '2031',
          cvv: '123',
          brand: '银联',
        ).toJson(),
      VaultItemType.identity => const IdentityData(
          firstName: '一',
          lastName: '林',
          email: 'linyi@example.com',
          phone: '+86 138 0000 0000',
          address: '上海市徐汇区漕溪北路 1 号',
        ).toJson(),
      VaultItemType.secureNote => const SecureNoteData(
          notes: '网络名 LINYI-5G，密码贴在路由器背面。',
        ).toJson(),
    });

/// 剪贴板里现在的文字，[pumpDesktopApp] 之后有效
String? desktopClipboard;

/// [phone] 为真时按手机出，用来核对电脑版带来的手机入口。
Future<DesktopApp> pumpDesktopApp(
  WidgetTester tester, {
  Size window = kDesktopWindow,
  bool phone = false,
  bool dark = false,
  bool rtl = false,
  Locale locale = const Locale('zh'),
  VaultStatus status = VaultStatus.unlocked,
  bool biometric = true,
  List<VaultItemModel>? items,
  FakeSyncService? sync,
  List<Override> overrides = const [],
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final tmp = Directory.systemTemp.createTempSync('desktop_app');
  addTearDown(() => tmp.deleteSync(recursive: true));
  SharedPreferences.setMockInitialValues({
    'backup_local_last_success': _now,
    'auto_backup_directory': tmp.path,
  });
  desktopClipboard = null;
  messenger
    ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          desktopClipboard = (call.arguments as Map)['text'] as String?;
        case 'Clipboard.getData':
          return {'text': desktopClipboard};
      }
      return null;
    })
    ..setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => tmp.path,
    )
    ..setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/package_info'),
      (_) async => <String, dynamic>{
        'appName': 'Keystow',
        'packageName': 'x',
        'version': '1.3.0',
        'buildNumber': '1',
      },
    )
    ..setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/local_auth'),
      (call) async => switch (call.method) {
        'getAvailableBiometrics' => <String>['fingerprint'],
        'isDeviceSupported' || 'deviceSupportsBiometrics' => biometric,
        _ => null,
      },
    );

  if (phone) {
    mockAndroidBiometrics(level: biometric ? 'STRONG' : 'NONE');
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(402, 874) * 3
      ..padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3)
      ..viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    addTearDown(tester.view.reset);
  } else {
    await setDesktopWindow(tester, window);
  }
  final db = AppDatabase(NativeDatabase.memory());
  final repo = VaultRepository(
    db: db,
    fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
  );
  final cats = CategoryRepository(db: db);
  await tester.runAsync(() async {
    for (final (i, (id, name)) in const [
      ('work', '工作'),
      ('home', '家庭'),
      ('card', '银行卡'),
      ('media', '影音'),
    ].indexed) {
      await cats.create(CategoryModel(id: id, name: name, sortOrder: i));
    }
    for (final i in items ?? desktopDemo) {
      await repo.create(i, _data(i), preserveMetadata: true);
    }
  });
  final session = FakeSession(status, biometric: biometric);
  final service = sync ?? FakeSyncService();
  final shell = FakeDesktopShell();
  final container = ProviderContainer(
    overrides: [
      sessionManagerProvider.overrideWithValue(session),
      vaultRepositoryProvider.overrideWithValue(repo),
      categoryRepositoryProvider.overrideWithValue(cats),
      passwordHealthReportProvider.overrideWith(
        (ref) => PasswordHealthReport.empty,
      ),
      desktopShellProvider.overrideWithValue(shell),
      ...service.overrides,
      ...overrides,
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: shotTheme(dark: dark),
        locale: locale,
        localizationsDelegates: shotLocalizations,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: container.read(routerProvider),
        builder: (context, child) => Directionality(
          textDirection:
              shotDirection(rtl ? TextDirection.rtl : TextDirection.ltr),
          child: Builder(builder: (context) => duoBuilder(context, child)),
        ),
      ),
    ),
  );
  final app =
      DesktopApp._(tester, db, repo, container, session, service, shell);
  await app.settle();
  return app;
}
