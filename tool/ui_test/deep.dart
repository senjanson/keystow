part of 'run.dart';

// 第二套：平时不容易碰到、出了事却很麻烦的情况。用正式版编译的程序跑，
// 程序、数据、备份都放在带中文、空格和变音字母的文件夹里。

const _masterDeep = 'Zoë 主密码-🔑 "x"';
const _peerName = '书房 PC 🖥';
const _oddTitle = '家里的路由器 🏠 مرحبا';
const _bulk = 2000;

final _deepSteps = <(String, Future<void> Function())>[
  ('中文路径里首次启动', _firstRun),
  ('中文和表情做主密码', _createVault),
  ('自动锁定改成15分钟', () => _setAutoLock('settingsTimeout15m')),
  ('中文、表情、阿拉伯文、超长内容', _oddContent),
  ('密码历史', _history),
  ('开关30次', _reopen),
  ('存完马上断电', _crashAfterSave),
  ('导入2000条', _importBulk),
  ('2000条时搜索和滚动', _bigList),
  ('健康报告', _health),
  ('导入到一半断电', _crashDuringImport),
  ('改主密码时断电', _crashDuringMasterChange),
  ('备份文件夹被删了', _backupFolderGone),
  ('同时开两个', _twoWindows),
  ('开着两个时改主密码', _twoWindowsMaster),
  ('密码库文件损坏', _damaged),
  ('设置文件损坏', _damagedSettings),
  ('剪贴板同步', _clipboardFromPeer),
  ('断线重连和冲突', _conflict),
  if (Platform.isLinux) ('密钥环锁着', _lockedKeyring),
  ('撤销合并', _undoMerge),
  ('高分屏', _highDpi),
  if (Platform.isLinux) ('没有密钥环', _noKeyring),
  if (Platform.isLinux) ('没有Avahi', _noAvahi),
];

Future<void> _relaunch() async {
  await ui.launch();
  await _unlock();
}

/// 解锁后不该提示密码库损坏
Future<void> _intact() async {
  await ui.pause(2500);
  check(!await _shows(t('vaultListDbIntegrityTitle')), '提示密码库损坏');
}

Future<void> _oddContent() async {
  final long = 'very.long.user.name.' * 12;
  await _go(1);
  await ui.key('ctrl+n');
  await ui.fill({'type': 'EditableText', 'within': '_TitleField'}, _oddTitle);
  await ui.fill(field(t('vaultEditFieldUsername')), long);
  await ui.fill(field(t('vaultEditFieldPassword')), 'пароль-密码-🔐');
  await ui.fill(field(t('vaultEditSectionNotes')), '第一行 备注\n' * 60);
  await ui.shot('填好');
  await ui.key('ctrl+s');
  await ui.gone({'type': 'VaultItemEditScreen'});
  await ui.see(text(_oddTitle));
  await ui.shot('保存后');
  await ui.key('ctrl+c');
  await ui.clipboardIs('密码', (s) => s == 'пароль-密码-🔐');

  await _newItem(null, 'A title that goes on and on ' * 8);
  await ui.fill(field(t('vaultEditFieldPassword')), 'x');
  await ui.key('ctrl+s');
  await ui.gone({'type': 'VaultItemEditScreen'});
  await ui.pause(500);
  await ui.shot('超长标题');

  await ui.quit();
  await _relaunch();
  await _open(_oddTitle);
  await ui.key('ctrl+c');
  await ui.clipboardIs('重开后的密码', (s) => s == 'пароль-密码-🔐');
}

Future<void> _history() async {
  await _newItem(null, 'GitHub');
  await ui.fill(field(t('vaultEditFieldPassword')), 'first-Pass-1');
  await _save('GitHub');
  await ui.tap(text(t('commonEdit')));
  await ui.fill(field(t('vaultEditFieldPassword')), _github);
  await _save('GitHub');
  await ui.tap(text('Show 1 previous password'));
  await ui.pause(500);
  await ui.shot('展开');
}

/// 退出时崩溃不是每次都有，多试几次
Future<void> _reopen() async {
  for (var i = 0; i < 30; i++) {
    await ui.quit();
    await _relaunch();
    if (i.isEven) await _open('GitHub');
  }
}

Future<void> _crashAfterSave() async {
  for (final title in ['Crash 1', 'Crash 2', 'Crash 3']) {
    await _newItem(null, title);
    await ui.key('ctrl+s');
    await ui.gone({'type': 'VaultItemEditScreen'});
    await ui.crash();
    await _relaunch();
    await _open(title);
  }
  await _intact();
}

File _bulkCsv(String prefix, int count) => File(_path('$prefix 导入.csv'))
  ..writeAsStringSync(
    '\ufeffname,url,username,password,note\r\n'
    '"$prefix ""引号"", 逗号",https://例子.测试,"a,b","p""w,1","两行\n备注"\r\n'
    '${[
      for (var i = 1; i < count; i++)
        '$prefix ${'$i'.padLeft(4, '0')},https://s$i.example.com,'
            'user$i@example.com,${i < 5 ? 'same-Pass-9!x' : 'Pw-$i-Zq!7kd'},\r\n'
    ].join()}',
  );

Future<void> _startImport(File file) async {
  await _transfer();
  await ui.tap(text(t('settingsImportCsv')));
  await ui.choose(file.path, save: false);
}

Future<void> _importBulk() async {
  final file = _bulkCsv('Bulk', _bulk);
  await _startImport(file);
  final watch = Stopwatch()..start();
  await ui.see({'contains': 'Imported 2'}, seconds: 240);
  stdout.writeln('  导入 $_bulk 条用了 ${watch.elapsedMilliseconds} 毫秒');
  await ui.shot('导入后');
}

Future<void> _bigList() async {
  await _go(1);
  await ui.key('ctrl+f');
  await ui.pause(400);
  final watch = Stopwatch()..start();
  await ui.input.type('user1777');
  await ui.see(text('Bulk 1777'));
  stdout.writeln('  输入并搜到用了 ${watch.elapsedMilliseconds} 毫秒');
  await ui.shot('搜索');
  await ui.key('Escape');
  await ui.tap(text('Bulk 1998'));
  for (var i = 0; i < 40; i++) {
    await ui.input.key('Down');
  }
  await ui.pause(800);
  await ui.shot('按40次向下');
  await ui.input.wheel(60);
  await ui.pause(800);
  await ui.shot('滚动后');
  await _open(_oddTitle);
  await _open('Bulk "引号", 逗号');
  await ui.see(text('a,b'));
}

Future<void> _health() async {
  await _settings('settingsSectionVault');
  final watch = Stopwatch()..start();
  await ui.tap(text(t('settingsHealthReport')));
  await ui.see(text('4 items share this password'), seconds: 90);
  stdout.writeln('  算出健康报告用了 ${watch.elapsedMilliseconds} 毫秒');
  await ui.shot('报告');
  await ui.tap({'icon': 'back'});
}

Future<void> _crashDuringImport() async {
  await _startImport(_bulkCsv('Half', _bulk));
  await ui.pause(400);
  await ui.shot('正在导入');
  await ui.crash();
  await _relaunch();
  await _intact();
  await ui.key('ctrl+f');
  await ui.pause(400);
  await ui.input.type('Half');
  await ui.pause(1500);
  await ui.shot('断电后');
  await ui.key('Escape');
  await _open('GitHub');
}

/// 在不同时刻断电，重开后新旧密码必须有一个能用，条目都在
Future<void> _crashDuringMasterChange() async {
  for (final (i, after) in [100, 500, 1000, 1800, 3000].indexed) {
    final (old, next) = (_master, 'Next-Master-$i!');
    await _settings('settingsSectionSecurity');
    await ui.tap(text(t('settingsChangeMasterPassword')));
    await ui.fill(field(t('settingsChangePwdCurrentLabel')), old);
    await ui.fill(field(t('settingsChangePwdNewLabel')), next);
    await ui.fill(field(t('settingsChangePwdConfirmLabel')), next);
    await ui.tap(text(t('commonConfirm')));
    await ui.pause(after);
    await ui.crash();
    await ui.launch();
    await ui.see({'type': 'EditableText'});
    await _enterPassword(next);
    await ui.until(
      '新密码有结果',
      () async =>
          await _shows(t('authLockWrongPassword')) ||
          (await ui.visible({'type': 'VaultListScreen'})).isNotEmpty,
      seconds: 60,
    );
    if (await _shows(t('authLockWrongPassword'))) {
      stdout.writeln('  $after 毫秒时断电：还是旧密码');
      await _unlock();
    } else {
      stdout.writeln('  $after 毫秒时断电：已经是新密码');
      _master = next;
    }
    await _intact();
    await _open('GitHub');
    await ui.key('ctrl+c');
    await ui.clipboardIs('密码', (s) => s == _github);
  }
}

Future<void> _backupFolderGone() async {
  final folder = Directory(_path('备份 folder'))..createSync();
  await _settings('desktopSectionBackup');
  await ui.tap(text(t('desktopBackupChange')));
  await ui.choose(folder.path, save: false);
  int files() => folder.existsSync()
      ? folder.listSync().where((f) => f.path.endsWith('.pvbak')).length
      : 0;
  await ui.until('备份', () async => files() > 0, seconds: 40);
  folder.deleteSync(recursive: true);
  await _newItem(null, 'After folder gone');
  await _save('After folder gone');
  await _settings('desktopSectionBackup');
  await ui.tap(text(t('settingsBackupNow')));
  await ui.pause(4000);
  await ui.shot('文件夹没了再备份');
  final done = await _shows(t('settingsBackupSuccess'));
  stdout.writeln('  看到的文字：${await ui.texts()}');
  stdout.writeln('  文件夹里的备份：${files()}');
  check(!done || files() > 0, '说备份好了，文件夹里却没有');
  check(
    done || await _shows('failed') || await _shows("Can't write"),
    '备份没成功，也没告诉用户',
  );
}

/// 换成操作另一个窗口，做完换回来
Future<void> _with(Ui other, Future<void> Function() body) async {
  final mine = ui;
  other.step = mine.step;
  ui = other;
  try {
    await other.front();
    await body();
  } finally {
    ui = mine;
    await mine.front();
  }
}

Ui _secondUi() => Ui(ui.exe, ui.out, ui.input, port: 47613, log: 'app2.log')
  ..env.addAll(ui.env);

/// 再开一个。如果应用不许开第二个，返回 null
Future<Ui?> _openSecond() async {
  final second = _secondUi()..step = ui.step;
  try {
    await second.launch();
    return second;
  } on Failure catch (e) {
    stdout.writeln('  第二个没开起来：$e');
    check(!second.running, '第二个没有窗口，进程却还在');
    await ui.front();
    await ui.see({'type': 'VaultListScreen'});
    return null;
  }
}

Future<void> _twoWindows() async {
  final second = await _openSecond();
  if (second == null) return;
  await ui.shot('第二个');
  await _with(second, () async {
    await _unlock();
    await _newItem(null, 'From second');
    await _save('From second');
  });
  await _newItem(null, 'From first');
  await _save('From first');
  await _with(second, () async {
    await _go(3);
    await ui.pause(1000);
    await ui.shot('第二个的设备页');
    await ui.quit();
  });
  await ui.quit();
  await _relaunch();
  await _intact();
  await _open('From second');
  await _open('From first');
}

/// 第二个窗口记着旧的盐和验证块，它一存设置就可能把新的盖掉
Future<void> _twoWindowsMaster() async {
  final second = await _openSecond();
  if (second == null) return;
  await _with(second, _unlock);
  await _settings('settingsSectionSecurity');
  await ui.tap(text(t('settingsChangeMasterPassword')));
  const next = 'Changed-While-Two!';
  await ui.fill(field(t('settingsChangePwdCurrentLabel')), _master);
  await ui.fill(field(t('settingsChangePwdNewLabel')), next);
  await ui.fill(field(t('settingsChangePwdConfirmLabel')), next);
  await ui.tap(text(t('commonConfirm')));
  await ui.see(
    text(t('settingsChangePwdSuccessOldBackups')),
    seconds: 90,
  );
  final old = _master;
  _master = next;
  await _with(second, () async {
    try {
      await _theme('themeModeDark');
      await _theme('themeModeLight');
    } on Failure {
      // 换了密钥以后它读不到自动锁定时间，按默认的 30 秒算，可能已经锁上了
      if (!await _locked()) rethrow;
      stdout.writeln('  第二个窗口已经自动锁定，没能改它的设置');
    }
    await ui.quit();
  });
  await ui.quit();
  await ui.launch();
  try {
    await _unlock();
  } on Failure {
    await ui.shot('新密码打不开');
    final wrong = await _shows(t('authLockWrongPassword'));
    _master = old;
    check(false, '改完主密码，新密码打不开了（提示密码错误：$wrong）');
  }
  await _open('GitHub');
}

Future<void> _damaged() async {
  await ui.quit();
  final db = File('${_dataDir.path}${Platform.pathSeparator}vault.db');
  final good = db.readAsBytesSync();
  final sides = [
    for (final end in ['-wal', '-shm']) File('${db.path}$end'),
  ];
  stdout.writeln('  正常退出后还留着：'
      '${sides.where((f) => f.existsSync()).map((f) => f.path)}');
  final silent = <String>[];
  for (final (name, bytes) in [
    ('开头坏了', Uint8List.fromList(good)..fillRange(0, 4096, 7)),
    (
      '中间坏了',
      Uint8List.fromList(good)
        ..fillRange(good.length ~/ 2, good.length ~/ 2 + 40000, 7)
    ),
    ('只剩一半', Uint8List.sublistView(good, 0, good.length ~/ 8192 * 4096)),
    ('空文件', Uint8List(0)),
    ('没了', null),
  ]) {
    try {
      bytes == null ? db.deleteSync() : db.writeAsBytesSync(bytes, flush: true);
      await ui.launch();
      await ui.see({'type': 'EditableText'});
      await _enterPassword(_master);
      await ui.pause(9000);
      await ui.shot(name);
      final all = await ui.texts();
      stdout.writeln('  $name：$all');
      final told = all.any((s) =>
          s == t('vaultErrorUnlockUnknown') ||
          s == t('vaultListDbIntegrityTitle'));
      if (!told) silent.add(name);
    } finally {
      await ui.crash();
      for (final f in sides) {
        if (f.existsSync()) f.deleteSync();
      }
      db.writeAsBytesSync(good, flush: true);
    }
  }
  await _relaunch();
  await _intact();
  await _open('GitHub');
  check(silent.isEmpty, '没有告诉用户：$silent');
}

/// 断电时系统可能把正在写的设置文件截断。盐和验证块在里面，不能因此当成没有密码库
Future<void> _damagedSettings() async {
  await ui.quit();
  final file = File(
    '${_dataDir.path}${Platform.pathSeparator}shared_preferences.json',
  );
  final good = file.readAsStringSync();
  for (final (name, content) in [
    ('空的', ''),
    ('只剩一半', good.substring(0, good.length ~/ 2)),
    ('没了', null),
  ]) {
    content == null ? file.deleteSync() : file.writeAsStringSync(content);
    await ui.launch();
    await ui.pause(1500);
    await ui.shot(name);
    stdout.writeln('  $name：${await ui.texts()}');
    try {
      check(!await _shows(t('desktopEntryNew')), '设置文件$name，当成了没有密码库');
      await _unlock();
      await _open('GitHub');
    } finally {
      await ui.crash();
      file.writeAsStringSync(good);
    }
  }
  await _relaunch();
}

/// 配好“另一台电脑”。已经配过就不用再配
Future<void> _paired() async {
  await _go(3);
  if (await _shows(_peerName)) return;
  await ui.launchPeer(_peerName);
  await ui.askPeer('add', 'From peer');
  await ui.askPeer('show');
  await ui.tap(text(_peerName), seconds: 40);
  await _confirmPairing(_peerName);
  await ui.tap(text(t('commonDone')));
}

Future<void> _clipboardFromPeer() async {
  await _paired();
  await ui.askPeer('clipboard');
  await _go(3);
  await ui.tap({'text': t('syncClipSwitch'), 'type': 'RichText'});
  await ui.pause(400);
  await ui.tap({'toggle': t('syncClipboardSwitch')});
  await ui.tap(text(_peerName));
  if ((await ui.see({'toggle': t('syncClipboardSwitch')}))['on'] != true) {
    await ui.tap({'toggle': t('syncClipboardSwitch')});
  }
  await ui.shot('两边都开');
  const copied = '从另一台来的 text 🎉\n第二行';
  final sent = await ui.askPeer('send', copied);
  check(sent['sent'] == 'sent', '没发出去：${sent['sent']}');
  await ui.clipboardIs(
    '另一台发来的',
    (s) => s.replaceAll('\r\n', '\n') == copied,
    seconds: 10,
  );
  await ui.tap({'text': t('syncClipSwitch'), 'type': 'RichText'});
  await ui.pause(500);
  await ui.shot('最近记录');
}

Future<void> _conflict() async {
  await _paired();
  await ui.askPeer('offline');
  await _go(3);
  await ui.tap(text(_peerName));
  await ui.see(text(t('syncTroubleLink')), seconds: 60);
  await ui.tap(text(t('syncTroubleLink')));
  await ui.see(text(t('syncTroubleNotFound', {'name': _peerName})));
  await ui.see(text(t('syncTroubleFirewall')));
  check(!await _shows(t('syncTroublePermission')), '出现了只有 Mac 才有的权限说明');
  await ui.shot('对方离线');
  await ui.askPeer('password', 'GitHub\npeer-Side-Pass');
  await _open('GitHub');
  await ui.tap(text(t('commonEdit')));
  await ui.fill(field(t('vaultEditFieldPassword')), 'my-Side-Pass');
  await ui.key('ctrl+s');
  await ui.gone({'type': 'VaultItemEditScreen'});

  final watch = Stopwatch()..start();
  await ui.askPeer('online');
  await ui.peerIs(
    '重新连上',
    (s) => (s['peers'] as List).any((p) => '$p'.endsWith('connected')),
    seconds: 60,
  );
  stdout.writeln('  重新连上用了 ${watch.elapsedMilliseconds} 毫秒');
  const banner = '1 item was changed on both devices';
  await ui.see(text(banner), seconds: 30);
  await ui.shot('提示有冲突');
  await ui.tap(text(banner));
  await ui.tap(label(t('vaultA11yShow')));
  await ui.see({'contains': 'peer-Side-Pass'});
  await ui.see({'contains': 'my-Side-Pass'});
  await ui.shot('对比');
  await ui.tap(text(t('syncDesktopConflictUse')));
  await ui.gone(text(banner));
  await _open('GitHub');
  await ui.key('ctrl+c');
  var kept = '';
  await ui.clipboardIs('密码', (s) => (kept = s).endsWith('-Side-Pass'));
  await ui.until('两边一样', () async {
    final login = (await ui.askPeer('login', 'GitHub'))['login'] as Map;
    return login['password'] == kept;
  }, seconds: 30);
  await ui.pause(500);
  await ui.shot('处理后');
}

Future<void> _undoMerge() async {
  await _paired();
  await _go(3);
  await ui.tap(text(t('syncUndoTitle')));
  await ui.shot('确认');
  await ui.tap({'text': t('syncUndoConfirm'), 'within': 'GlassDialogAction'});
  await ui.see(text(t('syncUndoDone')), seconds: 60);
  await ui.shot('撤销后');
  await _go(1);
  await ui.key('ctrl+f');
  await ui.fill({'type': 'EditableText'}, 'From peer');
  await ui.pause(800);
  check((await ui.find(text('From peer'))).isEmpty, '撤销后还有对方的条目');
  await ui.key('Escape');
  await _open('GitHub');
  ui.killPeer();
}

Future<void> _highDpi() async {
  final input = ui.input;
  if (input is WindowsInput) {
    // 开着的时候换，相当于把窗口拖到另一块屏幕
    await input.scale(2);
    await ui.pause(2500);
    await ui.input.focus();
    await ui.shot('开着时换成150%');
    await _pages('150%');
    await ui.quit();
    await _relaunch();
    final info = await ui.ask('info');
    stdout.writeln('  150% 时重开：${info['width']}×${info['height']}');
    final over = await input.overflow();
    check(over == 0, '150% 时重开，窗口超出可用区域 $over 像素，会被任务栏挡住');
    await _pages('150%重开');
    await input.scale(0);
    await ui.pause(2500);
    await ui.input.focus();
    await ui.shot('换回100%');
    return;
  }
  await ui.quit();
  ui.env['GDK_SCALE'] = '2';
  await _relaunch();
  final info = await ui.ask('info');
  stdout.writeln('  200% 时：${info['width']}×${info['height']}');
  await _pages('200%');
  await ui.quit();
  ui.env.remove('GDK_SCALE');
  await _relaunch();
}

Future<void> _unlockKeyring() async {
  // 开着的那个不接受从外面解锁，换一个新的
  Future<bool> running() async =>
      (await Process.run('pgrep', ['-f', '^gnome-keyring-daemon'])).exitCode == 0;
  await Process.run('pkill', ['-f', '^gnome-keyring-daemon']);
  await ui.until('旧的密钥环退出', () async => !await running());
  final daemon = await Process.start(
    'gnome-keyring-daemon',
    ['--unlock', '--components=secrets'],
  );
  daemon.stdin.write('ui-test');
  await daemon.stdin.close();
  await daemon.exitCode;
  final locked = await Process.run('dbus-send', [
    '--session', '--print-reply', '--dest=org.freedesktop.secrets', //
    '/org/freedesktop/secrets/collection/login',
    'org.freedesktop.DBus.Properties.Get',
    'string:org.freedesktop.Secret.Collection', 'string:Locked',
  ]);
  check(
    '${locked.stdout}'.contains('boolean false'),
    '密钥环没解开：${locked.stdout}${locked.stderr}',
  );
}

Future<void> _lockedKeyring() async {
  try {
    await _lockKeyringAndUse();
  } catch (_) {
    // 后面的步骤要用密钥环，别让它们跟着失败
    await Process.run('pkill', ['-f', 'gcr-prompter']);
    await _unlockKeyring();
    rethrow;
  }
}

/// 配对过以后系统密钥环锁上了：锁定密码库要马上生效，不能被系统的密码框卡住，
/// 否则明文密码留在屏幕上；重开、锁定时都不弹窗，解锁密码库后只问一次
Future<void> _lockKeyringAndUse() async {
  await _paired();
  Future<bool> prompting() async =>
      (await Process.run('pgrep', ['-f', 'gcr-prompter'])).exitCode == 0;
  Future<void> lockKeyring() async {
    final r = await Process.run('dbus-send', [
      '--session', '--print-reply', '--dest=org.freedesktop.secrets', //
      '/org/freedesktop/secrets', 'org.freedesktop.Secret.Service.Lock',
      'array:objpath:/org/freedesktop/secrets/collection/login',
    ]);
    check(r.exitCode == 0, '锁不上密钥环：${r.stderr}');
  }

  await _open('GitHub');
  await lockKeyring();
  final watch = Stopwatch()..start();
  await ui.key('ctrl+l');
  await ui.see({'type': 'LockScreen'}, seconds: 5);
  stdout.writeln('  锁定用了 ${watch.elapsedMilliseconds} 毫秒');
  await ui.pause(1500);
  check(!await prompting(), '锁定密码库时弹了系统的密码框');
  await ui.shot('锁定后');

  await ui.quit();
  await ui.launch();
  await ui.pause(2500);
  check(!await prompting(), '还没解锁就弹了系统的密码框');

  // 关掉系统的密码框，密码库照样能用，也不再问
  await _unlock();
  await ui.until('解锁后问一次', prompting, seconds: 20);
  await ui.shot('系统的密码框');
  await Process.run('pkill', ['-f', 'gcr-prompter']);
  await ui.until('密码框关掉', () async => !await prompting());
  await ui.input.focus();
  await _open('GitHub');
  await ui.key('ctrl+l');
  await ui.see({'type': 'LockScreen'}, seconds: 5);
  await _unlock();
  await ui.pause(2500);
  check(!await prompting(), '取消以后又弹了系统的密码框');

  // 密钥环开着时重开，配对还在
  await ui.quit();
  await _unlockKeyring();
  await _relaunch();
  await _go(3);
  await ui.see(text(_peerName), seconds: 40);
  await ui.shot('密钥环开了以后');
}

/// 精简的桌面没有 gnome-keyring、KWallet，密码库照样要能用
Future<void> _noKeyring() async {
  await ui.quit();
  ui.env['DBUS_SESSION_BUS_ADDRESS'] = 'unix:path=/nonexistent';
  await _relaunch();
  await _newItem(null, 'Without keyring');
  await _save('Without keyring');
  await _go(3);
  await ui.see(text(t('syncErrKeyringTitle')), seconds: 20);
  await ui.shot('设备页');
  stdout.writeln('  设备页：${await ui.texts()}');
  await ui.quit();
  ui.env.remove('DBUS_SESSION_BUS_ADDRESS');
  await _relaunch();
  await _open('Without keyring');
}

/// Avahi 没开时说清楚，照提示重开就好；用着的时候 Avahi 重启，不用重开应用
Future<void> _noAvahi() async {
  // 光停掉不够，一有程序用它系统就会再启动
  Future<void> avahi(List<String> action) => Process.run('sudo', [
        'systemctl', ...action, 'avahi-daemon.socket', 'avahi-daemon', //
      ]);
  await avahi(['mask', '--runtime', '--now']);
  await ui.quit();
  await _relaunch();
  await _go(3);
  await ui.see(text(t('syncProblemUnavailable')), seconds: 40);
  await ui.shot('没有Avahi');
  await avahi(['unmask', '--runtime']);
  await avahi(['start']);
  await ui.quit();
  await _relaunch();
  await _go(3);
  await ui.pause(3000);
  check(!await _shows(t('syncProblemUnavailable')), 'Avahi 开了，重开以后还是不能同步');
  await ui.shot('Avahi开了以后');

  // 广播也要跟着恢复
  await avahi(['restart']);
  await ui.until('Avahi 重启后又有广播', () async {
    final seen = await Process.run('avahi-browse', ['-rpt', '_keystow._tcp']);
    return '${seen.stdout}'.contains('nonce=');
  }, seconds: 40);
}
