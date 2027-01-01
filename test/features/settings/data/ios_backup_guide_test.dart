import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/features/settings/data/ios_backup_guide.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final start = DateTime(2027, 1, 1);
  var items = 0;
  Future<int> count() async => items;
  Future<bool> due(Duration after) =>
      IosBackupGuide.shouldShow(itemCount: count, now: start.add(after));
  Future<void> later(Duration after) =>
      IosBackupGuide.postpone(itemCount: count, now: start.add(after));

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    items = 2;
  });

  test('第一次要弹；点“稍后再说”后过一周再提醒一次，之后不再提醒', () async {
    expect(await due(Duration.zero), isTrue);
    await later(Duration.zero);
    expect(await due(const Duration(days: 6)), isFalse);
    expect(await due(const Duration(days: 7)), isTrue);
    await IosBackupGuide.willShow();
    await later(const Duration(days: 7));
    items = 50;
    expect(await due(const Duration(days: 100)), isFalse);
  });

  test('再提醒的那次选了文件夹又取消，也不再提醒；第一次取消的下次还弹', () async {
    await IosBackupGuide.willShow();
    expect(await due(Duration.zero), isTrue);
    await later(Duration.zero);
    expect(await due(const Duration(days: 7)), isTrue);
    await IosBackupGuide.willShow();
    expect(await due(const Duration(days: 8)), isFalse);
  });

  test('不到一周但存满十条，也提醒', () async {
    await later(Duration.zero);
    items = 9;
    expect(await due(const Duration(days: 1)), isFalse);
    items = 10;
    expect(await due(const Duration(days: 1)), isTrue);
  });

  test('点的时候已经满十条，只按一周算', () async {
    items = 30;
    await later(Duration.zero);
    expect(await due(const Duration(hours: 1)), isFalse);
    expect(await due(const Duration(days: 7)), isTrue);
  });

  test('旧版本点过的没记时间，从更新后第一次打开算起', () async {
    SharedPreferences.setMockInitialValues({IosBackupGuide.shownKey: true});
    expect(await due(Duration.zero), isFalse);
    expect(await due(const Duration(days: 6)), isFalse);
    expect(await due(const Duration(days: 7)), isTrue);
  });

  test('设置好备份后，以后自己停用也不提醒', () async {
    await IosBackupGuide.finish();
    expect(await due(const Duration(days: 30)), isFalse);
  });

  test('系统时间改早了，从改后的时间重新算', () async {
    await later(const Duration(days: 365));
    expect(await due(Duration.zero), isFalse);
    expect(await due(const Duration(days: 7)), isTrue);
  });
}
