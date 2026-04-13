import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../auth/providers/auth_provider.dart';
import '../../../core/security/biometric_service.dart';
import '../../categories/providers/category_provider.dart';
import '../../vault/providers/vault_providers.dart';
import '../data/auto_backup_service.dart';
import '../data/backup_service.dart';
import '../data/bitwarden_importer.dart';
import '../data/cloud_backup_service.dart';
import '../data/csv_exporter.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _biometricAvailable = false;
  String _selectedTimeout = '30';
  String? _autoBackupDir;
  bool _iCloudEnabled = false;
  bool _gDriveEnabled = false;
  bool _autoBackupConfigured = !Platform.isIOS;
  String _appVersion = '…';

  static const _timeoutOptions = [
    ('30', '30 秒'),
    ('60', '1 分钟'),
    ('300', '5 分钟'),
    ('900', '15 分钟'),
    ('0', '不锁定'),
  ];

  @override
  void initState() {
    super.initState();
    BiometricService.isAvailable().then(
      (v) => mounted ? setState(() => _biometricAvailable = v) : null,
    );
    PackageInfo.fromPlatform().then(
      (info) => mounted
          ? setState(() => _appVersion = '${info.version}+${info.buildNumber}')
          : null,
    );
    _loadTimeout();
    _loadAutoBackupDir();
    _loadCloudSettings();
  }

  Future<void> _loadCloudSettings() async {
    final iCloud = CloudBackupService.isICloudAvailable
        ? await CloudBackupService.isICloudEnabled()
        : false;
    final gDrive = await CloudBackupService.isGDriveEnabled();
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _iCloudEnabled = iCloud;
        _gDriveEnabled = gDrive;
        _autoBackupConfigured = configured;
      });
    }
  }

  Future<void> _toggleICloud(bool value) async {
    if (value) {
      final ok = await CloudBackupService.verifyICloudAvailable();
      if (!ok) {
        if (mounted) {
          _showSnack('iCloud 当前不可用，请先确认系统已登录 iCloud Drive');
        }
        return;
      }
    }
    await CloudBackupService.setICloudEnabled(value);
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _iCloudEnabled = value;
        _autoBackupConfigured = configured;
      });
      _showSnack(
        value
            ? 'iCloud Drive 备份已开启'
            : (Platform.isIOS && !configured
                ? 'iCloud Drive 备份已关闭，iOS 自动备份现已暂停'
                : 'iCloud Drive 备份已关闭'),
      );
    }
  }

  Future<void> _toggleGDrive(bool value) async {
    if (value) {
      // 开启前先登录
      final ok = await CloudBackupService.signInGoogle();
      if (!ok) {
        if (mounted) _showSnack('Google 登录失败，请重试');
        return;
      }
    } else {
      await CloudBackupService.signOutGoogle();
    }
    await CloudBackupService.setGDriveEnabled(value);
    if (mounted) {
      setState(() => _gDriveEnabled = value);
      _showSnack(value ? 'Google Drive 备份已开启' : 'Google Drive 备份已关闭');
    }
  }

  String? _defaultBackupDir;
  bool _autoBackupDirInsideSandbox = false;

  Future<void> _loadAutoBackupDir() async {
    final dir = await AutoBackupService.getBackupDirectory();
    final defaultDir = await AutoBackupService.getDefaultBackupDirectory();
    final insideSandbox =
        dir != null ? await AutoBackupService.isInsideSandbox(dir) : false;
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = dir;
        _defaultBackupDir = defaultDir;
        _autoBackupDirInsideSandbox = insideSandbox;
        _autoBackupConfigured = configured;
      });
    }
  }

  Future<void> _pickAutoBackupDir() async {
    // iOS：走原生 UIDocumentPickerViewController，并持久化 security-scoped bookmark。
    // Flutter 的 file_picker 在 iOS 上返回的路径即便看起来有效，dart:io 也无法
    // 在没有 startAccessingSecurityScopedResource 的前提下写入，必须由原生侧处理。
    if (Platform.isIOS) {
      final displayName = await AutoBackupService.iosPickBackupDirectory();
      if (displayName == null) return;
      final configured = await AutoBackupService.isAutoBackupConfigured();
      if (mounted) {
        setState(() {
          _autoBackupDir = displayName;
          _autoBackupDirInsideSandbox = false;
          _autoBackupConfigured = configured;
        });
      }
      _showSnack('已设置自动备份目录，iOS 自动备份已启用');
      return;
    }

    final picked = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择自动备份目录',
      initialDirectory: _autoBackupDir ?? _defaultBackupDir,
    );
    if (picked == null) return;

    // 检查是否在 APP 沙盒内，若是则警告用户该位置卸载后会丢失
    final insideSandbox = await AutoBackupService.isInsideSandbox(picked);
    if (insideSandbox && mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('警告：目录位于 APP 沙盒内'),
          content: const Text(
            '你选择的目录位于当前 APP 的沙盒范围内，卸载或重装 APP 时系统会一并删除'
            '其中的所有备份文件，导致备份永久丢失。\n\n'
            '建议选择一个 APP 之外的目录，例如：\n'
            '• macOS：~/Documents、外接硬盘、iCloud Drive\n'
            '• Android：Downloads、Documents、SD 卡中的公开目录\n'
            '• iOS：通过"文件"App 选择 iCloud Drive 或"我的 iPhone"下的外部文件夹\n\n'
            '仍要使用此目录吗？',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('仍然使用'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await AutoBackupService.setBackupDirectory(picked);
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = picked;
        _autoBackupDirInsideSandbox = insideSandbox;
        _autoBackupConfigured = configured;
      });
    }
    _showSnack(
      Platform.isIOS && configured ? '已设置自动备份目录，iOS 自动备份已启用' : '已设置自动备份目录',
    );
  }

  Future<void> _clearAutoBackupDir() async {
    await AutoBackupService.setBackupDirectory(null);
    final configured = await AutoBackupService.isAutoBackupConfigured();
    if (mounted) {
      setState(() {
        _autoBackupDir = null;
        _autoBackupDirInsideSandbox = false;
        _autoBackupConfigured = configured;
      });
    }
    _showSnack(
      Platform.isIOS && !configured
          ? '已恢复默认目录，iOS 自动备份现需重新完成安全配置'
          : '已恢复默认备份目录',
    );
  }

  Future<void> _showIosAutoBackupSetupDialog() async {
    if (!Platform.isIOS) return;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('开启 iOS 自动备份'),
        content: const Text(
          '为了避免卸载或重装 APP 后默认文稿目录被系统清理，'
          'iOS 自动备份在首次启用前必须先完成安全配置。\n\n'
          '请选择以下任一方式：\n'
          '1. 选择一个 APP 沙盒外目录（推荐 iCloud Drive）\n'
          '2. 开启 iCloud Drive 云备份',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('稍后再说'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'icloud'),
            child: const Text('开启 iCloud'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'dir'),
            child: const Text('选择目录'),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'icloud') {
      await _toggleICloud(true);
      return;
    }
    await _pickAutoBackupDir();
  }

  Future<void> _triggerAutoBackupNow() async {
    final manager = ref.read(sessionManagerProvider);
    final fieldKey = manager.fieldKey;
    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (fieldKey == null || repo == null || categoryRepo == null) {
      _showSnack('请先解锁密码库');
      return;
    }
    if (Platform.isIOS && !_autoBackupConfigured) {
      await _showIosAutoBackupSetupDialog();
      return;
    }
    final ok = await AutoBackupService.backupNow(repo, categoryRepo, fieldKey);
    if (mounted) {
      _showSnack(ok ? '备份完成' : '备份失败，请检查目录权限或云端连接');
    }
  }

  Future<void> _loadTimeout() async {
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return;
    final value = await db.getSetting('lockTimeout');
    if (mounted) setState(() => _selectedTimeout = value ?? '30');
  }

  Future<void> _saveTimeout(String value) async {
    final db = ref.read(sessionManagerProvider).database;
    if (db == null) return;
    await db.setSetting('lockTimeout', value);
    setState(() => _selectedTimeout = value);
  }

  Future<void> _showChangeMasterPasswordDialog() async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        var submitting = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: const Text('修改主密码'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: oldCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: '当前密码'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? '请输入当前密码' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: '新密码'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return '请输入新密码';
                      if (v.length < 8) return '密码至少 8 位';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: '确认新密码'),
                    validator: (v) => v != newCtrl.text ? '两次输入不一致' : null,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: submitting ? null : () => Navigator.pop(ctx),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: submitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() => submitting = true);
                        try {
                          await ref
                              .read(vaultStatusProvider.notifier)
                              .changeMasterPassword(
                                oldCtrl.text,
                                newCtrl.text,
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('主密码已修改')),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => submitting = false);
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceAll('Exception: ', ''),
                                ),
                              ),
                            );
                          }
                        }
                      },
                child: submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('确认'),
              ),
            ],
          ),
        );
      },
    );

    oldCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  // ── 导出 CSV ──────────────────────────────────────────────────────

  Future<void> _exportCsv() async {
    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack('请先解锁密码库');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导出明文 CSV'),
        content: const Text(
          'CSV 文件将包含所有明文密码（含账号、密码、TOTP 密钥）。\n\n'
          '请仅在安全环境下操作，导出后及时删除文件，'
          '不要通过不安全渠道传输。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('继续导出'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    File? file;
    try {
      final csv = await CsvExporter.generate(repo);
      final dir = await getTemporaryDirectory();
      // 文件名含微秒，避免连续两次导出互相覆盖
      final ts = DateTime.now().microsecondsSinceEpoch;
      file = File('${dir.path}/passwords_export_$ts.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: '密码库 CSV 导出',
      );
    } catch (e) {
      if (mounted) _showSnack('导出失败：$e');
    } finally {
      // 明文 CSV 必须立即清理临时文件，避免残留
      if (file != null && await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }
  }

  // ── 导出备份 ─────────────────────────────────────────────────────

  Future<void> _exportBackup() async {
    final manager = ref.read(sessionManagerProvider);
    final fieldKey = manager.fieldKey;
    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);

    if (fieldKey == null || repo == null || categoryRepo == null) {
      _showSnack('请先解锁密码库');
      return;
    }

    try {
      await BackupService.export(repo, categoryRepo, fieldKey);
    } catch (e) {
      if (mounted) _showSnack('导出失败：$e');
    }
  }

  // ── 导入备份 ─────────────────────────────────────────────────────

  Future<void> _importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final bytes = result.files.first.bytes;
    if (bytes == null) {
      _showSnack('无法读取文件');
      return;
    }

    if (!mounted) return;
    // 让用户明确选择导入语义，避免误以为追加导入是恢复
    final mode = await showDialog<BackupImportMode>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('选择导入方式'),
        content: const Text(
          '覆盖恢复：备份中存在的条目会用备份内容覆盖当前数据，'
          '当前库独有的条目保留。\n\n'
          '追加合并：仅导入当前库不存在的条目，已存在的条目跳过。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, BackupImportMode.merge),
            child: const Text('追加合并'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, BackupImportMode.overwrite),
            child: const Text('覆盖恢复'),
          ),
        ],
      ),
    );
    if (mode == null) return;

    if (!mounted) return;
    final password = await _askPassword(title: '输入备份时的主密码');
    if (password == null) return;

    final repo = ref.read(vaultRepositoryProvider);
    final categoryRepo = ref.read(categoryRepositoryProvider);
    if (repo == null || categoryRepo == null) {
      _showSnack('请先解锁密码库');
      return;
    }

    try {
      final importResult = await BackupService.import(
        bytes,
        password,
        repo,
        categoryRepo,
        mode: mode,
      );
      if (mounted) {
        final parts = <String>[
          '新增 ${importResult.imported} 条',
          if (importResult.replaced > 0) '覆盖 ${importResult.replaced} 条',
          if (importResult.skipped > 0) '跳过 ${importResult.skipped} 条',
          if (importResult.errors.isNotEmpty)
            '失败 ${importResult.errors.length} 条',
        ];
        _showSnack('恢复备份完成：${parts.join('，')}');
      }
    } catch (e) {
      if (mounted) {
        _showSnack(e.toString().replaceAll('Exception: ', ''));
      }
    }
  }

  // ── 导入 Bitwarden CSV ───────────────────────────────────────────

  Future<void> _importBitwardenCsv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final bytes = result.files.first.bytes;
    if (bytes == null) {
      _showSnack('无法读取文件');
      return;
    }
    final csvContent = utf8.decode(bytes);

    final repo = ref.read(vaultRepositoryProvider);
    if (repo == null) {
      _showSnack('请先解锁密码库');
      return;
    }

    // Task 13：显示进度对话框
    final progress = ValueNotifier<(int, int)>((0, 0));

    // 先启动导入 Future（执行到第一个 await 时会暂停，让 showDialog 先运行）
    final importFuture = BwImporter.importCsv(
      csvContent,
      repo,
      onProgress: (cur, tot) => progress.value = (cur, tot),
    );

    if (mounted) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('正在导入…'),
            content: ValueListenableBuilder<(int, int)>(
              valueListenable: progress,
              builder: (_, p, __) {
                final (cur, tot) = p;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(
                      value: tot > 0 ? cur / tot : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tot > 0 ? '$cur / $tot 条' : '正在分析文件…',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    }

    ImportResult importResult;
    try {
      importResult = await importFuture;
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      progress.dispose();
      if (mounted) _showSnack('导入失败：$e');
      return;
    }

    if (mounted) Navigator.of(context).pop();
    progress.dispose();

    if (mounted) {
      final msg = StringBuffer('已导入 ${importResult.imported} 条');
      if (importResult.skipped > 0) msg.write('，跳过 ${importResult.skipped} 条');
      if (importResult.errors.isNotEmpty) {
        msg.write('，失败 ${importResult.errors.length} 条');
      }
      _showSnack(msg.toString(), duration: const Duration(seconds: 4));
    }
  }

  // ── 工具方法 ──────────────────────────────────────────────────────

  Future<String?> _askPassword({required String title}) async {
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(labelText: '主密码'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return (result == null || result.isEmpty) ? null : result;
  }

  void _showSnack(String msg, {Duration? duration}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: duration ?? const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          const _SectionHeader('安全'),
          ListTile(
            title: const Text('自动锁定时间'),
            leading: const Icon(Icons.lock_clock),
            trailing: DropdownButton<String>(
              value: _selectedTimeout,
              underline: const SizedBox.shrink(),
              items: _timeoutOptions
                  .map(
                    (e) => DropdownMenuItem(value: e.$1, child: Text(e.$2)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) _saveTimeout(v);
              },
            ),
          ),
          ListTile(
            title: const Text('密码库健康报告'),
            leading: const Icon(Icons.health_and_safety_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/health'),
          ),
          ListTile(
            title: const Text('修改主密码'),
            leading: const Icon(Icons.password),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showChangeMasterPasswordDialog,
          ),
          if (_biometricAvailable)
            ListTile(
              title: const Text('重新绑定生物识别'),
              leading: const Icon(Icons.fingerprint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final ok = await BiometricService.authenticate();
                if (ok) {
                  await ref
                      .read(vaultStatusProvider.notifier)
                      .saveBiometricKey();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('生物识别已绑定')),
                    );
                  }
                }
              },
            ),
          const Divider(),
          const _SectionHeader('自动备份'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              Platform.isIOS && !_autoBackupConfigured
                  ? 'iOS 自动备份尚未启用。首次启用时，必须先选择一个 APP 沙盒外目录，'
                      '或开启 iCloud Drive 备份；否则自动备份不会执行。'
                  : _autoBackupDir == null
                      ? (Platform.isAndroid
                          ? '未手动配置目录时，自动备份会默认写入系统 Downloads 下的'
                              '"PasswordVault Backups" 目录；已生成的备份文件不会随卸载 APP 一起删除。'
                              '建议同时开启云备份，进一步防止设备损坏或丢失。'
                          : Platform.isIOS
                              ? 'iOS 上本地自动备份必须通过系统"文件"App 选择一个外部目录，'
                                  '当前仅开启了云备份；若云服务异常将没有本地副本，'
                                  '强烈建议再选择一个外部目录做双保险。'
                              : '未手动配置目录时，备份会写入默认位置。该位置在当前平台可访问，'
                                  '建议同时开启云备份，或选择一个 APP 之外的目录长期保存。')
                      : (_autoBackupDirInsideSandbox
                          ? '⚠️ 当前备份目录位于 APP 沙盒内，卸载或重装 APP 会导致备份全部丢失，'
                              '强烈建议尽快切换到沙盒以外的目录或开启云备份。'
                          : '当前使用自定义目录。'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ((Platform.isIOS && !_autoBackupConfigured) ||
                            (_autoBackupDir != null &&
                                _autoBackupDirInsideSandbox))
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          if (Platform.isIOS && !_autoBackupConfigured)
            ListTile(
              title: const Text('完成自动备份安全配置'),
              subtitle: const Text('选择外部目录或开启 iCloud Drive 后才会启用'),
              leading: const Icon(Icons.shield_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showIosAutoBackupSetupDialog,
            ),
          ListTile(
            title: const Text('备份目录'),
            subtitle: Text(
              _autoBackupDir ??
                  (Platform.isIOS
                      ? (_autoBackupConfigured
                          ? '未选择本地目录（当前仅云备份生效）'
                          : '未配置（需先选择外部目录或开启 iCloud）')
                      : _defaultBackupDir != null
                          ? '默认：$_defaultBackupDir'
                          : '加载中…'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            leading: const Icon(Icons.folder_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickAutoBackupDir,
          ),
          ListTile(
            title: const Text('立即备份'),
            leading: const Icon(Icons.backup),
            trailing: const Icon(Icons.chevron_right),
            onTap: _triggerAutoBackupNow,
          ),
          if (_autoBackupDir != null)
            ListTile(
              title: const Text('恢复默认目录'),
              leading: const Icon(Icons.restart_alt),
              onTap: _clearAutoBackupDir,
            ),
          const Divider(),
          const _SectionHeader('云备份'),
          if (CloudBackupService.isICloudAvailable)
            SwitchListTile(
              title: const Text('iCloud Drive'),
              subtitle: const Text('自动同步加密备份到 iCloud'),
              secondary: const Icon(Icons.cloud_outlined),
              value: _iCloudEnabled,
              onChanged: (v) => _toggleICloud(v),
            ),
          SwitchListTile(
            title: const Text('Google Drive'),
            subtitle: Text(_gDriveEnabled ? '已连接' : '需要登录 Google 账号'),
            secondary: const Icon(Icons.add_to_drive_outlined),
            value: _gDriveEnabled,
            onChanged: (v) => _toggleGDrive(v),
          ),
          if (!CloudBackupService.isICloudAvailable && !_gDriveEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '开启后，每次数据变更会自动将加密备份上传到云端，防止设备丢失导致数据丢失。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const Divider(),
          const _SectionHeader('数据管理'),
          ListTile(
            title: const Text('导出加密备份'),
            subtitle: const Text('用主密码保护，可跨设备恢复'),
            leading: const Icon(Icons.backup_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: _exportBackup,
          ),
          ListTile(
            title: const Text('导入备份'),
            subtitle: const Text('从 .pvbak 文件恢复密码库'),
            leading: const Icon(Icons.restore_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: _importBackup,
          ),
          ListTile(
            title: const Text('导入 Bitwarden CSV'),
            subtitle: const Text('从 Bitwarden 导出的 CSV 文件导入'),
            leading: const Icon(Icons.upload_file_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: _importBitwardenCsv,
          ),
          ListTile(
            title: const Text('导出为 CSV'),
            subtitle: const Text('明文导出，用于迁移到其他密码管理器'),
            leading: const Icon(Icons.table_rows_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: _exportCsv,
          ),
          const Divider(),
          const _SectionHeader('关于'),
          ListTile(
            title: const Text('版本'),
            leading: const Icon(Icons.info_outline),
            trailing: Text(_appVersion),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(
          title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      );
}
