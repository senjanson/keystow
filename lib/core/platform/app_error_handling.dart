import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../locale/locale_matcher.dart';
import '../locale/user_error.dart';

/// 全局错误兜底（B5）：未捕获的异常只进日志，不接第三方上报；release 下界面出错时
/// 显示本地化的友好提示，不显示 Flutter 默认的灰块或红屏里的原始异常。
///
/// 在 `main()` 里 `runApp` 之前调用。[release] 只供测试覆盖。
void installGlobalErrorHandlers({bool release = kReleaseMode}) {
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    logUserError(details.exception, details.stack, 'flutter');
    // debug 下保留框架的控制台输出（含出错的 widget 信息），方便排查
    if (!release) previousOnError?.call(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    logUserError(error, stack, 'uncaught');
    // 已记录，不再交给引擎当作致命错误处理
    return true;
  };

  if (release) {
    ErrorWidget.builder = (details) => const FriendlyErrorWidget();
  }
}

/// 替代默认 ErrorWidget 的友好提示。可能出现在任何位置、任何尺寸，也可能在
/// MaterialApp 之外（没有 Directionality 和本地化），所以只用最基础的 widget。
class FriendlyErrorWidget extends StatelessWidget {
  const FriendlyErrorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        _fallbackLocalizations();
    final content = Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 32,
                  color: Color(0x73000000),
                ),
                const SizedBox(height: 10),
                Text(
                  loc.appErrorTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111111),
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  loc.appErrorBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: Color(0x8C000000),
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final box = ColoredBox(color: const Color(0xFFF5F5F7), child: content);
    if (Directionality.maybeOf(context) != null) return box;
    return Directionality(textDirection: TextDirection.ltr, child: box);
  }

  /// 树上还没有本地化时按系统语言取文案
  static AppLocalizations _fallbackLocalizations() {
    return lookupAppLocalizations(matchLocale(
      PlatformDispatcher.instance.locales,
      AppLocalizations.supportedLocales,
    ));
  }
}
