import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../layout/duo_layout.dart';
import '../theme/app_skin.dart';
import '../theme/keys/key_shape.dart';
import 'session_manager.dart';

/// 锁屏和后台遮挡共用的底色：浅色朱红，深色深紫。
Color lockGround(Brightness b) =>
    b == Brightness.dark ? const Color(0xFF15131D) : const Color(0xFFF2482B);

/// iPhone Duo 展开后锁屏右页的底色，两种模式都是深色。
Color lockPage(Brightness b) =>
    b == Brightness.dark ? const Color(0xFF211E2C) : const Color(0xFF1E0A06);

/// iOS 离开前台时盖住已解锁的内容，避免密码出现在系统任务切换器的缩略图里。
///
/// 必须在 inactive 时盖上：进入 hidden 和 paused 后框架不再出帧，setState 画不出来。
/// 所以这个办法只适合 iOS。Android 和 macOS 失去焦点也会进入 inactive（比如分屏），
/// 这时窗口还开着，用户正需要看着它操作；Android 的缩略图由 MainActivity 处理。
/// 未解锁时屏幕上没有敏感内容，不盖，免得 Face ID 弹窗时闪烁。
class PrivacyShield extends ConsumerStatefulWidget {
  final Widget child;

  const PrivacyShield({super.key, required this.child});

  @override
  ConsumerState<PrivacyShield> createState() => _PrivacyShieldState();
}

class _PrivacyShieldState extends ConsumerState<PrivacyShield>
    with WidgetsBindingObserver {
  bool _inBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inBackground = defaultTargetPlatform == TargetPlatform.iOS &&
        state != AppLifecycleState.resumed &&
        state != AppLifecycleState.detached;
    if (inBackground != _inBackground) {
      setState(() => _inBackground = inBackground);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = ref.watch(vaultStatusProvider) == VaultStatus.unlocked;
    final brightness = context.skin.brightness;
    final logo = Center(
      child: CustomPaint(
        size: const Size.square(132),
        painter: _LogoPainter(dark: brightness == Brightness.dark),
      ),
    );
    final duo = DuoLayout.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_inBackground && unlocked)
          // 在 MaterialApp.builder 里，能拿到当前皮肤
          ColoredBox(
            key: const ValueKey('privacy-shield'),
            color: lockGround(brightness),
            // 正中间是折痕：展开时和锁屏一样分两页，钥匙放左页；半开立着时放上半屏
            child: duo.isBook
                ? BookPages(
                    start: logo,
                    end: const SizedBox.expand(),
                    endColor: lockPage(brightness),
                  )
                : duo.isLaptop
                    ? LaptopPages(top: logo, bottom: const SizedBox.expand())
                    : logo,
          ),
      ],
    );
  }
}

/// 应用图标上的那把钥匙。底色和图标相同，不用再画图标的圆角方块。
class _LogoPainter extends CustomPainter {
  final bool dark;
  const _LogoPainter({required this.dark});

  static final _key =
      KeyShape.build(KeyBow.ring, 'icon7', length: 138, chunky: true);

  @override
  void paint(Canvas canvas, Size size) {
    final shade = dark ? const Color(0xFFD43A1E) : const Color(0xFF120605);
    // 数值来自设计稿 200×200 的图标画布
    canvas
      ..save()
      ..scale(size.width / 200)
      ..translate(70, 70)
      ..rotate(-math.pi / 4)
      ..scale(.86)
      ..drawPath(
        _key.body.shift(const Offset(1, 14)),
        Paint()..color = Color.fromRGBO(0, 0, 0, dark ? .5 : .2),
      )
      ..drawPath(
        _key.body,
        Paint()
          ..color = dark ? const Color(0xFFFF6A4C) : const Color(0xFF2A1512),
      )
      ..drawPath(_key.shade, Paint()..color = shade)
      ..save()
      ..clipPath(_key.body)
      ..drawRect(
        const Rect.fromLTRB(-1.4, -90, 0, 260),
        Paint()..color = const Color(0x73FFFFFF),
      )
      ..restore()
      ..drawPath(
        _key.holes,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = shade.withValues(alpha: .55),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.dark != dark;
}
