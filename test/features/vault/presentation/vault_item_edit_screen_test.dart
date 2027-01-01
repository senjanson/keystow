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
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'package:password_vault/core/database/app_database.dart';
import 'package:password_vault/features/categories/data/category_repository.dart';
import 'package:password_vault/features/categories/domain/category_model.dart';
import 'package:password_vault/features/categories/providers/category_provider.dart';
import 'package:password_vault/features/vault/data/vault_repository.dart';
import 'package:password_vault/features/vault/domain/vault_item_model.dart';
import 'package:password_vault/features/vault/presentation/vault_item_edit_screen.dart';
import 'package:password_vault/features/vault/presentation/widgets/vault_item_icon.dart';
import 'package:password_vault/features/vault/providers/vault_providers.dart';
import 'package:password_vault/l10n/generated/app_localizations.dart';

/// create、update 卡在 [gate] 上，用来模拟保存途中页面被关闭。
class _GatedRepository extends VaultRepository {
  final Completer<void> gate;

  _GatedRepository({
    required super.db,
    required super.fieldKey,
    required this.gate,
  });

  @override
  Future<VaultItemModel> create(
    VaultItemModel item,
    String plainJson, {
    bool preserveMetadata = false,
  }) async {
    await gate.future;
    return super.create(item, plainJson, preserveMetadata: preserveMetadata);
  }

  @override
  Future<VaultItemModel?> update(
    VaultItemModel item,
    String plainJson, {
    VaultItemDetail? base,
    bool textChanged = false,
  }) async {
    await gate.future;
    return super.update(
      item,
      plainJson,
      base: base,
      textChanged: textChanged,
    );
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  // 测试字体每个字符都是 1em 宽，英文按钮文字会撑破对话框，所以用中文
  const locale = Locale('zh');
  final loc = lookupAppLocalizations(locale);

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
  const pickerChannel = MethodChannel('plugins.flutter.io/image_picker');
  const cropperChannel = MethodChannel('plugins.hunghd.vn/image_cropper');

  late Directory supportDir;
  late String sourceImagePath;
  late int pickCalls;
  late int cropCalls;
  Map<Object?, Object?>? cropArgs;
  Completer<void>? pickGate;

  setUpAll(() async {
    supportDir = await Directory.systemTemp.createTemp('vault_edit_test');
    sourceImagePath = p.join(supportDir.path, 'source.png');
    await File(sourceImagePath).writeAsBytes(
      img.encodePng(img.Image(width: 4, height: 4)),
    );
    messenger.setMockMethodCallHandler(
      pathChannel,
      (_) async => supportDir.path,
    );
    messenger.setMockMethodCallHandler(pickerChannel, (_) async {
      pickCalls++;
      await pickGate?.future;
      return sourceImagePath;
    });
    messenger.setMockMethodCallHandler(cropperChannel, (call) async {
      cropCalls++;
      cropArgs = call.arguments as Map<Object?, Object?>?;
      return sourceImagePath;
    });
  });

  tearDownAll(() async {
    messenger.setMockMethodCallHandler(pathChannel, null);
    messenger.setMockMethodCallHandler(pickerChannel, null);
    messenger.setMockMethodCallHandler(cropperChannel, null);
    await supportDir.delete(recursive: true);
  });

  setUp(() async {
    pickCalls = 0;
    cropCalls = 0;
    pickGate = null;
    final icons = Directory(p.join(supportDir.path, 'custom_icons'));
    if (await icons.exists()) await icons.delete(recursive: true);
    await icons.create(recursive: true);
  });

  Future<Set<String>> iconFiles() async {
    final icons = Directory(p.join(supportDir.path, 'custom_icons'));
    final names = await icons.list().map((e) => p.basename(e.path)).toSet();
    return names;
  }

  Future<void> settle(WidgetTester tester, {int rounds = 10}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  /// 图标文件是真实的磁盘读写，机器忙时固定等一会儿不够。等到符合 [done]，最长 5 秒，
  /// 到时间仍不符合就由后面的断言报错。
  Future<void> waitForIcons(
    WidgetTester tester,
    bool Function(Set<String> names) done,
  ) async {
    for (var i = 0; i < 50; i++) {
      final names = await tester.runAsync(iconFiles);
      if (names != null && done(names)) break;
      await settle(tester, rounds: 5);
    }
    await settle(tester);
  }

  /// 卸载并走完 drift 取消 stream 的定时器，否则测试结束时会报 Timer 未完成。
  Future<void> disposeAll(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<GoRouter> pumpEdit(
    WidgetTester tester,
    AppDatabase db,
    VaultRepository repo, {
    VaultItemDetail? existing,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('home')),
        ),
        GoRoute(
          path: '/edit',
          builder: (_, state) => VaultItemEditScreen(
            existing: state.extra as VaultItemDetail?,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(repo),
          categoryRepositoryProvider.overrideWithValue(
            CategoryRepository(db: db),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
    router.push('/edit', extra: existing);
    await settle(tester);
    return router;
  }

  VaultRepository newRepo(AppDatabase db) => VaultRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
      );

  Finder iconTapTarget() {
    final custom = find.byType(VaultItemIcon);
    return custom.evaluate().isNotEmpty
        ? custom.first
        : find.byIcon(Icons.image_outlined).first;
  }

  /// 打开图标选择器，走一遍“选图 → 裁剪 → 保存”，再点 Done。
  Future<void> uploadIcon(WidgetTester tester) async {
    await tester.tap(iconTapTarget());
    await settle(tester);
    if (find.text(loc.vaultIconSelectButton).evaluate().isEmpty) {
      await tester.tap(find.text(loc.vaultIconTabUpload));
      await settle(tester);
    }
    final before = await tester.runAsync(iconFiles) ?? const <String>{};
    await tester.tap(find.text(loc.vaultIconSelectButton));
    await waitForIcons(tester, (now) => now.difference(before).isNotEmpty);
    // 文件刚创建时还没写完，这时点 Done 不会带上新图标。等转圈变回“选择图片”按钮
    for (var i = 0; i < 50; i++) {
      if (find.text(loc.vaultIconSelectButton).evaluate().isNotEmpty) break;
      await settle(tester, rounds: 5);
    }
    await tester.tap(find.text(loc.commonDone));
    await settle(tester);
  }

  Future<void> enterTitle(WidgetTester tester, String title) async {
    await tester.enterText(find.byType(TextFormField).first, title);
    await tester.pump();
  }

  VaultItemModel model(VaultItemType type) => VaultItemModel(
        id: 'a',
        type: type,
        title: 'old',
        isFavorite: false,
        createdAt: 1,
        updatedAt: 1,
        useCount: 0,
      );

  group('图标文件清理', () {
    testWidgets('放弃表单时删除这次选的图标', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpEdit(tester, db, newRepo(db));

      await uploadIcon(tester);
      await tester.runAsync(() async {
        expect(await iconFiles(), hasLength(1));
      });

      await tester.tap(find.text(loc.vaultEditNavCancel));
      await settle(tester);
      await tester.tap(find.text(loc.vaultEditDiscardConfirm));
      await waitForIcons(tester, (now) => now.isEmpty);

      await tester.runAsync(() async {
        expect(await iconFiles(), isEmpty);
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('裁剪输出 PNG，透明背景才留得住', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpEdit(tester, db, newRepo(db));
      await uploadIcon(tester);
      expect(cropArgs?['compress_format'], 'png');
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('连续换图只保留最后保存的那张', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpEdit(tester, db, newRepo(db));

      await uploadIcon(tester);
      await uploadIcon(tester);
      await enterTitle(tester, 'x');
      await tester.tap(find.text(loc.vaultEditNavSave));
      await settle(tester);

      await tester.runAsync(() async {
        final rows = await db.getAllVaultItems();
        expect(rows.single.iconType, VaultIconType.custom.dbValue);
        expect(await iconFiles(), {rows.single.iconValue});
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('放弃编辑时不动条目原来的图标', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = newRepo(db);
      final original = File(
        p.join(supportDir.path, 'custom_icons', 'original.png'),
      );
      late VaultItemModel created;
      await tester.runAsync(() async {
        await original.writeAsBytes(
          img.encodePng(img.Image(width: 4, height: 4)),
        );
        created = await repo.create(
          model(VaultItemType.login).copyWith(
            iconType: VaultIconType.custom,
            iconValue: 'original.png',
          ),
          '{}',
        );
      });
      await pumpEdit(
        tester,
        db,
        repo,
        existing: VaultItemDetail(
          item: created,
          loginData: const LoginData(),
        ),
      );

      await uploadIcon(tester);
      await tester.tap(find.text(loc.vaultEditNavCancel));
      await settle(tester);
      await tester.tap(find.text(loc.vaultEditDiscardConfirm));
      await settle(tester);

      await tester.runAsync(() async {
        expect(await iconFiles(), {'original.png'});
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('保存途中页面关闭时不删正在写入条目的图标', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final gate = Completer<void>();
      final repo = _GatedRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
        gate: gate,
      );
      final router = await pumpEdit(tester, db, repo);

      await uploadIcon(tester);
      await enterTitle(tester, 'x');
      await tester.tap(find.text(loc.vaultEditNavSave));
      await settle(tester);

      router.pop();
      await settle(tester);
      expect(find.byType(VaultItemEditScreen), findsNothing);

      gate.complete();
      await settle(tester);

      await tester.runAsync(() async {
        final rows = await db.getAllVaultItems();
        expect(await iconFiles(), {rows.single.iconValue});
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('编辑时保存途中页面关闭，新图标保留，旧图标清理', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = newRepo(db);
      final original = File(
        p.join(supportDir.path, 'custom_icons', 'original.png'),
      );
      await tester.runAsync(() async {
        await original.writeAsBytes(
          img.encodePng(img.Image(width: 4, height: 4)),
        );
        await repo.create(
          model(VaultItemType.login).copyWith(
            iconType: VaultIconType.custom,
            iconValue: 'original.png',
          ),
          '{}',
        );
      });
      final blocked = _GatedRepository(
        db: db,
        fieldKey: Uint8List.fromList(List<int>.filled(32, 4)),
        gate: Completer<void>(),
      );
      late VaultItemDetail existing;
      await tester.runAsync(() async {
        existing = (await repo.getDetail('a'))!;
      });
      final router = await pumpEdit(tester, db, blocked, existing: existing);

      await uploadIcon(tester);
      await tester.tap(find.text(loc.vaultEditNavSave));
      await settle(tester);

      router.pop();
      await settle(tester);
      expect(find.byType(VaultItemEditScreen), findsNothing);

      blocked.gate.complete();
      await settle(tester);

      await tester.runAsync(() async {
        final row = (await db.getAllVaultItems()).single;
        expect(row.iconValue, isNot('original.png'));
        expect(await iconFiles(), {row.iconValue});
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('连点选图按钮只打开一次相册', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpEdit(tester, db, newRepo(db));
      pickGate = Completer<void>();

      await tester.tap(iconTapTarget());
      await settle(tester);
      await tester.tap(find.text(loc.vaultIconTabUpload));
      await settle(tester);
      await tester.tap(find.text(loc.vaultIconSelectButton));
      await tester.pump();
      await tester.tap(find.text(loc.vaultIconSelectButton));
      await settle(tester, rounds: 2);

      expect(pickCalls, 1);

      pickGate!.complete();
      await settle(tester);
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });
  });

  testWidgets('电脑上不调用裁剪插件，在自己的裁剪窗里确认后存上图标', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpEdit(tester, db, newRepo(db));

      await tester.tap(iconTapTarget());
      await settle(tester);
      await tester.tap(find.text(loc.vaultIconTabUpload));
      await settle(tester);
      await tester.tap(find.text(loc.vaultIconSelectButton));
      await settle(tester);
      expect(cropCalls, 0);
      expect(find.text(loc.vaultIconCropTitle), findsOneWidget);
      await tester.runAsync(() async => expect(await iconFiles(), isEmpty));

      await tester.tap(find.text(loc.commonDone).last);
      await waitForIcons(tester, (now) => now.isNotEmpty);
      await settle(tester);
      expect(find.text(loc.vaultIconCropTitle), findsNothing);
      await tester.tap(find.text(loc.commonDone));
      await settle(tester);
      expect(find.byType(VaultItemIcon), findsOneWidget);
      await tester.runAsync(() async {
        expect(await iconFiles(), hasLength(1));
      });
      await tester.pump(const Duration(seconds: 2));
      await disposeAll(tester);
      await tester.runAsync(db.close);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('分类很多时选择弹窗不溢出，最后一个也选得到', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      final categories = CategoryRepository(db: db);
      for (var i = 0; i < 20; i++) {
        await categories.create(
          CategoryModel(id: '', name: 'Cat$i', sortOrder: i),
        );
      }
    });
    await pumpEdit(tester, db, newRepo(db));

    final categoryRow = find.text(loc.vaultEditFieldCategory);
    await tester.dragUntilVisible(
      categoryRow,
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    await settle(tester, rounds: 2);
    await tester.tap(categoryRow);
    await settle(tester);
    expect(tester.takeException(), isNull);

    await tester.dragUntilVisible(
      find.text('Cat19'),
      find.byType(ListView).last,
      const Offset(0, -200),
    );
    await tester.pump();
    await tester.tap(find.text('Cat19'));
    await settle(tester);

    expect(find.text('Cat19'), findsOneWidget);
    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('明文显示的密码和 TOTP 密钥不走自动更正和键盘联想', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpEdit(
      tester,
      db,
      newRepo(db),
      existing: VaultItemDetail(
        item: model(VaultItemType.login),
        loginData: const LoginData(password: 'pw-secret', totp: 'JBSWY3DP'),
      ),
    );

    // 密码和 TOTP 密钥各有一个眼睛
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();

    EditableText field(String text) => tester
        .widgetList<EditableText>(find.byType(EditableText))
        .singleWhere((e) => e.controller.text == text);

    for (final text in ['pw-secret', 'JBSWY3DP']) {
      expect(field(text).obscureText, isFalse);
      expect(field(text).autocorrect, isFalse);
      expect(field(text).enableSuggestions, isFalse);
    }
    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('隐藏的自定义字段编辑时展开为明文，粘贴多行不丢换行，离开后重新遮挡', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpEdit(
      tester,
      db,
      newRepo(db),
      existing: VaultItemDetail(
        item: model(VaultItemType.login),
        loginData: const LoginData(
          customFields: [
            CustomField(name: 'codes', value: 'code-old', hidden: true),
          ],
        ),
      ),
    );

    final valueField = find.byWidgetPredicate(
      (w) => w is EditableText && w.controller.text.startsWith('code-'),
    );
    EditableText editable() => tester.widget<EditableText>(valueField);

    await tester.ensureVisible(valueField);
    await tester.pump();
    expect(editable().obscureText, isTrue);

    await tester.tap(valueField);
    await tester.pump();
    expect(editable().obscureText, isFalse);

    await tester.enterText(valueField, 'code-one\ncode-two');
    await tester.pump();
    expect(editable().controller.text, 'code-one\ncode-two');

    // 改回单行后离开输入框，重新遮挡
    await tester.enterText(valueField, 'code-single');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(editable().obscureText, isTrue);

    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('编辑页开着时条目被同步改过，只写用户改的地方', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = newRepo(db);
    late VaultItemDetail opened;
    await tester.runAsync(() async {
      await repo.create(
        model(VaultItemType.login),
        '{"username":"me","password":"old"}',
      );
      opened = (await repo.getDetail('a'))!;
    });
    await pumpEdit(tester, db, repo, existing: opened);
    await tester.runAsync(
      () => repo.update(
        opened.item,
        '{"username":"me","password":"NEW"}',
      ),
    );

    await enterTitle(tester, 'renamed');
    await tester.tap(find.text(loc.vaultEditNavSave));
    await settle(tester);

    await tester.runAsync(() async {
      final after = (await repo.getDetail('a'))!;
      expect(after.item.title, 'renamed');
      expect(after.loginData!.password, 'NEW');
    });
    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('编辑页开着时条目被彻底删除：没改就保存，直接关掉，条目不回来',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = newRepo(db);
    late VaultItemDetail opened;
    await tester.runAsync(() async {
      await repo.create(model(VaultItemType.login), '{"password":"old"}');
      opened = (await repo.getDetail('a'))!;
    });
    await pumpEdit(tester, db, repo, existing: opened);
    await tester.runAsync(() async {
      await repo.delete('a');
      await repo.deletePermanently('a');
    });

    await tester.tap(find.text(loc.vaultEditNavSave));
    await settle(tester);

    expect(find.byType(VaultItemEditScreen), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await tester.runAsync(
      () async => expect(await repo.getDetail('a'), isNull),
    );
    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  for (final (name, type, plain, from, to, key) in [
    (
      '安全备注只加了开头的缩进',
      VaultItemType.secureNote,
      {'notes': '第一行\n'},
      '第一行\n',
      '  第一行\n',
      'notes',
    ),
    (
      '用户名只去掉末尾的空格',
      VaultItemType.login,
      {'username': 'bob ', 'password': 'p'},
      'bob ',
      'bob',
      'username',
    ),
  ]) {
    testWidgets('$name，也要存下来', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = newRepo(db);
      late VaultItemDetail opened;
      await tester.runAsync(() async {
        await repo.create(model(type), jsonEncode(plain));
        opened = (await repo.getDetail('a'))!;
      });
      await pumpEdit(tester, db, repo, existing: opened);
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is EditableText && w.controller.text == from,
        ),
        to,
      );
      await tester.tap(find.text(loc.vaultEditNavSave));
      await settle(tester);
      await tester.runAsync(() async {
        final saved = jsonDecode((await repo.getDetail('a'))!.toEncryptedJson());
        expect((saved as Map)[key], to);
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });
  }

  testWidgets('电脑右页编辑时条目进了废纸篓：没改就保存，不当成刚保存的', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = newRepo(db);
    late VaultItemDetail opened;
    await tester.runAsync(() async {
      await repo.create(model(VaultItemType.login), '{"password":"old"}');
      opened = (await repo.getDetail('a'))!;
      await repo.delete('a');
    });
    final closed = <VaultItemModel?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vaultRepositoryProvider.overrideWithValue(repo),
          categoryRepositoryProvider.overrideWithValue(
            CategoryRepository(db: db),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VaultItemEditScreen(existing: opened, onClose: closed.add),
          ),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text(loc.vaultEditNavSave));
    await settle(tester);

    expect(closed, [null]);
    await tester.runAsync(
      () async => expect((await repo.getDetail('a'))!.item.deletedAt, isNotNull),
    );
    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  for (final (name, fields) in [
    ('内容在自定义字段里', [const CustomField(name: 'key', value: 'v')]),
    ('导入时就是空的', const <CustomField>[]),
  ]) {
    testWidgets('安全备注没有正文、$name：能改标题', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = newRepo(db);
      final original = VaultItemDetail(
        item: model(VaultItemType.secureNote),
        secureNoteData: SecureNoteData(notes: '', customFields: fields),
      );
      await tester.runAsync(
        () => repo.create(original.item, original.toEncryptedJson()),
      );
      await pumpEdit(tester, db, repo, existing: original);

      await enterTitle(tester, 'renamed');
      await tester.tap(find.text(loc.vaultEditNavSave));
      await settle(tester);

      await tester.runAsync(() async {
        expect((await repo.getDetail('a'))!.item.title, 'renamed');
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });
  }

  testWidgets('有正文的安全备注清空后不能保存', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = newRepo(db);
    final original = VaultItemDetail(
      item: model(VaultItemType.secureNote),
      secureNoteData: const SecureNoteData(notes: 'text'),
    );
    await tester.runAsync(
      () => repo.create(original.item, original.toEncryptedJson()),
    );
    await pumpEdit(tester, db, repo, existing: original);

    await tester.enterText(find.widgetWithText(TextFormField, 'text'), ' ');
    await tester.tap(find.text(loc.vaultEditNavSave));
    await settle(tester);

    expect(find.byType(VaultItemEditScreen), findsOneWidget);
    expect(find.text(loc.vaultEditNoteRequired), findsWidgets);
    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  group('编辑保存不丢字段', () {
    Future<void> roundTrip(
      WidgetTester tester,
      VaultItemDetail Function(VaultItemModel) build,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = newRepo(db);
      final original = build(model(VaultItemType.login));
      late VaultItemDetail stored;
      await tester.runAsync(() async {
        await repo.create(original.item, original.toEncryptedJson());
        stored = (await repo.getDetail('a'))!;
      });
      await pumpEdit(tester, db, repo, existing: stored);

      await enterTitle(tester, 'renamed');
      await tester.tap(find.text(loc.vaultEditNavSave));
      await settle(tester);
      expect(find.byType(VaultItemEditScreen), findsNothing);

      await tester.runAsync(() async {
        final after = (await repo.getDetail('a'))!;
        expect(after.item.title, 'renamed');
        expect(
          jsonDecode(after.toEncryptedJson()),
          jsonDecode(original.toEncryptedJson()),
        );
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
    }

    testWidgets('登录', (tester) async {
      await roundTrip(
        tester,
        (m) => VaultItemDetail(
          item: m,
          loginData: const LoginData(
            urls: ['https://a.example', 'https://b.example'],
            username: 'me',
            password: ' keep spaces ',
            totp: 'JBSWY3DPEHPK3PXP',
            notes: 'line1\nline2',
            customFields: [
              CustomField(name: 'pin', value: '1234', hidden: true),
            ],
            passwordHistory: [
              PasswordHistoryEntry(password: 'older', changedAt: 5),
            ],
          ),
        ),
      );
    });

    testWidgets('银行卡', (tester) async {
      await roundTrip(
        tester,
        (m) => VaultItemDetail(
          item: m.copyWith(type: VaultItemType.card),
          cardData: const CardData(
            cardholderName: 'A B',
            number: '4111111111111111',
            brand: 'Visa',
            expMonth: '12',
            expYear: '2030',
            cvv: '123',
            notes: 'n',
            customFields: [CustomField(name: 'PIN', value: '0000')],
          ),
        ),
      );
    });

    testWidgets('身份', (tester) async {
      await roundTrip(
        tester,
        (m) => VaultItemDetail(
          item: m.copyWith(type: VaultItemType.identity),
          identityData: const IdentityData(
            firstName: 'A',
            lastName: 'B',
            email: 'a@b.c',
            phone: '123',
            address: 'addr',
            notes: 'n',
            customFields: [
              CustomField(name: 'ID', value: 'X123', hidden: true),
            ],
          ),
        ),
      );
    });

    testWidgets('安全备注', (tester) async {
      await roundTrip(
        tester,
        (m) => VaultItemDetail(
          item: m.copyWith(type: VaultItemType.secureNote),
          secureNoteData: const SecureNoteData(
            notes: '  keep\nme  ',
            customFields: [CustomField(name: 'k', value: 'v')],
          ),
        ),
      );
    });
  });

  group('密码历史', () {
    Future<LoginData> saveWithPassword(
      WidgetTester tester,
      LoginData original,
      String newPassword,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = newRepo(db);
      late VaultItemDetail stored;
      await tester.runAsync(() async {
        await repo.create(
          model(VaultItemType.login),
          jsonEncode(original.toJson()),
        );
        stored = (await repo.getDetail('a'))!;
      });
      await pumpEdit(tester, db, repo, existing: stored);

      final passwordField = find.byWidgetPredicate(
        (w) => w is TextField && w.controller?.text == original.password,
      );
      await tester.enterText(passwordField, newPassword);
      await tester.pump();
      await tester.tap(find.text(loc.vaultEditNavSave));
      await settle(tester);
      expect(find.byType(VaultItemEditScreen), findsNothing);

      late LoginData after;
      await tester.runAsync(() async {
        after = (await repo.getDetail('a'))!.loginData!;
      });
      await disposeAll(tester);
      await tester.runAsync(db.close);
      return after;
    }

    testWidgets('改了密码时旧密码进历史，最新的在前', (tester) async {
      final after = await saveWithPassword(
        tester,
        const LoginData(
          password: 'old-pass',
          passwordHistory: [
            PasswordHistoryEntry(password: 'oldest', changedAt: 5),
          ],
        ),
        'new-pass',
      );
      expect(after.password, 'new-pass');
      expect(
        after.passwordHistory.map((e) => e.password),
        ['old-pass', 'oldest'],
      );
      expect(after.passwordHistory.first.changedAt, greaterThan(5));
    });

    testWidgets('密码没变时不记历史', (tester) async {
      final after = await saveWithPassword(
        tester,
        const LoginData(password: 'same'),
        'same',
      );
      expect(after.passwordHistory, isEmpty);
    });
  });

  group('未修改时不提示放弃', () {
    Finder field(String text) => find.byWidgetPredicate(
          (w) => w is EditableText && w.controller.text == text,
        );

    Future<void> pumpExisting(WidgetTester tester, AppDatabase db) => pumpEdit(
          tester,
          db,
          newRepo(db),
          existing: VaultItemDetail(
            item: model(VaultItemType.login),
            loginData: const LoginData(urls: ['u1'], username: 'me'),
          ),
        );

    testWidgets('只点进输入框、移动光标，取消时直接关闭', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpExisting(tester, db);

      await tester.tap(field('me'));
      await tester.pump();
      await tester.tap(field('u1'));
      await tester.pump();

      await tester.tap(find.text(loc.vaultEditNavCancel));
      await settle(tester);

      expect(find.text(loc.vaultEditDiscardTitle), findsNothing);
      expect(find.byType(VaultItemEditScreen), findsNothing);
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('图标、分类、类型选回原值，取消时直接关闭', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpEdit(tester, db, newRepo(db));

      await tester.tap(find.text(loc.vaultEditTypeLogin));
      await tester.pump();

      await tester.tap(iconTapTarget());
      await settle(tester);
      await tester.tap(find.text(loc.commonDone));
      await settle(tester);

      final categoryRow = find.text(loc.vaultEditFieldCategory);
      await tester.dragUntilVisible(
        categoryRow,
        find.byType(ListView).first,
        const Offset(0, -200),
      );
      await settle(tester, rounds: 2);
      await tester.tap(categoryRow);
      await settle(tester);
      // 行上的“无”和弹窗里的“无”同名，弹窗在最上面
      await tester.tap(find.text(loc.vaultEditCategoryPickerNone).last);
      await settle(tester);

      await tester.tap(find.text(loc.vaultEditNavCancel));
      await settle(tester);

      expect(find.text(loc.vaultEditDiscardTitle), findsNothing);
      expect(find.byType(VaultItemEditScreen), findsNothing);
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });

    testWidgets('改了内容仍然提示放弃', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpExisting(tester, db);

      await tester.enterText(field('u1'), 'u2');
      await tester.pump();
      await tester.tap(find.text(loc.vaultEditNavCancel));
      await settle(tester);

      expect(find.text(loc.vaultEditDiscardTitle), findsOneWidget);
      // 正文只说明后果，下面不再重复问一遍“放弃未保存的更改？”
      expect(find.text(loc.vaultEditDiscardContent), findsOneWidget);
      expect(find.textContaining('UNSAVED CHANGES'), findsNothing);
      expect(find.textContaining('未保存的更改'), findsNothing);
      await disposeAll(tester);
      await tester.runAsync(db.close);
    });
  });

  group('中文环境下不出现英文副标题和双语标签', () {
    Future<void> expectChineseOnly(
      WidgetTester tester, {
      VaultItemDetail? existing,
    }) async {
      final db = AppDatabase(NativeDatabase.memory());
      await pumpEdit(tester, db, newRepo(db), existing: existing);

      expect(
        find.text(existing == null
            ? loc.vaultEditNavTitleNew
            : loc.vaultEditNavTitleEdit),
        findsOneWidget,
      );
      expect(find.text('NEW ITEM'), findsNothing);
      expect(find.text('EDIT'), findsNothing);
      // 原来的英文字段名、段标题后缀都不再出现
      for (final en in ['TITLE', 'USERNAME', 'PASSWORD', 'CREDENTIALS']) {
        expect(find.text(en), findsNothing, reason: en);
      }
      expect(find.textContaining('· '), findsNothing);
      // 中文标签照常显示
      expect(find.text(loc.vaultEditFieldUsername), findsOneWidget);
      expect(find.text(loc.vaultEditSectionCredentials), findsOneWidget);

      await disposeAll(tester);
      await tester.runAsync(db.close);
    }

    testWidgets('新建', (tester) async {
      await expectChineseOnly(tester);
    });

    testWidgets('编辑', (tester) async {
      await expectChineseOnly(
        tester,
        existing: VaultItemDetail(
          item: model(VaultItemType.login),
          loginData: const LoginData(username: 'me'),
        ),
      );
    });
  });

  testWidgets('多个网址时可以删掉中间一个', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpEdit(
      tester,
      db,
      newRepo(db),
      existing: VaultItemDetail(
        item: model(VaultItemType.login),
        loginData: const LoginData(urls: ['u1', 'u2', 'u3']),
      ),
    );

    await tester.tap(find.byIcon(Icons.remove_rounded).at(1));
    await tester.pump();
    expect(tester.takeException(), isNull);

    final texts = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .map((e) => e.controller.text)
        .toList();
    expect(texts, containsAll(['u1', 'u3']));
    expect(texts, isNot(contains('u2')));
    await disposeAll(tester);
    await tester.runAsync(db.close);
  });

  testWidgets('密码行的显隐和生成按钮有读屏标签，点击区至少 44，点图标旁边也算', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpEdit(tester, db, newRepo(db));

    for (final label in [
      loc.vaultA11yShow,
      loc.vaultA11yGeneratePassword,
      loc.vaultA11yScanQr,
      loc.vaultIconTitle,
    ]) {
      final finder = find.bySemanticsLabel(label);
      expect(finder, findsOneWidget, reason: label);
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(44), reason: label);
      expect(size.height, greaterThanOrEqualTo(44), reason: label);
    }

    // 图标本身是 21
    final eye = find.byIcon(Icons.visibility_outlined);
    final glyph = tester.getRect(
      find.descendant(of: eye, matching: find.byType(RichText)),
    );
    expect(glyph.height, 21);

    // 点图标上方 16 处（图标外面）也能切换显隐
    await tester.tapAt(glyph.center + const Offset(0, -16));
    await tester.pump();
    // 新建时验证码密钥本来就看得见，它的眼睛也是“隐藏”
    expect(find.bySemanticsLabel(loc.vaultA11yShow), findsNothing);
    expect(find.bySemanticsLabel(loc.vaultA11yHide), findsNWidgets(2));
    expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));

    await disposeAll(tester);
    await tester.runAsync(db.close);
  });
}
