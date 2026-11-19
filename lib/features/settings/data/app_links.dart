/// 反馈方式和隐私政策（A8）。
///
/// 还没有提供，先留空；设置页对空值显示“即将提供”。填上以后设置页会直接打开，
/// 不需要改别的地方。不要在这里写猜测的网址或邮箱。
class AppLinks {
  AppLinks._();

  /// 隐私政策网页，例如 https://…/privacy。
  static const String privacyPolicyUrl = '';

  /// 反馈网页（例如问题追踪页面）。和 [feedbackEmail] 都填时优先用网页。
  static const String feedbackUrl = '';

  /// 反馈邮箱。
  static const String feedbackEmail = '';

  /// 反馈入口要打开的地址；都没填时为 null。
  static Uri? get feedbackUri {
    if (feedbackUrl.isNotEmpty) return Uri.tryParse(feedbackUrl);
    if (feedbackEmail.isNotEmpty) {
      return Uri(scheme: 'mailto', path: feedbackEmail);
    }
    return null;
  }

  /// 隐私政策要打开的地址；没填时为 null。
  static Uri? get privacyPolicyUri =>
      privacyPolicyUrl.isEmpty ? null : Uri.tryParse(privacyPolicyUrl);
}
