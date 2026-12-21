/// 反馈方式和隐私政策（A8）。
///
/// 网页在公开仓库 senjanson/keystow-support 的 GitHub Pages 上（页面顶部可切中英文），
/// 反馈走这个仓库的 Issues。留空的项设置页显示“即将提供”。
class AppLinks {
  AppLinks._();

  /// 隐私政策网页，例如 https://…/privacy。
  static const String privacyPolicyUrl =
      'https://senjanson.github.io/keystow-support/privacy.html';

  /// 反馈网页（例如问题追踪页面）。和 [feedbackEmail] 都填时优先用网页。
  static const String feedbackUrl =
      'https://github.com/senjanson/keystow-support/issues';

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
