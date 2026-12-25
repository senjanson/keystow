import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/glass.dart';
import '../../../core/theme/glass_dialog.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 把图片裁成方形，电脑上用（image_cropper 没有电脑版）。取消时返回 null。
///
/// 图片解不开时抛异常。
Future<Uint8List?> showIconCropDialog(
  BuildContext context,
  Uint8List bytes,
) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  // 图标最终只有 256 见方，短边留到 1024 足够放大裁剪，几千万像素的原图不用全解开
  final short = math.min(descriptor.width, descriptor.height);
  final scale = math.min(1.0, 1024 / short);
  final codec = await descriptor.instantiateCodec(
    targetWidth: math.max(1, (descriptor.width * scale).round()),
    targetHeight: math.max(1, (descriptor.height * scale).round()),
  );
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();
  try {
    if (!context.mounted) return null;
    return await showDialog<Uint8List>(
      context: context,
      barrierColor: context.skin.scrim,
      builder: (_) => _IconCropDialog(image: image),
    );
  } finally {
    // 弹窗的收起动画还在画这张图
    Future<void>.delayed(const Duration(seconds: 1), image.dispose).ignore();
  }
}

class _IconCropDialog extends StatefulWidget {
  final ui.Image image;
  const _IconCropDialog({required this.image});

  @override
  State<_IconCropDialog> createState() => _IconCropDialogState();
}

class _IconCropDialogState extends State<_IconCropDialog> {
  static const double _maxZoom = 6;
  static const int _output = 512;

  /// 短边正好铺满时是 1
  double _zoom = 1;

  /// 裁剪框中心对着图片的哪一点，图片像素
  late Offset _center = Offset(
    widget.image.width / 2,
    widget.image.height / 2,
  );
  double _startZoom = 1;
  bool _saving = false;

  double get _short =>
      math.min(widget.image.width, widget.image.height).toDouble();

  /// 裁剪框在图片上框住的范围
  Rect get _source => Rect.fromCenter(
      center: _center, width: _short / _zoom, height: _short / _zoom);

  void _update({double? zoom, Offset? center}) => setState(() {
        _zoom = (zoom ?? _zoom).clamp(1, _maxZoom);
        final half = _short / _zoom / 2;
        final c = center ?? _center;
        // 框始终在图片里面，不会裁出空白
        _center = Offset(
          c.dx.clamp(half, widget.image.width - half),
          c.dy.clamp(half, widget.image.height - half),
        );
      });

  Future<void> _done() async {
    if (_saving) return;
    setState(() => _saving = true);
    final recorder = ui.PictureRecorder();
    _CropPainter(widget.image, _source)
        .paint(Canvas(recorder), Size.square(_output.toDouble()));
    final picture = recorder.endRecording();
    final cropped = await picture.toImage(_output, _output);
    picture.dispose();
    final data = await cropped.toByteData(format: ui.ImageByteFormat.png);
    cropped.dispose();
    if (mounted) Navigator.of(context).pop(data!.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final skin = context.skin;
    const icon = GlassDialogIcon.info;
    return GlassDialog(
      headerIconBg: icon.bgOf(skin),
      headerIconRadius: icon.radius,
      headerIcon: Icon(Icons.crop_rounded, size: 24, color: skin.accent),
      title: loc.vaultIconCropTitle,
      subtitle: loc.desktopCropHint,
      body: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, c) {
            // 屏幕上移动一点，图片上移动多少像素
            final perPoint = _short / _zoom / c.maxWidth;
            return Listener(
              onPointerSignal: (signal) {
                if (signal is! PointerScrollEvent) return;
                GestureBinding.instance.pointerSignalResolver.register(
                  signal,
                  (_) => _update(
                    zoom: _zoom * math.exp(-signal.scrollDelta.dy / 300),
                  ),
                );
              },
              child: MouseRegion(
                cursor: SystemMouseCursors.move,
                child: GestureDetector(
                  onScaleStart: (_) => _startZoom = _zoom,
                  onScaleUpdate: (d) => _update(
                    zoom: _startZoom * d.scale,
                    center: _center - d.focalPointDelta * perPoint,
                  ),
                  child: ClipRRect(
                    // 和图标的圆角比例一样，看得到裁完的样子
                    borderRadius: BorderRadius.circular(c.maxWidth * .28),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _CropPainter(widget.image, _source),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        GlassDialogAction(
          label: loc.commonCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        GlassDialogAction(
          label: loc.commonDone,
          emphasized: true,
          onPressed: _saving ? null : _done,
        ),
      ],
    );
  }
}

class _CropPainter extends CustomPainter {
  final ui.Image image;
  final Rect source;
  const _CropPainter(this.image, this.source);

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
        image,
        source,
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.image != image || old.source != source;
}
