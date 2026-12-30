part of 'run.dart';

// 发版前补测：磁盘写满、真的系统锁屏、长时间使用、大字号、别的系统语言、
// 两个系统的备份互通、对外连接。跑法是给 run.dart 加第三个参数 last。
//
// 环境变量：KEYSTOW_SMALL_DISK 是数据所在的小磁盘里的一个空文件名，用来把它写满；
// KEYSTOW_FOREIGN_BACKUP 是另一个系统导出的备份。

const _foreignPassword = 'пароль-密码-🔐';
const _foreignNotes = '第一行 备注\n第二行 مرحبا';

final _lastSteps = <(String, Future<void> Function())>[
  ('首次启动', _firstRun),
  ('创建密码库', _createVault),
  ('自动锁定改成不锁', () => _setAutoLock('settingsTimeoutNever')),
  ('新建分类', _createCategory),
  ('新增登录', _addLogin),
  ('没配对时不联网', _connections),
  if (Platform.isWindows) ('打开网址', _openWebsite),
  if (Platform.isLinux) ('导出给另一个系统', _exportForOther),
  if (Platform.environment['KEYSTOW_FOREIGN_BACKUP'] != null)
    ('恢复另一个系统的备份', _restoreForeign),
  if (Platform.isLinux) ('别的系统语言', _systemLocales),
  if (Platform.isWindows) ('缩放125%和175%', _otherScales),
  ('大字号', _largeText),
  ('磁盘写满', _diskFull),
  ('连续使用', _soak),
  ('每个页面的内存', _memoryByPage),
  ('连续切页的内存', _memoryLongRun),
  ('数据和日志里没有明文', _noPlaintext),
  if (Platform.isLinux) ('真的系统总线：睡眠、锁屏', _logind),
  // 锁了以后没法再操作，放在最后
  if (Platform.isWindows) ('真的锁屏', _lockWorkstation),
];

Future<String> _run(String command, List<String> args) async {
  final r = await Process.run(command, args,
      environment: ui.env, stdoutEncoding: utf8, stderrEncoding: utf8);
  check(r.exitCode == 0, '$command ${args.join(' ')}：${r.stderr}');
  return '${r.stdout}'.trim();
}

Future<String> _powershell(String script) =>
    _run('powershell.exe', ['-NoProfile', '-Command', script]);

/// 应用开着的端口和连接，不算测试用的那个
Future<List<String>> _sockets() async {
  final out = Platform.isWindows ? await _powershell('''
Get-NetTCPConnection -OwningProcess ${ui.pid} -ErrorAction SilentlyContinue | % { "tcp \$(\$_.State) \$(\$_.LocalAddress):\$(\$_.LocalPort) \$(\$_.RemoteAddress):\$(\$_.RemotePort)" }
Get-NetUDPEndpoint -OwningProcess ${ui.pid} -ErrorAction SilentlyContinue | % { "udp \$(\$_.LocalAddress):\$(\$_.LocalPort)" }
exit 0''') : await _run('ss', ['-tunapH']);
  return [
    for (final line in out.split('\n').map((l) => l.trim()))
      if (line.isNotEmpty &&
          !line.contains(':47611') &&
          (Platform.isWindows || line.contains('pid=${ui.pid},')))
        line,
  ];
}

Future<void> _connections() async {
  await ui.quit();
  await _relaunch();
  await _open('GitHub');
  await ui.pause(5000);
  final idle = await _sockets();
  stdout.writeln('  没开过设备页：$idle');
  await _go(3);
  await ui.pause(4000);
  stdout.writeln('  开着设备页：${await _sockets()}');
  await _go(1);
  await ui.pause(4000);
  final after = await _sockets();
  stdout.writeln('  离开设备页：$after');
  check(idle.isEmpty, '没配对也开了网络连接：$idle');
}

Future<void> _openWebsite() async {
  Future<int> edges() async => int.parse(await _powershell(
      '@(Get-Process msedge -ErrorAction SilentlyContinue).Count'));
  await _open('GitHub');
  final before = await edges();
  await ui.tap(label(t('vaultA11yOpenUrl')));
  await ui.until('浏览器打开', () async => await edges() > before);
  await ui.pause(3000);
  await ui.shot('浏览器');
  await _powershell('Stop-Process -Name msedge -Force; exit 0');
  await ui.input.focus();
}

Future<void> _exportForOther() async {
  await _newItem(null, 'From Linux');
  await ui.fill(field(t('vaultEditFieldPassword')), _foreignPassword);
  await ui.fill(field(t('vaultEditSectionNotes')), _foreignNotes);
  await _save('From Linux');
  await _exportBackup();
  File(_path('backup.pvbak')).copySync('${ui.out.path}/linux.pvbak');
}

Future<void> _restoreForeign() async {
  await _transfer();
  await ui.tap(text(t('settingsImportBackup')));
  await ui.choose(Platform.environment['KEYSTOW_FOREIGN_BACKUP'], save: false);
  await ui.fill(field(t('settingsImportPasswordLabel')), _master);
  await ui.tap(text(t('settingsImportOk')));
  await ui.tap(text(t('settingsImportModeAppend')), seconds: 60);
  await ui.see({'contains': 'Backup restored'}, seconds: 60);
  await _open('From Linux');
  await ui.see({'contains': 'مرحبا'});
  await ui.shot('恢复的条目');
  await ui.key('ctrl+c');
  await ui.clipboardIs('密码', (s) => s == _foreignPassword);
}

/// 语言跟随系统。`C` 是没有设过语言的系统，土耳其语的大小写和英语不一样
Future<void> _systemLocales() async {
  for (final locale in [
    'C', 'tr_TR.UTF-8', 'ar_EG.UTF-8', 'ja_JP.UTF-8', 'zh_TW.UTF-8', //
  ]) {
    await ui.quit();
    ui.env.addAll({'LC_ALL': locale, 'LANG': locale, 'LANGUAGE': ''});
    await _relaunch();
    await _open('GitHub');
    await ui.pause(500);
    await ui.shot(locale);
    await _go(4);
    await ui.pause(500);
    await ui.shot('$locale 设置');
  }
  await ui.quit();
  ['LC_ALL', 'LANG', 'LANGUAGE'].forEach(ui.env.remove);
  await _relaunch();
}

Future<void> _otherScales() async {
  final input = ui.input as WindowsInput;
  for (final (step, name) in [(1, '125%'), (3, '175%')]) {
    await ui.quit();
    await input.scale(step);
    await ui.pause(2500);
    await _relaunch();
    final over = await input.overflow();
    check(over == 0, '$name 时窗口超出可用区域 $over 像素');
    await _pages(name);
  }
  await ui.quit();
  await input.scale(0);
  await ui.pause(2500);
  await _relaunch();
}

Process? _portal;

/// Linux 上 Flutter 只从桌面的 portal 服务读字号，测试机上没有，用 dbusmock 装一个
Future<void> _textScale(int percent) async {
  if (Platform.isWindows) {
    await _run('reg', [
      'add', r'HKCU\Software\Microsoft\Accessibility', '/v', //
      'TextScaleFactor', '/t', 'REG_DWORD', '/d', '$percent', '/f',
    ]);
    return;
  }
  _portal?.kill();
  _portal = null;
  if (percent == 100) return;
  const service = 'org.freedesktop.portal.Desktop';
  const path = '/org/freedesktop/portal/desktop';
  _portal = await Process.start('/usr/bin/python3', [
    '-m', 'dbusmock', '--session', service, path, //
    'org.freedesktop.portal.Settings',
  ]);
  await ui.pause(2000);
  await _run('gdbus', [
    'call', '--session', '-d', service, '-o', path, //
    '-m', 'org.freedesktop.DBus.Mock.AddMethod',
    'org.freedesktop.portal.Settings', 'Read', 'ss', 'v',
    "if args[1] != 'text-scaling-factor': "
        "raise dbus.exceptions.DBusException('no such setting')\n"
        'ret = dbus.Double(${percent / 100}, variant_level=2)',
  ]);
}

Future<void> _largeText() async {
  await ui.quit();
  await _textScale(150);
  await _relaunch();
  final scale = (await ui.ask('info'))['textScale'];
  check(scale == 1.5, '系统字号设成 150%，应用收到的是 $scale');
  await _pages('150%字号');
  await ui.input.resize(800, 600);
  await ui.pause(600);
  await _pages('150%字号小窗口');
  for (final page in [1, 2, 3, 4]) {
    await _go(page);
    await ui.pause(400);
    for (final s in await ui.cutTexts()) {
      _cut.add('150% 字号 · 第 $page 页：$s');
    }
  }
  await ui.input.resize(1080, 740);
  await ui.quit();
  await _textScale(100);
  await _relaunch();
}

/// 磁盘满了：没存成要说清楚、不丢已经输入的内容；这时重开、改设置也不能打不开密码库
Future<void> _diskFull() async {
  final fill = File(Platform.environment['KEYSTOW_SMALL_DISK']!);
  try {
    await _whileFull(fill);
  } finally {
    // 中途失败也要腾出来，不然后面的步骤都跟着失败
    if (fill.existsSync()) fill.deleteSync();
  }
}

Future<void> _whileFull(File fill) async {
  Future<bool> failed() => _shows('Save failed');
  Future<bool> closed() async =>
      (await ui.visible({'type': 'VaultItemEditScreen'})).isEmpty;

  void fillUp() {
    final out = fill.openSync(mode: FileMode.append);
    try {
      for (final size in [1 << 20, 1 << 14, 1 << 10, 1]) {
        final block = Uint8List(size);
        try {
          while (true) {
            out.writeFromSync(block);
          }
        } on FileSystemException {
          // 换小一点的接着塞
        }
      }
    } finally {
      try {
        out.closeSync();
      } on FileSystemException {
        // 已经满了
      }
    }
    stdout.writeln('  塞了 ${fill.lengthSync()} 字节');
  }

  fillUp();
  var saved = 0;
  // 数据库里可能还有空位，多存几条大的
  for (var i = 0; i < 6; i++) {
    await _newItem('vaultEditTypeNote', 'Full $i');
    await ui.fill(field(t('vaultEditSectionNoteContent')), '写满' * 15000);
    await ui.key('ctrl+s');
    await ui.until(
      '保存有结果',
      () async => await closed() || await failed(),
      seconds: 40,
    );
    if (await failed()) break;
    saved++;
    fillUp();
  }
  await ui.shot('存不进去');
  stdout.writeln('  满了以后还存进去 $saved 条');
  check(await failed(), '磁盘满了，存了 $saved 条都没报错');
  check(!await closed(), '没存成，编辑页却关了');

  // 腾出地方，同一页直接再存
  fill.deleteSync();
  await ui.key('ctrl+s');
  await ui.gone({'type': 'VaultItemEditScreen'});
  await ui.see({'text': 'Full $saved', 'within': 'VaultItemPane'});

  // 满着的时候改设置、重开
  fillUp();
  await _theme('themeModeDark');
  await _go(1);
  await ui.quit();
  await _relaunch();
  await _intact();
  await _open('GitHub');
  await ui.key('ctrl+c');
  await ui.clipboardIs('密码', (s) => s == _github);
  await ui.shot('满着重开');
  await ui.quit();
  fill.deleteSync();
  await _relaunch();
  await _intact();
  await _theme('themeModeLight');
  await _newItem(null, 'After full');
  await _save('After full');
  await ui.quit();
  await _relaunch();
  await _open('After full');
  await _open('Full $saved');
}

/// 内存（MB）、用过的处理器时间（毫秒）
Future<(int, int)> _usage() async {
  if (Platform.isWindows) {
    final [memory, cpu] = (await _powershell(
      '\$p = Get-Process -Id ${ui.pid}; '
      '"\$(\$p.PrivateMemorySize64) \$([long]\$p.TotalProcessorTime.TotalMilliseconds)"',
    ))
        .split(' ')
        .map(int.parse)
        .toList();
    return (memory >> 20, cpu);
  }
  final status = File('/proc/${ui.pid}/status').readAsStringSync();
  final kb = RegExp(r'VmRSS:\s+(\d+)').firstMatch(status)!.group(1)!;
  final stat = File('/proc/${ui.pid}/stat').readAsStringSync();
  final fields = stat.substring(stat.lastIndexOf(')') + 2).split(' ');
  // 第 14、15 项，一格 10 毫秒
  final ticks = int.parse(fields[11]) + int.parse(fields[12]);
  return (int.parse(kb) >> 10, ticks * 10);
}

Future<void> _soak() async {
  await _startImport(_bulkCsv('Soak', 500));
  await ui.see({'contains': 'Imported 5'}, seconds: 120);
  // 导入后的自动备份在 5 秒后开始。它要是卡住了，“立即备份”会一直等它
  await ui.pause(7000);
  await _settings('desktopSectionBackup');
  await ui.tap(text(t('settingsBackupNow')));
  await ui.until(
    '导入后备份完成',
    () async =>
        await _shows(t('settingsBackupSuccess')) ||
        await _shows(t('settingsBackupUpToDate')),
    seconds: 30,
  );
  await ui.shot('导入后备份');
  final watch = Stopwatch()..start();
  final memory = <int>[];
  for (var round = 0; watch.elapsed.inMinutes < 5; round++) {
    for (final n in ['0010', '0200', '0350', '0499']) {
      await _open('Soak $n');
      await ui.key('ctrl+c');
    }
    await ui.tap(text(t('commonEdit')));
    await ui.key('Escape');
    for (final page in [2, 3, 4, 1]) {
      await _go(page);
    }
    await ui.input.wheel(30);
    await ui.pause(300);
    if (round % 3 == 2) {
      await ui.key('ctrl+l');
      await _unlock();
    }
    final (mb, _) = await _usage();
    memory.add(mb);
  }
  stdout.writeln('  ${memory.length} 轮，每轮后的内存（MB）：$memory');
  final early = memory.take(5).reduce((a, b) => a > b ? a : b);
  final late = memory.skip(memory.length - 5).reduce((a, b) => a < b ? a : b);
  check(late - early < 120, '内存从 $early 涨到 $late MB');

  // 开着不动、最小化时不该一直占处理器
  await _open('Soak 0010');
  await ui.pause(8000);
  for (final (name, before) in [
    ('开着不动', () async {}),
    ('最小化', () => ui.input.minimize()),
  ]) {
    await before();
    await ui.pause(4000);
    final (_, start) = await _usage();
    await ui.pause(20000);
    final (_, end) = await _usage();
    final percent = (end - start) / 200;
    stdout.writeln('  $name：占一个核的 ${percent.toStringAsFixed(1)}%');
    check(percent < 15, '$name 时一直占着 ${percent.toStringAsFixed(1)}% 处理器');
  }
  await ui.input.focus();
}

/// 总共占了多少。Linux 上还有 C 分配器里在用的、已经释放但没还给系统的，单位 MB
Future<String> _memory({bool collect = false}) async {
  final m = await ui.ask('memory', {'collect': collect});
  if (!Platform.isLinux) return '${m['total']}';
  final short = '${m['total']}(${m['used']}/${m['free']})';
  return collect ? '$short ${m['kinds']}' : short;
}

Future<void> _freshStart() async {
  await ui.quit();
  await _relaunch();
  await _open('Soak 0010');
}

/// 每个页面单独和密码库来回切，看是哪一个让内存涨。只打印，不判断
Future<void> _memoryByPage() async {
  for (final (page, name) in [(2, '生成器'), (3, '设备'), (4, '设置')]) {
    await _freshStart();
    final watch = Stopwatch()..start();
    final seen = [await _memory()];
    var times = 0;
    for (var part = 1; part <= 4; part++) {
      while (watch.elapsed.inSeconds < part * 20) {
        await _go(page);
        await _go(1);
        times++;
      }
      seen.add(await _memory());
    }
    stdout.writeln('  密码库和$name来回切 $times 次，每 20 秒：${seen.join('  ')}'
        '  回收后 ${await _memory(collect: true)}');
  }
}

/// 缓存填满就该停。只打印，不判断
Future<void> _memoryLongRun() async {
  await _freshStart();
  final watch = Stopwatch()..start();
  final before = await _memory(collect: true);
  final seen = [await _memory()];
  var times = 0;
  for (var part = 1; part <= 12; part++) {
    while (watch.elapsed.inSeconds < part * 30) {
      for (final page in [2, 3, 4, 1]) {
        await _go(page);
      }
      times++;
    }
    seen.add(await _memory());
  }
  stdout.writeln('  连续切页 $times 轮，开始前 $before  每 30 秒：${seen.join('  ')}'
      '  回收后 ${await _memory(collect: true)}');
}

/// 查哪些 Dart 对象没回收。只能用性能分析版（flutter build linux --profile）
final _objectSteps = <(String, Future<void> Function())>[
  ('首次启动', _firstRun),
  ('创建密码库', _createVault),
  ('自动锁定改成不锁', () => _setAutoLock('settingsTimeoutNever')),
  ('没回收的对象', _leftovers),
];

Future<void> _leftovers() async {
  final kept = <String>[];
  Future<Map<String, dynamic>> count() async =>
      (await ui.ask('objects')) as Map<String, dynamic>;
  for (final (page, name) in [(4, '设置'), (2, '生成器')]) {
    Future<void> rounds(int n) async {
      for (var i = 0; i < n; i++) {
        await _go(page);
        await _go(1);
      }
    }

    await rounds(10);
    final before = await count();
    await rounds(40);
    final after = await count();
    int more(String id, int i) =>
        ((after[id] as List)[i] as int) -
        ((before[id] as List?)?[i] as int? ?? 0);
    final total = after.keys.fold(0, (sum, id) => sum + more(id, 2));
    stdout.writeln('  密码库和$name来回切 40 次，回收后多出 ${total >> 10} KB');
    if (total < 5 << 20) continue;
    kept.add('$name多出 ${total >> 20} MB');
    String nameOf(String id) => '${(after[id] as List)[0]}';
    // 每次留下一个的，就是没销毁的页面里的东西
    final once = [
      for (final id in after.keys)
        if (more(id, 1) >= 38 && more(id, 1) <= 42) id,
    ];
    stdout.writeln('    每次留下一个的：${once.map(nameOf).join(' ')}');
    for (final id in once.where((id) => RegExp(
            r'^_?(Generator|SelectableText|EditableText|RenderEditable|FocusNode|TextInput|SemanticsOwner)')
        .hasMatch(nameOf(id)))) {
      stdout.writeln('    谁拿着 ${nameOf(id)}：');
      for (final path in (await ui.ask('holders', {'id': id})) as List) {
        stdout.writeln('      $path');
      }
    }
  }
  check(kept.isEmpty, '离开的页面还留在内存里：$kept');
}

Future<void> _noPlaintext() async {
  await ui.quit();
  final files = [
    ..._dataDir.listSync(recursive: true),
    ...ui.out.listSync().where((f) => f.path.endsWith('.log')),
  ].whereType<File>();
  final secrets = [
    _github, _master, _onlyInFile, _foreignPassword, 'Pw-10-Zq!7kd', //
    'user10@example.com', '写满写满', _totpKey,
  ].map((s) => latin1.decode(utf8.encode(s)));
  for (final f in files) {
    final content = latin1.decode(f.readAsBytesSync());
    for (final s in secrets) {
      check(!content.contains(s), '${f.path} 里能搜到明文');
    }
  }
  stdout.writeln('  查了：${files.map((f) => f.uri.pathSegments.last)}');
  if (Platform.isLinux) {
    final mode = await _run('stat', ['-c', '%a', _dataDir.path]);
    check(mode == '700', '数据文件夹的权限是 $mode，别的用户也能看');
  }
  await _relaunch();
}

/// 一条单独的系统总线，上面用 python-dbusmock 装成 logind
Future<void> _logind() async {
  const service = 'org.freedesktop.login1';
  const root = '/org/freedesktop/login1';
  const session = '$root/session/_31';
  await ui.quit();
  final address =
      'unix:path=${Directory.systemTemp.createTempSync('bus').path}/bus';
  final bus = await Process.start(
    'dbus-daemon',
    ['--session', '--nofork', '--address=$address'],
  );
  ui.env['DBUS_SYSTEM_BUS_ADDRESS'] = address;
  await ui.pause(1000);
  final mock = await Process.start(
    '/usr/bin/python3',
    ['-m', 'dbusmock', '--system', service, root, '$service.Manager'],
    environment: ui.env,
  );
  Future<void> call(String path, String method, List<String> args) => _run(
        'gdbus',
        [
          'call', '--system', '-d', service, '-o', path, //
          '-m', 'org.freedesktop.DBus.Mock.$method', ...args,
        ],
      );
  try {
    await ui.pause(2000);
    await call(root, 'AddMethod', [
      '$service.Manager', 'GetSession', 's', 'o', "ret = '$session'", //
    ]);
    await call(root, 'AddObject', [session, '$service.Session', '{}', '[]']);
    Future<void> changed(String property, bool value) =>
        call(session, 'EmitSignal', [
          'org.freedesktop.DBus.Properties', 'PropertiesChanged', 'sa{sv}as', //
          "[<'$service.Session'>, <{'$property': <$value>}>, <@as []>]",
        ]);
    Future<void> sleep(bool on) => call(root, 'EmitSignal', [
          '$service.Manager', 'PrepareForSleep', 'b', '[<$on>]', //
        ]);
    await _relaunch();
    for (final (name, begin, end) in [
      ('睡眠', () => sleep(true), () => sleep(false)),
      (
        '会话锁上',
        () => changed('LockedHint', true),
        () => changed('LockedHint', false)
      ),
      ('换用户', () => changed('Active', false), () => changed('Active', true)),
      (
        'loginctl lock-session',
        () =>
            call(session, 'EmitSignal', ['$service.Session', 'Lock', '', '[]']),
        () async {}
      ),
    ]) {
      await _open('GitHub');
      final watch = Stopwatch()..start();
      await begin();
      try {
        await ui.see({'type': 'LockScreen'}, seconds: 5);
      } on Failure {
        throw Failure('$name：没有锁定');
      }
      stdout.writeln('  $name：${watch.elapsedMilliseconds} 毫秒内锁定');
      await end();
      await _unlock();
    }
  } finally {
    ui.env.remove('DBUS_SYSTEM_BUS_ADDRESS');
    mock.kill();
    bus.kill();
  }
  await ui.quit();
  await _relaunch();
}

/// 真的按 Win+L 那样锁屏。锁屏以后截不了图、按不了键，只能问应用
Future<void> _lockWorkstation() async {
  await _open('GitHub');
  await Process.run('rundll32.exe', ['user32.dll,LockWorkStation']);
  await ui.pause(4000);
  final locked = await _powershell(
      '@(Get-Process LogonUI -ErrorAction SilentlyContinue).Count');
  stdout.writeln('  LogonUI 进程：$locked');
  final now = (await ui.find({'type': 'LockScreen'})).isNotEmpty;
  if (locked == '0') {
    ui.notes.add('这台机器没有真的锁屏，应用锁定：$now');
    return;
  }
  check(now, '系统锁屏了，密码库没有锁定');
}
