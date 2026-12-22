import 'package:otp/otp.dart';

/// 一个 TOTP 配置：密钥加算法、位数、周期。
///
/// 条目里的 totp 字段有两种存法：纯 Base32 密钥（默认 SHA1/6 位/30 秒），或完整的
/// `otpauth://totp/...` URI。Bitwarden 导出的是后者，非默认参数也只能靠后者保留。
class TotpConfig {
  final String secret;
  final Algorithm algorithm;
  final int digits;
  final int period;

  const TotpConfig({
    required this.secret,
    this.algorithm = Algorithm.SHA1,
    this.digits = 6,
    this.period = 30,
  });

  bool get isDefault =>
      algorithm == Algorithm.SHA1 && digits == 6 && period == 30;

  /// 解析保存的值或扫码结果。格式不对、参数不支持时返回 null，不会算出错误的验证码。
  static TotpConfig? tryParse(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    try {
      final config = value.toLowerCase().startsWith('otpauth:')
          ? _fromUri(value)
          : TotpConfig(secret: _normalizeSecret(value));
      if (config == null || !_isCompleteBase32(config.secret)) return null;
      // 密钥不是合法 Base32 时这里会抛异常
      config.generate(0);
      return config;
    } catch (_) {
      return null;
    }
  }

  /// 把扫码结果转成要保存的值：默认参数只存密钥，否则存完整 URI。
  /// 无法解析时返回 null。
  static String? storageValueFor(String raw) {
    final config = tryParse(raw);
    if (config == null) return null;
    return config.isDefault ? config.secret : raw.trim();
  }

  static TotpConfig? _fromUri(String value) {
    final uri = Uri.parse(value);
    if (uri.host.toLowerCase() != 'totp') return null;

    final params = uri.queryParameters;
    final secret = params['secret'];
    if (secret == null || secret.trim().isEmpty) return null;

    final algorithm = switch (params['algorithm']?.toUpperCase()) {
      null || 'SHA1' => Algorithm.SHA1,
      'SHA256' => Algorithm.SHA256,
      'SHA512' => Algorithm.SHA512,
      _ => null,
    };
    if (algorithm == null) return null;

    final digits = int.tryParse(params['digits'] ?? '6');
    if (digits == null || digits < 1 || digits > 10) return null;

    final period = int.tryParse(params['period'] ?? '30');
    if (period == null || period <= 0) return null;

    return TotpConfig(
      secret: _normalizeSecret(secret),
      algorithm: algorithm,
      digits: digits,
      period: period,
    );
  }

  static String _normalizeSecret(String secret) =>
      secret.replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();

  /// base32 库遇到这些情况不报错，会算出看起来正常的假验证码：长度不对时丢掉结尾的字符
  /// （全丢光就成了空密钥）；补位的 `=` 夹在中间时只解到第一个 `=`。
  static bool _isCompleteBase32(String secret) {
    final bare = secret.replaceFirst(RegExp(r'=+$'), '');
    return bare.isNotEmpty &&
        !bare.contains('=') &&
        !const {1, 3, 6}.contains(bare.length % 8);
  }

  /// 计算 [nowMs] 时刻的验证码。
  String generate(int nowMs) => OTP.generateTOTPCodeString(
        secret,
        nowMs,
        length: digits,
        interval: period,
        algorithm: algorithm,
        isGoogle: true,
      );

  /// 当前验证码还能用多少秒。
  int secondsLeft(int nowMs) => period - ((nowMs ~/ 1000) % period);
}
