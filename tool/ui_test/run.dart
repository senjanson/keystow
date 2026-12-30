// 桌面版界面自动测试：启动真正的应用，用系统的鼠标和键盘从建库点到改主密码，
// 每一步截图。只在 Linux（X11）和 Windows 上能跑。
//
//   flutter build linux --debug -t tool/ui_test/app_main.dart
//   dart tool/ui_test/run.dart <程序路径> <截图目录> [deep]
//
// 加 deep 跑 deep.dart 里的另一套：中文路径、双开、强杀、损坏、冲突、高分屏等。
//
// 会占用鼠标、键盘和剪贴板，要在没有密码库的机器上跑（平时在 GitHub Actions 上跑）。
// 已经有密码库时第一步就会失败，不会动它。
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'input.dart';
import 'ui.dart';

part 'deep.dart';
part 'last.dart';

const _totpKey = 'JBSWY3DPEHPK3PXP';
const _github = 'gh-S3cret#Pass';
const _githubNew = 'gh-N3w!Pass=77';
const _card = '4111111111111111';
const _onlyInFile = 'octocat@example.com';

late Ui ui;
late final Map<String, dynamic> _en;
late final Directory _files;

/// 主密码，改过之后跟着变
var _master = 'Ui-Test-Master-1!';
const _masterNew = 'Ui-Test-Master-2!';

/// 各语言放不下的文字，只列出来，不算失败
final _cut = <String>[];

/// 英文界面上的文案
String t(String key, [Map<String, Object> args = const {}]) =>
    _phrase(_en, key, args);

String _phrase(Map<String, dynamic> arb, String key,
    [Map<String, Object> args = const {}]) {
  var s = (arb[key] as String)
      .replaceAll(RegExp('[\u200b-\u200f\u2060\u00ad\ufeff]'), '');
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

Map<String, dynamic> _arb(String name) => jsonDecode(
      File('lib/l10n/app_$name.arb').readAsStringSync(),
    ) as Map<String, dynamic>;

void check(bool ok, String otherwise) {
  if (!ok) throw Failure(otherwise);
}

final _steps = <(String, Future<void> Function())>[
  ('首次启动', _firstRun),
  ('创建密码库', _createVault),
  ('自动锁定改成15分钟', () => _setAutoLock('settingsTimeout15m')),
  ('新建分类', _createCategory),
  ('新增登录', _addLogin),
  ('动态码', _totp),
  ('新增银行卡', _addCard),
  ('新增身份', _addIdentity),
  ('新增笔记', _addNote),
  ('编辑和收藏', _edit),
  ('未保存时离开会先问', _unsaved),
  ('搜索和分类', _search),
  ('复制密码30秒后清空', _copyPassword),
  ('右键菜单', _contextMenu),
  ('删除、恢复、彻底删除', _trash),
  ('密码生成器', _generator),
  ('设备页', _devices),
  ('锁定和解锁', _lockUnlock),
  ('系统锁屏、睡眠时锁定', _systemLock),
  ('退出后重开', _restart),
  ('密码库文件已加密', _encrypted),
  ('导出加密备份', _exportBackup),
  ('导出CSV和JSON', _exportPlain),
  ('导入CSV', _importCsv),
  ('从备份恢复', _restoreBackup),
  ('更换备份文件夹并备份', _backupFolder),
  ('修改主密码', _changeMaster),
  ('窗口大小', _windowSizes),
  ('滚轮', _wheel),
  ('深色', _dark),
  ('14种语言', _languages),
  ('发现、配对、同步另一台电脑', _pairComputer),
  ('没操作自动锁定', _autoLock),
];

Future<void> main(List<String> args) async {
  final out = Directory(args[1])..createSync(recursive: true);
  final suite = args.elementAtOrNull(2);
  final deep = suite == 'deep';
  _files = Directory(
    '${Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME']}'
    '${Platform.pathSeparator}${deep ? '测试 文件 ü' : 'keystow_ui_test'}',
  )..createSync();
  if (deep) _master = _masterDeep;
  final steps = switch (suite) {
    'deep' => _deepSteps,
    'last' => _lastSteps,
    'objects' => _objectSteps,
    _ => _steps,
  };
  _en = _arb('en');
  ui = Ui(File(args[0]).absolute.path, out, await Input.open());

  final report = StringBuffer(
    '## 界面自动测试：${Platform.isWindows ? 'Windows' : 'Linux'}\n\n'
    '| 步骤 | 结果 | 用时 | 说明 |\n|---|---|---|---|\n',
  );
  var failed = 0;
  for (final (i, (name, body)) in steps.indexed) {
    ui.step = '${'${i + 1}'.padLeft(2, '0')}$name';
    final watch = Stopwatch()..start();
    final problems = <String>[];
    try {
      await body().timeout(const Duration(minutes: 10));
    } catch (e, st) {
      problems.add('$e');
      if (e is! Failure) stdout.writeln(st);
      await _tryShot('失败');
      if (ui.running) {
        try {
          stdout.writeln('  看得到的文字：${await ui.texts()}');
        } catch (_) {}
      }
    }
    try {
      problems.addAll((await ui.drainErrors()).map((e) => '应用报错：$e'));
    } catch (_) {}
    final ok = problems.isEmpty;
    if (!ok) failed++;
    final note = problems.join('；').replaceAll('\n', ' ').replaceAll('|', '/');
    final seconds = watch.elapsed.inSeconds;
    stdout.writeln('${ok ? '通过' : '不通过'}  ${ui.step}  $seconds 秒  $note');
    report.writeln('| ${ui.step} | ${ok ? '通过' : '**不通过**'} '
        '| $seconds 秒 | ${note.length > 600 ? '${note.substring(0, 600)}…' : note} |');
    // 前两步是后面所有步骤的前提
    if (!ok && i < 2) break;
    if (!ok) await _recover();
  }
  if (_cut.isNotEmpty) {
    report.writeln('\n放不下、末尾变成省略号的文字（800×600 窗口）：\n');
    _cut.map((e) => '- $e').forEach(report.writeln);
  }
  if (ui.notes.isNotEmpty) {
    report.writeln('\n注意：\n');
    ui.notes.map((e) => '- $e').forEach(report.writeln);
  }
  report.writeln('\n共 ${steps.length} 步，不通过 $failed 步。');
  File('${out.path}/report.md').writeAsStringSync('$report');
  await ui.kill();
  exit(failed == 0 ? 0 : 1);
}

Future<void> _tryShot(String name) async {
  try {
    await ui.shot(name);
  } catch (e) {
    stdout.writeln('截图失败：$e');
  }
}

/// 一步失败后回到解锁的密码库首页，让后面的步骤照常测
Future<void> _recover() async {
  try {
    if (!ui.running) await ui.launch();
    if (await ui.input.dialogOpen()) await ui.key('Escape');
    await ui.input.focus();
    for (var i = 0; i < 4; i++) {
      await ui.key('Escape');
      if ((await ui.visible({'icon': 'back'})).isNotEmpty) {
        await ui.tap({'icon': 'back'});
      }
      final discard = text(t('vaultEditDiscardConfirm'));
      if ((await ui.visible(discard)).isNotEmpty) await ui.tap(discard);
    }
    if (await _locked()) await _unlock();
    await _go(1);
    await ui.drainErrors();
  } catch (e) {
    stdout.writeln('没能回到首页：$e');
  }
}

// ── 常用动作 ──

Future<void> _go(int page) => ui.key('ctrl+$page');

Future<bool> _locked() async =>
    (await ui.visible(text(t('authLockUnlockButton')))).isNotEmpty ||
    (await ui.find({'type': 'LockScreen'})).isNotEmpty;

Future<void> _enterPassword(String password) async {
  await ui.fill({'type': 'EditableText'}, password);
  await ui.key('Return');
}

Future<void> _unlock() async {
  await ui.see({'type': 'EditableText'});
  await _enterPassword(_master);
  await _waitVault();
}

Future<void> _waitVault() =>
    ui.see({'type': 'VaultListScreen'}, seconds: 90).then((_) {});

/// 打开设置里的一组，例如“安全”
Future<void> _settings(String group) async {
  await _go(1);
  await _go(4);
  await ui.tap(text(t(group)));
}

/// 列表里的一条
Future<void> _open(String title) async {
  await _go(1);
  // 条目多的时候只有看得见的那些在列表里，先搜出来
  final search = (await ui.find(text(title))).isEmpty;
  if (search) {
    await ui.key('ctrl+f');
    await ui.fill({'type': 'EditableText'}, title);
  }
  await ui.tap(text(title));
  if (search) await ui.key('Escape');
}

Future<bool> _shows(String s) async =>
    (await ui.texts()).any((e) => e.contains(s));

Future<void> _newItem(String? type, String title) async {
  await _go(1);
  await ui.key('ctrl+n');
  if (type != null) {
    await ui.tap({'text': t(type), 'within': 'KeySegmented'});
    await ui.fill({'type': 'EditableText', 'within': '_TitleField'}, title);
    return;
  }
  // 不点标题框：新建时光标应该已经在里面
  await ui.pause(500);
  await ui.input.type(title);
  await ui.typed(title);
}

Future<void> _save(String title) async {
  await ui.shot('填好');
  await ui.key('ctrl+s');
  await ui.gone({'type': 'VaultItemEditScreen'});
  await ui.see(text(title));
  await ui.pause(500);
  await ui.shot('保存后');
  // 右页要是刚保存的这条，跳到别的条目的话 Ctrl+C 会复制错密码
  await ui.see({'text': title, 'within': 'VaultItemPane'}, seconds: 2);
}

Future<void> _setAutoLock(String option) async {
  await _settings('settingsSectionSecurity');
  await ui.tap(text(t('settingsAutoLock')));
  await ui.shot('选项');
  await ui.tap(text(t(option)));
  await ui.see(text(t(option)));
}

String _path(String name) => '${_files.path}${Platform.pathSeparator}$name';

// ── 步骤 ──

Future<void> _firstRun() async {
  await ui.launch();
  await ui.see(text(t('desktopEntryNew')));
  final info = await ui.ask('info');
  stdout.writeln('  窗口内容区：${info['width']}×${info['height']}');
  check(
    (info['width'] as num) > 1000 && (info['height'] as num) > 650,
    '默认窗口不对：${info['width']}×${info['height']}',
  );
  await ui.shot('首屏');
}

Future<void> _createVault() async {
  await ui.tap(text(t('desktopEntryNew')));
  final password = field(t('authSetupMasterPasswordLabel'));
  final confirm = field(t('authSetupConfirmPasswordLabel'));
  await ui.fill(password, _master);
  await ui.fill(confirm, 'something-else');
  await ui.tap(text(t('authSetupCreateButton')));
  await ui.see(text(t('authSetupPasswordMismatch')));
  await ui.shot('两次不一致');
  await ui.fill(confirm, _master);
  await ui.tap(text(t('authSetupCreateButton')));
  await _waitVault();
  await ui.see(text(t('vaultListEmptyTitle')));
  await ui.shot('空密码库');
}

Future<void> _createCategory() async {
  await _go(1);
  await ui.tap(label(t('vaultDetailMoreTooltip')));
  await ui.tap(text(t('vaultListOverflowCategories')));
  await ui.tap(text(t('catEmptyAddFirst')));
  await ui.fill(field(t('catFieldNameLabel')), 'Work');
  await ui.shot('填好');
  await ui.tap(text(t('commonSave')));
  await ui.see(text('Work'));
  await ui.shot('分类列表');
  await ui.tap(label(t('vaultA11yBack')));
}

Future<void> _addLogin() async {
  await _newItem(null, 'GitHub');
  await ui.fill(field(t('vaultEditFieldUsername')), _onlyInFile);
  await ui.fill(field(t('vaultEditLabelUrl')), 'https://github.com/login');
  await ui.fill(field(t('vaultEditFieldPassword')), _github);
  await ui.fill(field(t('vaultEditLabelTotp')), _totpKey);
  await ui.tap({'type': '_CategoryBox'});
  await ui.shot('选分类');
  await ui.tap({'text': 'Work', 'within': 'PopupMenuItem'});
  await ui.fill(field(t('vaultEditSectionNotes')), 'Recovery codes: drawer');
  await _save('GitHub');
  await ui.see(text(_onlyInFile));
  check(!await _shows(_github), '密码直接显示成了明文');
}

/// 自己按 RFC 6238 算一遍，不用应用里的那套
Future<String> _expectedCode(int counter) async {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  final bits = [
    for (final c in _totpKey.split(''))
      alphabet.indexOf(c).toRadixString(2).padLeft(5, '0'),
  ].join();
  final key = [
    for (var i = 0; i + 8 <= bits.length; i += 8)
      int.parse(bits.substring(i, i + 8), radix: 2),
  ];
  final message = ByteData(8)..setUint64(0, counter);
  final mac = await Hmac.sha1().calculateMac(
    message.buffer.asUint8List(),
    secretKey: SecretKey(key),
  );
  final offset = mac.bytes.last & 0xf;
  final value =
      ByteData.sublistView(Uint8List.fromList(mac.bytes)).getUint32(offset) &
          0x7fffffff;
  return '${value % 1000000}'.padLeft(6, '0');
}

Future<void> _totp() async {
  await _open('GitHub');
  final now = DateTime.now().millisecondsSinceEpoch ~/ 30000;
  final expected = [
    for (final step in [now, now + 1]) await _expectedCode(step),
  ];
  String shown(String code) => '${code.substring(0, 3)} ${code.substring(3)}';
  final all = await ui.texts();
  final code = expected.where((c) => all.any((s) => s == shown(c))).firstOrNull;
  if (code == null) {
    throw Failure('页面上没有正确的动态码 ${expected.first}');
  }
  await ui.tap(text(shown(code)));
  await ui.clipboardIs(
    '动态码',
    (s) => expected.contains(s),
  );
  await ui.shot('动态码');
}

Future<void> _addCard() async {
  await _newItem('vaultEditTypeCard', 'Test Visa');
  await ui.fill(field(t('vaultEditFieldCardholder')), 'TEST USER');
  await ui.fill(field(t('vaultEditFieldCardBrand')), 'Visa');
  // 卡号边打边加空格，每键 12 毫秒会丢字；按打字很快的人算
  await ui.fill(field(t('vaultEditFieldCardNumber')), _card, delay: 50);
  await ui.fill(field(t('vaultEditFieldExpMonth')), '08');
  await ui.fill(field(t('vaultEditFieldExpYear')), '2031');
  await ui.fill(field(t('vaultEditLabelCvv')), '123');
  await _save('Test Visa');
}

Future<void> _addIdentity() async {
  await _newItem('vaultEditTypeIdentity', 'Me');
  await ui.fill(field(t('vaultEditFieldFirstName')), 'Test');
  await ui.fill(field(t('vaultEditFieldLastName')), 'User');
  await ui.fill(field(t('vaultEditFieldEmail')), 'user@example.com');
  await ui.fill(field(t('vaultEditFieldPhone')), '+1 555 0100');
  await ui.fill(field(t('vaultEditSectionAddress')), '1 Example Street');
  await _save('Me');
}

Future<void> _addNote() async {
  await _newItem('vaultEditTypeNote', 'Wi-Fi');
  // 空笔记不能保存
  await ui.key('ctrl+s');
  await ui.see(text(t('vaultEditNoteRequired')));
  await ui.fill(field(t('vaultEditSectionNoteContent')), 'Behind the router');
  await _save('Wi-Fi');
  check(!await _shows(t('vaultEditNoteRequired')), '存成以后还提示没填内容');
}

Future<void> _edit() async {
  await _open('GitHub');
  await ui.tap(text(t('commonEdit')));
  await ui.fill(field(t('vaultEditFieldPassword')), _githubNew);
  await ui.tap({'toggle': t('vaultEditFieldFavorite')});
  await _save('GitHub');
  await ui.see(text(t('vaultListFilterFavorites')));
  await ui.key('ctrl+c');
  await ui.clipboardIs('新密码', (s) => s == _githubNew);
}

Future<void> _unsaved() async {
  await _open('Test Visa');
  await ui.tap(text(t('commonEdit')));
  await ui.fill(field(t('vaultEditFieldCardholder')), 'SOMEONE ELSE');
  await _go(2);
  await ui.see(text(t('vaultEditDiscardTitle')));
  await ui.shot('询问');
  await ui.tap(text(t('vaultEditDiscardKeepEditing')));
  await ui.see(field(t('vaultEditFieldCardholder')));
  await _go(2);
  await ui.tap(text(t('vaultEditDiscardConfirm')));
  await ui.see(text(t('genTitle')));
  await _open('Test Visa');
  await ui.see(text('TEST USER'));
}

Future<void> _search() async {
  await _go(1);
  await ui.key('ctrl+f');
  await ui.pause(400);
  await ui.input.type('octo');
  await ui.typed('octo');
  await ui.gone(text('Wi-Fi'));
  await ui.see(text('GitHub'));
  await ui.shot('搜索 octo');
  await ui.key('Escape');
  await ui.see(text('Wi-Fi'));

  await ui.tap({'text': 'Work', 'within': '_FilterTab'});
  await ui.gone(text('Wi-Fi'));
  await ui.see(text('GitHub'));
  await ui.shot('分类 Work');
  await ui.tap({'text': t('vaultListFilterFavorites'), 'within': '_FilterTab'});
  await ui.gone(text('Wi-Fi'));
  await ui.tap({'text': t('vaultListFilterAll'), 'within': '_FilterTab'});
  await ui.see(text('Wi-Fi'));

  // 上下键换条目
  await ui.tap(text('GitHub'));
  final before = await ui.texts();
  await ui.key('Down');
  await ui.pause(500);
  final after = await ui.texts();
  check('$before' != '$after', '按向下键没有换条目');
}

Future<void> _copyPassword() async {
  await _open('GitHub');
  await ui.key('ctrl+c');
  await ui.clipboardIs('密码', (s) => s == _githubNew);
  // 系统和剪贴板工具靠这个标记知道是密码，不放进历史
  final marks = await ui.input.clipboardFormats();
  check(
    marks.contains(Platform.isWindows
        ? 'CanIncludeInClipboardHistory'
        : 'x-kde-passwordManagerHint'),
    '剪贴板里的密码没有标记，会进剪贴板历史：$marks',
  );
  await ui.shot('已复制');
  await ui.pause(20000);
  check(await ui.input.clipboard() == _githubNew, '不到 30 秒就清空了');
  await ui.clipboardIs('空的', (s) => s.isEmpty, seconds: 18);
}

Future<void> _contextMenu() async {
  await _go(1);
  await ui.tap(text('Test Visa'), right: true);
  await ui.shot('菜单');
  await ui.tap(text(t('vaultListQuickCopyCopyCardNumber')));
  await ui.clipboardIs('卡号', (s) => s.replaceAll(' ', '') == _card);
}

Future<void> _deleteNote() async {
  await _go(1);
  await ui.tap(text('Wi-Fi'), right: true);
  await ui.tap({'text': t('commonDelete'), 'within': 'PopupMenuItem'});
  await ui.shot('确认删除');
  await ui.tap({
    'text': t('vaultListTrashConfirm'),
    'within': 'GlassDialogAction',
  });
  await ui.gone(text('Wi-Fi'));
}

Future<void> _openTrash() async {
  await ui.tap(label(t('vaultDetailMoreTooltip')));
  await ui.tap(text(t('vaultListOverflowTrash')));
  await ui.see(text('Wi-Fi'));
}

Future<void> _trash() async {
  await _deleteNote();
  await _openTrash();
  await ui.shot('废纸篓');
  await ui.tap(label(t('vaultTrashMenuTooltip')));
  await ui.tap(text(t('vaultTrashMenuRestore')));
  await ui.see(text(t('vaultTrashEmptyTitle')));
  await _open('Wi-Fi');
  await ui.see(text('Behind the router'));

  await _deleteNote();
  await _openTrash();
  await ui.tap(label(t('vaultTrashMenuTooltip')));
  await ui.tap(text(t('vaultTrashMenuDelete')));
  await ui.shot('确认彻底删除');
  await ui.tap({'text': t('commonDelete'), 'within': 'GlassDialogAction'});
  await ui.see(text(t('vaultTrashEmptyTitle')));
  await _go(1);
  check((await ui.find(text('Wi-Fi'))).isEmpty, '彻底删除后还在列表里');
}

Future<void> _generator() async {
  await _go(2);
  await ui.see(text(t('genTitle')));
  await ui.shot('随机');
  await ui.key('ctrl+c');
  var first = '';
  await ui.clipboardIs('生成的密码', (s) {
    first = s;
    return s.length >= 8 && s != _githubNew;
  });
  await ui.key('ctrl+r');
  await ui.pause(400);
  await ui.key('ctrl+c');
  await ui.clipboardIs('另一个密码', (s) => s.isNotEmpty && s != first);

  // 长度拖到最右边
  final slider = await ui.see({'type': 'Slider'});
  final (x, y, w) = (
    (slider['x'] as num).round(),
    (slider['y'] as num).round(),
    (slider['w'] as num).round(),
  );
  await ui.input.drag(x, y, x + w ~/ 2 - 4, y);
  await ui.pause(400);
  await ui.key('ctrl+c');
  await ui.clipboardIs('更长的密码', (s) => s.length > first.length);
  await ui.shot('最长');

  await ui.tap(text(t('genModePassphrase')));
  await ui.shot('助记词');
  await ui.tap(text(t('genModePin')));
  await ui.key('ctrl+c');
  await ui.clipboardIs('数字 PIN', RegExp(r'^\d{4,}$').hasMatch);
  await ui.shot('PIN');
  await ui.tap(text(t('genModeRandom')));
}

Future<void> _devices() async {
  await _go(3);
  await ui.see({'type': 'DevicesScreen'});
  // 有这个按钮说明同步服务起来了，配对二维码已经显示
  await ui.see(text(t('syncDesktopNewCode')));
  check(!await _shows(t('syncProblemUnavailable')), '局域网发现用不了');
  await ui.pause(1000);
  await ui.shot('设备');
}

Future<void> _lockUnlock() async {
  await _open('GitHub');
  await ui.key('ctrl+c');
  await ui.clipboardIs('密码', (s) => s == _githubNew);
  await ui.key('ctrl+l');
  await ui.see({'type': 'LockScreen'});
  await ui.clipboardIs('空的（锁定时清空）', (s) => s.isEmpty);
  check(!await _shows('GitHub'), '锁屏上还看得到条目');
  await _enterPassword('wrong-password');
  await ui.see(text(t('authLockWrongPassword')), seconds: 60);
  await ui.shot('密码错误');
  await _unlock();
  await ui.see(text('GitHub'));
}

/// 自动锁定设的是 15 分钟，系统一锁屏、一睡眠也要马上锁
Future<void> _systemLock() async {
  // 睡眠的信号没法假装，至少确认监听接上了
  final log = utf8.decode(
    File('${ui.out.path}/${ui.log}').readAsBytesSync(),
    allowMalformed: true,
  );
  check(!log.contains('Cannot watch'), '没接上系统的锁屏、睡眠通知，见 ${ui.log}');
  for (final event in ui.input.systemEvents) {
    await _open('GitHub');
    await ui.key('ctrl+c');
    await ui.until(
      '“已复制”出现',
      () async => (await ui.find({'type': 'SnackBar'})).isNotEmpty,
      seconds: 3,
    );
    await ui.input.systemEvent(event, begin: true);
    await ui.see({'type': 'LockScreen'}, seconds: 5);
    check((await ui.find({'type': 'SnackBar'})).isEmpty, '“已复制”留到了锁屏上');
    check(!await _shows('GitHub'), '锁屏上还看得到条目');
    await ui.shot(event);
    await ui.input.systemEvent(event, begin: false);
    await _unlock();
  }
}

Future<void> _restart() async {
  // 有没保存的内容时，关窗口先问
  await _open('Test Visa');
  await ui.tap(text(t('commonEdit')));
  await ui.fill(field(t('vaultEditFieldCardholder')), 'SOMEONE ELSE');
  await ui.key('alt+F4');
  await ui.see(text(t('vaultEditDiscardTitle')));
  await ui.shot('关窗口时询问');
  await ui.tap(text(t('vaultEditDiscardKeepEditing')));
  await ui.see(field(t('vaultEditFieldCardholder')));
  await ui.key('alt+F4');
  await ui.tap(text(t('vaultEditDiscardConfirm')));
  await ui.exited();

  await ui.launch();
  await _unlock();
  await _open('Test Visa');
  await ui.see(text('TEST USER'));
  await ui.quit();
  await ui.launch();
  await ui.see({'type': 'LockScreen'});
  check(!await _shows('GitHub'), '没解锁就看得到条目');
  await ui.shot('重开后');
  await _unlock();
  await ui.see(text('GitHub'));
  await ui.see(text('Test Visa'));
}

Directory get _dataDir => Directory(
      Platform.isWindows
          ? '${Platform.environment['APPDATA']}\\com.asen\\Keystow'
          : '${Platform.environment['XDG_DATA_HOME'] ?? '${Platform.environment['HOME']}/.local/share'}'
              '/com.asen.password',
    );

Future<void> _encrypted() async {
  final files = _dataDir.listSync(recursive: true).whereType<File>().toList();
  stdout.writeln('  数据目录：${files.map((f) => f.uri.pathSegments.last)}');
  final db = files.where((f) => f.path.endsWith('vault.db')).firstOrNull;
  check(db != null, '没找到 vault.db');
  for (final f in files) {
    final Uint8List bytes;
    try {
      bytes = f.readAsBytesSync();
    } on FileSystemException {
      continue; // Windows 上锁着的文件读不了
    }
    final content = latin1.decode(bytes);
    check(!content.startsWith('SQLite format 3'), '${f.path} 没有加密');
    for (final secret in [_onlyInFile, _githubNew, _github, _card, _master]) {
      check(!content.contains(secret), '${f.path} 里能搜到明文');
    }
  }
}

Future<void> _transfer() async {
  await _settings('settingsSectionData');
  // 左栏的说明文字也叫这个名字
  await ui.tap({
    'text': t('settingsDataTransfer'),
    'within': 'SettingsRow',
  });
  await ui.see(text(t('settingsExportEncryptedBackup')));
}

Future<File> _exported(String path) async {
  final file = File(path);
  await ui.until(
    '导出的文件 $path',
    () async => file.existsSync() && file.lengthSync() > 0,
    seconds: 30,
  );
  return file;
}

Future<void> _exportBackup() async {
  await _transfer();
  await ui.shot('导入与导出');
  await ui.tap(text(t('settingsExportEncryptedBackup')));
  await ui.tap(text(t('settingsExportBackupContinue')));
  await ui.choose(_path('backup.pvbak'), save: true);
  final file = await _exported(_path('backup.pvbak'));
  await ui.see(text(t('settingsBackupSuccess')));
  await ui.shot('导出后');
  final content = latin1.decode(file.readAsBytesSync());
  check(!content.contains(_onlyInFile), '加密备份里能搜到明文');
}

Future<void> _exportPlain() async {
  for (final (item, name) in [
    ('settingsExportCsv', 'export.csv'),
    ('settingsExportJson', 'export.json'),
  ]) {
    await _transfer();
    await ui.tap(text(t(item)));
    await ui.shot('提醒是明文');
    await ui.tap({
      'text': t('settingsExportCsvConfirm'),
      'within': 'GlassDialogAction',
    });
    // CSV 不改位置和名字，直接按回车，看默认的对不对
    final byDefault = name.endsWith('csv');
    await ui.choose(byDefault ? null : _path(name), save: true);
    final file = await _exported(byDefault ? _defaultCsv() : _path(name));
    final content = file.readAsStringSync();
    check(
      content.contains('GitHub') && content.contains(_onlyInFile),
      '$name 里没有导出的条目',
    );
    if (name.endsWith('json')) {
      check(content.contains('Test Visa'), 'JSON 里没有银行卡');
    }
  }
  await _overwrite();
}

/// 默认存进“下载”；Windows 会记住上次用的文件夹，就是刚才存备份的那个
String _defaultCsv() => Platform.isWindows
    ? _path('keystow_export.csv')
    : '${_files.parent.path}/Downloads/keystow_export.csv';

/// 存到同名文件时系统要先问，取消后不能覆盖
Future<void> _overwrite() async {
  final file = File(_path('export.json'));
  file.writeAsStringSync('keep me');
  await _transfer();
  await ui.tap(text(t('settingsExportJson')));
  await ui.tap({
    'text': t('settingsExportCsvConfirm'),
    'within': 'GlassDialogAction',
  });
  await ui.until('系统的文件窗口', ui.input.dialogOpen);
  await ui.pause(900);
  await ui.input.answerDialog(file.path, save: true, confirmAgain: false);
  await ui.pause(1200);
  await ui.shot('同名文件');
  // Windows 的询问不认 Esc，默认按钮是“否”
  if (Platform.isWindows) await ui.key('Return');
  for (var i = 0; i < 4 && await ui.input.dialogOpen(); i++) {
    await ui.key('Escape');
  }
  check(!await ui.input.dialogOpen(), '按 Esc 关不掉保存窗口');
  await ui.input.focus();
  check(file.readAsStringSync() == 'keep me', '没问就覆盖了同名文件');
}

Future<void> _importCsv() async {
  File(_path('import.csv')).writeAsStringSync(
    'name,url,username,password,note\n'
    'Imported A,https://a.example.com,alice,pw-alice-1,first\n'
    'Imported B,https://b.example.com,bob,pw-bob-2,\n',
  );
  await _transfer();
  await ui.tap(text(t('settingsImportCsv')));
  await ui.choose(_path('import.csv'), save: false);
  await ui.see({'contains': 'Imported 2 items'}, seconds: 40);
  await ui.shot('导入后');
  await _open('Imported A');
  await ui.see(text('alice'));
}

Future<void> _restoreBackup() async {
  // 先彻底删掉 GitHub，再从备份里找回来
  await _go(1);
  await ui.tap(text('GitHub'), right: true);
  await ui.tap({'text': t('commonDelete'), 'within': 'PopupMenuItem'});
  await ui.tap({
    'text': t('vaultListTrashConfirm'),
    'within': 'GlassDialogAction',
  });
  await ui.tap(label(t('vaultDetailMoreTooltip')));
  await ui.tap(text(t('vaultListOverflowTrash')));
  await ui.tap(text(t('vaultTrashEmpty')));
  await ui.tap({
    'text': t('vaultTrashConfirmEmptyAction'),
    'within': 'GlassDialogAction',
  });
  await ui.see(text(t('vaultTrashEmptyTitle')));

  await _transfer();
  await ui.tap(text(t('settingsImportBackup')));
  await ui.choose(_path('backup.pvbak'), save: false);
  final password = field(t('settingsImportPasswordLabel'));
  await ui.fill(password, 'wrong-password');
  await ui.tap(text(t('settingsImportOk')));
  await ui.see(text(t('restoreWrongPasswordRetry')), seconds: 60);
  await ui.shot('备份密码错误');
  await ui.fill(password, _master);
  await ui.tap(text(t('settingsImportOk')));
  await ui.see(text(t('settingsImportModeTitle')), seconds: 60);
  await ui.shot('选恢复方式');
  await ui.tap(text(t('settingsImportModeAppend')));
  await ui.see({'contains': 'Backup restored'}, seconds: 60);
  await ui.shot('恢复后');
  await _open('GitHub');
  await ui.see(text(_onlyInFile));
  await ui.see(text('Imported A'));
}

Future<void> _backupFolder() async {
  final folder = Directory(_path('backups'))..createSync();
  await _settings('desktopSectionBackup');
  await ui.shot('备份');
  await ui.tap(text(t('desktopBackupChange')));
  await ui.choose(folder.path, save: false);
  await ui.until(
    '备份写进选的文件夹',
    () async => folder.listSync().any((f) => f.path.endsWith('.pvbak')),
    seconds: 40,
  );
  await ui.see({'contains': 'backups'});
  await ui.shot('换好以后');
  await ui.tap(text(t('settingsRestoreFromBackup')));
  await ui.see(text(t('restoreTitle')));
  await ui.pause(1500);
  await ui.shot('备份列表');
  await ui.tap({'icon': 'back'});
  await ui.see(text(t('desktopBackupChange')));
  // 选文件夹用的系统对象释放错了会崩溃，但要过一阵才崩，多选几次更容易碰到
  if (!Platform.isWindows) return;
  // 来回换两个：窗口已经在这个文件夹里时，再输入它的路径按回车不会关
  final other = Directory(_path('backups 2'))..createSync();
  for (var i = 0; i < 6; i++) {
    await ui.tap(text(t('desktopBackupChange')));
    await ui.choose((i.isEven ? other : folder).path, save: false);
    await ui.pause(2000);
  }
  check(other.listSync().isNotEmpty, '换到第二个文件夹后没有备份');
}

Future<void> _changeMaster() async {
  await _settings('settingsSectionSecurity');
  await ui.tap(text(t('settingsChangeMasterPassword')));
  final current = field(t('settingsChangePwdCurrentLabel'));
  await ui.fill(current, 'wrong-password');
  await ui.fill(field(t('settingsChangePwdNewLabel')), _masterNew);
  await ui.fill(field(t('settingsChangePwdConfirmLabel')), _masterNew);
  await ui.tap(text(t('commonConfirm')));
  await ui.see(text(t('vaultErrorOldPasswordWrong')), seconds: 90);
  await ui.shot('当前密码错误');
  await ui.fill(current, _master);
  await ui.tap(text(t('commonConfirm')));
  await ui.see(
    text(t('settingsChangePwdSuccessOldBackups')),
    seconds: 90,
  );
  final old = _master;
  _master = _masterNew;
  await ui.key('ctrl+l');
  await ui.see({'type': 'LockScreen'});
  await _enterPassword(old);
  await ui.see(text(t('authLockWrongPassword')), seconds: 60);
  await _unlock();
  await ui.see(text('GitHub'));
}

Future<void> _pages(String name) async {
  await _open('GitHub');
  await ui.pause(500);
  await ui.shot('$name 密码库');
  await ui.tap(text(t('commonEdit')));
  await ui.pause(500);
  await ui.shot('$name 编辑');
  await ui.key('Escape');
  for (final (i, page) in ['生成器', '设备', '设置'].indexed) {
    await _go(i + 2);
    await ui.pause(500);
    await ui.shot('$name $page');
  }
  await _go(1);
}

Future<void> _windowSizes() async {
  await ui.input.resize(500, 400);
  await ui.pause(800);
  final info = await ui.ask('info');
  final (w, h) = (info['width'] as num, info['height'] as num);
  stdout.writeln('  缩到最小后内容区 $w×$h');
  check(w >= 799 && h >= 599, '窗口能缩得比 800×600 还小：$w×$h');
  check(w <= 820 && h <= 620, '窗口缩不到最小：$w×$h');
  await _pages('最小');
  await ui.input.maximize();
  await ui.pause(1000);
  await _pages('最大');
  await ui.input.resize(1080, 740);
  await ui.pause(800);
}

Future<void> _wheel() async {
  await ui.input.resize(800, 600);
  await _open('GitHub');
  await ui.tap(text(t('commonEdit')));
  final at = await ui.see(field(t('vaultEditFieldPassword')));
  await ui.input.move((at['x'] as num).round(), (at['y'] as num).round());
  await ui.input.wheel(12);
  await ui.pause(900);
  final notes = await ui.visible(field(t('vaultEditSectionNotes')));
  check(notes.isNotEmpty, '滚到底还看不到“备注”');
  await ui.shot('滚到底');
  await ui.key('Escape');
  await ui.input.resize(1080, 740);
}

Future<void> _theme(String key) async {
  await _settings('settingsSectionGeneral');
  await ui.tap(text(t('settingsAppearance')));
  await ui.tap(label(t(key)));
  await ui.pause(700);
}

Future<void> _dark() async {
  await _theme('themeModeDark');
  await ui.shot('外观');
  await _pages('深色');
  await ui.key('ctrl+l');
  await ui.see({'type': 'LockScreen'});
  await ui.shot('深色 锁屏');
  await _unlock();
  await _theme('themeModeLight');
}

const _locales = {
  'zh': '简体中文',
  'zh_Hant': '繁體中文',
  'ja': '日本語',
  'ko': '한국어',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
  'it': 'Italiano',
  'pt': 'Português (Brasil)',
  'tr': 'Türkçe',
  'ru': 'Русский',
  'vi': 'Tiếng Việt',
  'ar': 'العربية',
  'en': 'English',
};

Future<void> _languages() async {
  await ui.input.resize(800, 600);
  var arb = _en;
  for (final MapEntry(key: code, value: name) in _locales.entries) {
    await _go(1);
    await _go(4);
    await ui.tap(text(_phrase(arb, 'settingsSectionGeneral')));
    await ui.tap(text(_phrase(arb, 'settingsLanguageTitle')));
    await ui.pause(400);
    if (code == 'zh') await ui.shot('语言列表');
    await ui.tap(text(name));
    arb = _arb(code);
    await ui.see(text(_phrase(arb, 'settingsLanguageTitle')));
    await ui.pause(500);
    for (final (page, title) in [(4, '设置'), (2, '生成器'), (1, '密码库')]) {
      await _go(page);
      if (page == 1) await ui.tap(text('GitHub'));
      await ui.pause(600);
      await ui.shot('$code $title');
      for (final s in await ui.cutTexts()) {
        _cut.add('$code · $title：$s');
      }
    }
  }
  await ui.input.resize(1080, 740);
}

/// 同一台机器上再开一份，经过系统的局域网发现找到对方，两边都操作一遍
Future<void> _pairComputer() async {
  const peer = 'Study PC';
  await ui.launchPeer(peer);
  await ui.askPeer('add', 'From peer');
  await _go(3);
  await ui.askPeer('show');
  await ui.see(text(peer), seconds: 40);
  final seen = await ui.peerIs('看到这台', (s) => (s['nearby'] as List).isNotEmpty);
  check(seen['problem'] == null, '另一台不能同步：${seen['problem']}');
  await _checkBroadcast();
  await ui.shot('附近的电脑');

  // 对方离开配对页就不再显示，回来又出现
  await ui.askPeer('hide');
  await ui.gone(text(peer), seconds: 30);
  await ui.askPeer('show');
  await ui.tap(text(peer), seconds: 40);

  await _confirmPairing(peer);
  final merged = await ui.peerIs(
      '有这台的条目',
      (s) =>
          (s['titles'] as List).toSet().containsAll({'GitHub', 'From peer'}));
  stdout.writeln('  合并后另一台：$merged');
  await _open('From peer');

  // 配对以后，一边改了另一边马上有
  await ui.askPeer('add', 'Added later on peer');
  await ui.see(text('Added later on peer'), seconds: 30);
  await _newItem(null, 'Added here');
  await _save('Added here');
  await ui.peerIs('收到新条目', (s) => (s['titles'] as List).contains('Added here'));

  await _go(3);
  await ui.tap(text(peer));
  await ui.shot('已配对');
  await ui.tap(text(t('syncRemove')));
  await ui.tap(text(t('syncRemoveConfirm')));
  await ui.gone(text(peer));
  ui.killPeer();
}

/// 点了附近的电脑之后，一直到两边合并完
Future<void> _confirmPairing(String peer) async {
  final code = (await ui.peerIs('显示数字', (s) => s['code'] != null))['code'];
  await ui.see(text(t('syncDesktopSamePassword')));
  final digits = (await ui.texts()).join().replaceAll(RegExp(r'\s'), '');
  check(digits.contains('$code'), '两边的数字不一样，另一台是 $code');
  await ui.shot('核对数字');
  await ui.tap(text(t('syncDesktopSamePassword')));
  await _enterPassword(_master);
  await ui.askPeer('confirm');
  await ui.see(text(t('syncMergeStart')), seconds: 60);
  await ui.shot('合并预览');
  await ui.tap(text(t('syncMergeStart')));
  await ui.peerIs('配对完成', (s) => s['pairing'] == 'PairingDone', seconds: 60);
  await ui.see(text(t('syncDoneTitle', {'name': peer})), seconds: 60);
  await ui.shot('配对完成');
}

/// Linux 上用 Avahi 自带的工具再看一遍，确认不是只有自己认得出
Future<void> _checkBroadcast() async {
  if (!Platform.isLinux) return;
  final result = await Process.run('avahi-browse', ['-rpt', '_keystow._tcp']);
  final lines = (result.stdout as String)
      .split('\n')
      .where((l) => l.startsWith('=') && l.contains('nonce='));
  stdout.writeln('  avahi-browse 看到：\n${lines.join('\n')}');
  final names = {for (final l in lines) l.split(';')[3]};
  check(names.length == 2, 'avahi-browse 看到 ${names.length} 台，应该是 2 台');
}

Future<void> _autoLock() async {
  await _setAutoLock('settingsTimeout30s');
  // 有操作时不能锁
  for (var i = 0; i < 4; i++) {
    await ui.pause(10000);
    await ui.key('ctrl+${i.isEven ? 1 : 4}');
  }
  check(!await _locked(), '一直在操作也被锁了');
  await ui.until('自动锁定', _locked, seconds: 75);
  await ui.see({'type': 'EditableText'});
  await ui.pause(1000);
  await ui.shot('锁定后');

  // 最小化也要锁
  await _unlock();
  await ui.input.minimize();
  await ui.pause(45000);
  await ui.input.focus();
  await ui.see({'type': 'LockScreen'}, seconds: 3);
  await ui.shot('最小化再打开');
}
