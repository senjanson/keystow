import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';

/// 等到下次解锁后再给用户看的提示。
///
/// 导入这类耗时操作进行到一半时密码库被锁定，发起它的页面已经销毁，结果没有地方
/// 展示。把提示存在这里，解锁后由密码库列表页读出来展示一次。
typedef PostUnlockNotice = String Function(AppLocalizations loc);

final postUnlockNoticeProvider =
    StateProvider<PostUnlockNotice?>((ref) => null);
