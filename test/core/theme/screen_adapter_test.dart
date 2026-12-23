import 'dart:async';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_vault/core/theme/screen_adapter.dart';

/// 这里用真实的 [ScreenAdapter] binding，事件从引擎回调
/// `onPointerDataPacket` 进入，走完整的转换、命中和分发流程。
/// flutter_tester 的窗口是 2400x1800、dpr 3，逻辑宽度 800，通过调整
/// [ScreenAdapter.designWidth] 模拟不同的 scale。
void main() {
  late WidgetsBinding binding;
  var frameTime = Duration.zero;

  FlutterView view() => binding.platformDispatcher.implicitView!;

  void pumpFrame() {
    frameTime += const Duration(milliseconds: 16);
    binding.handleBeginFrame(frameTime);
    binding.handleDrawFrame();
  }

  void pumpTree(Widget tree) {
    binding.attachRootWidget(binding.wrapWithDefaultView(tree));
    pumpFrame();
  }

  void useScale(double scale) {
    ScreenAdapter.designWidth = 800 / scale;
    ScreenAdapter.maxScale = 3;
    ScreenAdapter.minScale = 0.5;
    binding.platformDispatcher.onMetricsChanged!();
  }

  double renderDpr() => view().devicePixelRatio * ScreenAdapter.scaleFor(800);

  /// 渲染坐标系里的位置和距离换算成引擎上报的物理像素。
  double toPhysical(double logical) => logical * renderDpr();

  PointerData pointer(
    PointerChange change,
    Offset position, {
    Offset delta = Offset.zero,
    int id = 1,
    PointerDeviceKind kind = PointerDeviceKind.touch,
    double panX = 0,
    double panY = 0,
    double panDeltaX = 0,
    double panDeltaY = 0,
  }) {
    return PointerData(
      viewId: view().viewId,
      change: change,
      kind: kind,
      pointerIdentifier: id,
      physicalX: toPhysical(position.dx),
      physicalY: toPhysical(position.dy),
      physicalDeltaX: toPhysical(delta.dx),
      physicalDeltaY: toPhysical(delta.dy),
      panX: toPhysical(panX),
      panY: toPhysical(panY),
      panDeltaX: toPhysical(panDeltaX),
      panDeltaY: toPhysical(panDeltaY),
    );
  }

  void send(List<PointerData> data) {
    binding.platformDispatcher.onPointerDataPacket!(
      PointerDataPacket(data: data),
    );
  }

  /// (100, 200) 处放一个 50x50 的目标。
  Widget targetAt100x200({Key? key, required Widget target}) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Positioned(
            left: 100,
            top: 200,
            width: 50,
            height: 50,
            child: KeyedSubtree(key: key, child: target),
          ),
        ],
      ),
    );
  }

  setUpAll(() {
    // 真实 binding 初始化时会调用 flutter_tester 没有实现的平台方法。
    runZonedGuarded(
      () => binding = ScreenAdapter.ensureInitialized(),
      (error, stack) {
        if (error is! MissingPluginException) {
          Error.throwWithStackTrace(error, stack);
        }
      },
    );
  });

  tearDown(() {
    pumpTree(const SizedBox.shrink());
    ScreenAdapter.designWidth = 402;
    ScreenAdapter.maxScale = 1.4;
    ScreenAdapter.minScale = 0.85;
    binding.platformDispatcher.onMetricsChanged!();
    pumpFrame();
  });

  for (final scale in const [0.96, 1.0, 1.147, 1.4]) {
    group('scale $scale', () {
      setUp(() => useScale(scale));

      test('渲染尺寸按 scale 缩放', () {
        pumpTree(const SizedBox.shrink());

        final renderView = binding.renderViews.first;
        expect(
          renderView.configuration.devicePixelRatio,
          moreOrLessEquals(3 * scale),
        );
        expect(renderView.size.width, moreOrLessEquals(800 / scale));
      });

      test('按下命中目标，position 和 localPosition 都在渲染坐标系', () {
        final key = GlobalKey();
        final downs = <PointerDownEvent>[];
        pumpTree(
          targetAt100x200(
            key: key,
            target: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: downs.add,
            ),
          ),
        );

        const finger = Offset(110, 210);
        send([
          pointer(PointerChange.down, finger),
          pointer(PointerChange.up, finger),
        ]);

        expect(downs, hasLength(1));
        final event = downs.single;
        expect(event.position, offsetMoreOrLessEquals(finger));
        expect(
          event.localPosition,
          offsetMoreOrLessEquals(const Offset(10, 10)),
        );

        final box = key.currentContext!.findRenderObject()! as RenderBox;
        expect(
          box.globalToLocal(event.position),
          offsetMoreOrLessEquals(event.localPosition),
        );
      });

      test('目标外的位置不命中', () {
        var hits = 0;
        pumpTree(
          targetAt100x200(
            target: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) => hits++,
            ),
          ),
        );

        const outside = Offset(99, 199);
        send([
          pointer(PointerChange.down, outside),
          pointer(PointerChange.up, outside),
        ]);

        expect(hits, 0);
      });

      test('移动的 position、delta 和手指实际距离一致', () {
        final moves = <PointerMoveEvent>[];
        pumpTree(
          targetAt100x200(
            target: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerMove: moves.add,
            ),
          ),
        );

        const start = Offset(110, 210);
        const delta = Offset(30, 40);
        const end = Offset(140, 250);
        send([
          pointer(PointerChange.down, start),
          pointer(PointerChange.move, end, delta: delta),
          pointer(PointerChange.up, end),
        ]);

        expect(moves, hasLength(1));
        final event = moves.single;
        expect(event.position, offsetMoreOrLessEquals(end));
        expect(event.delta, offsetMoreOrLessEquals(delta));
        expect(
            event.localPosition, offsetMoreOrLessEquals(const Offset(40, 50)));
        expect(event.localDelta, offsetMoreOrLessEquals(delta));
      });

      test('点按手势拿到正确的全局和局部坐标', () {
        TapUpDetails? tap;
        pumpTree(
          targetAt100x200(
            target: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) => tap = details,
            ),
          ),
        );

        const finger = Offset(120, 230);
        send([
          pointer(PointerChange.down, finger),
          pointer(PointerChange.up, finger),
        ]);

        expect(tap, isNotNull);
        expect(tap!.globalPosition, offsetMoreOrLessEquals(finger));
        expect(
            tap!.localPosition, offsetMoreOrLessEquals(const Offset(20, 30)));
      });

      test('列表滚动距离等于手指移动距离', () {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        pumpTree(
          Directionality(
            textDirection: TextDirection.ltr,
            child: ListView(
              controller: controller,
              children: const [SizedBox(height: 5000)],
            ),
          ),
        );

        // 第一次移动超过 touch slop，手势才开始，后面的移动才计入滚动。
        send([
          pointer(PointerChange.down, const Offset(100, 300)),
          pointer(
            PointerChange.move,
            const Offset(100, 260),
            delta: const Offset(0, -40),
          ),
        ]);
        final before = controller.offset;

        send([
          pointer(
            PointerChange.move,
            const Offset(100, 160),
            delta: const Offset(0, -100),
          ),
        ]);
        final scrolled = controller.offset - before;

        // 用 cancel 结束，避免惯性动画留到测试结束以后。
        send([pointer(PointerChange.cancel, const Offset(100, 160))]);

        expect(scrolled, moreOrLessEquals(100));
      });

      test('滚轮的 scrollDelta 同步缩放', () {
        final signals = <PointerSignalEvent>[];
        pumpTree(
          targetAt100x200(
            target: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerSignal: signals.add,
            ),
          ),
        );

        send([
          PointerData(
            viewId: view().viewId,
            kind: PointerDeviceKind.mouse,
            signalKind: PointerSignalKind.scroll,
            physicalX: toPhysical(110),
            physicalY: toPhysical(210),
            scrollDeltaY: toPhysical(60),
          ),
        ]);

        expect(signals, hasLength(1));
        final event = signals.single as PointerScrollEvent;
        expect(event.scrollDelta, offsetMoreOrLessEquals(const Offset(0, 60)));
        expect(
            event.localPosition, offsetMoreOrLessEquals(const Offset(10, 10)));
      });

      test('触控板 PanZoom 的坐标同步缩放，pointer 不丢', () {
        final starts = <PointerPanZoomStartEvent>[];
        final updates = <PointerPanZoomUpdateEvent>[];
        final ends = <PointerPanZoomEndEvent>[];
        pumpTree(
          targetAt100x200(
            target: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerPanZoomStart: starts.add,
              onPointerPanZoomUpdate: updates.add,
              onPointerPanZoomEnd: ends.add,
            ),
          ),
        );

        const finger = Offset(110, 210);
        send([
          pointer(
            PointerChange.panZoomStart,
            finger,
            id: 7,
            kind: PointerDeviceKind.trackpad,
          ),
          pointer(
            PointerChange.panZoomUpdate,
            finger,
            id: 7,
            kind: PointerDeviceKind.trackpad,
            panX: 30,
            panY: 40,
            panDeltaX: 3,
            panDeltaY: 4,
          ),
          pointer(
            PointerChange.panZoomEnd,
            finger,
            id: 7,
            kind: PointerDeviceKind.trackpad,
          ),
        ]);

        expect(starts.single.pointer, 7);
        expect(
          starts.single.localPosition,
          offsetMoreOrLessEquals(const Offset(10, 10)),
        );
        expect(ends.single.pointer, 7);

        final update = updates.single;
        expect(update.pointer, 7);
        expect(update.pan, offsetMoreOrLessEquals(const Offset(30, 40)));
        expect(update.panDelta, offsetMoreOrLessEquals(const Offset(3, 4)));
        expect(
            update.localPanDelta, offsetMoreOrLessEquals(const Offset(3, 4)));
      });
    });
  }

  group('坐标只缩放一次', () {
    late List<PointerDownEvent> downs;

    setUp(() {
      useScale(1.4);
      downs = [];
      pumpTree(
        targetAt100x200(
          target: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: downs.add,
          ),
        ),
      );
    });

    void tapPhysical(Offset physical) {
      final data = PointerData(
        viewId: view().viewId,
        change: PointerChange.down,
        physicalX: physical.dx,
        physicalY: physical.dy,
      );
      final up = PointerData(
        viewId: view().viewId,
        change: PointerChange.up,
        physicalX: physical.dx,
        physicalY: physical.dy,
      );
      send([data, up]);
    }

    test('按缩放后的 dpr 换算的物理坐标才命中', () {
      tapPhysical(const Offset(110, 210) * renderDpr());
      expect(downs, hasLength(1));
    });

    test('按原始 dpr 换算的物理坐标不命中', () {
      // 这个物理点在渲染坐标系里是 (78.6, 150)，目标在 (100, 200)。
      tapPhysical(const Offset(110, 210) * view().devicePixelRatio);
      expect(downs, isEmpty);
    });

    test('缩放两次才对得上的物理坐标不命中', () {
      // 这个物理点在渲染坐标系里是 (154, 294)，已在目标右下方。
      tapPhysical(const Offset(110, 210) * renderDpr() * 1.4);
      expect(downs, isEmpty);
    });
  });

  test('事件被锁定时暂存，解锁后按顺序分发', () async {
    useScale(1.4);
    final log = <String>[];
    pumpTree(
      targetAt100x200(
        target: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) => log.add('down'),
          onPointerUp: (_) => log.add('up'),
        ),
      ),
    );

    final release = Completer<void>();
    // ignore: invalid_use_of_protected_member
    final locked = binding.lockEvents(() => release.future);

    const finger = Offset(110, 210);
    send([pointer(PointerChange.down, finger)]);
    send([pointer(PointerChange.up, finger)]);
    expect(log, isEmpty);

    release.complete();
    await locked;

    expect(log, ['down', 'up']);
  });

  group('发给引擎的坐标', () {
    const codec = JSONMethodCodec();
    late _RecordingMessenger inner;

    ByteData? sendThrough(double scale, String channel, ByteData message) {
      inner = _RecordingMessenger();
      ScaledEngineMessenger(inner, () => scale).send(channel, message);
      return inner.sent.single.$2;
    }

    test('binding 的消息都经过换算', () {
      expect(binding.defaultBinaryMessenger, isA<ScaledEngineMessenger>());
    });

    test('输入框 transform 乘回 scale，引擎算出的位置落在真实屏幕上', () {
      // 渲染坐标系里输入框在 (100, 200)，自身放大 2 倍；框架发的就是 storage。
      final transform = Matrix4.translationValues(100, 200, 0)
        ..multiply(Matrix4.diagonal3Values(2, 2, 1));
      final sent = sendThrough(
        1.4,
        SystemChannels.textInput.name,
        codec.encodeMethodCall(
          MethodCall('TextInput.setEditableSizeAndTransform', {
            'width': 50.0,
            'height': 20.0,
            'transform': transform.storage,
          }),
        ),
      );

      final call = codec.decodeMethodCall(sent);
      final args = call.arguments as Map;
      expect(args['width'], 50.0);
      expect(args['height'], 20.0);
      final engine = Matrix4.fromList(
        (args['transform'] as List)
            .cast<num>()
            .map((e) => e.toDouble())
            .toList(),
      );
      // 局部 (10, 5) 在渲染坐标系是 (120, 210)，引擎坐标系里要再乘 1.4。
      expect(
        MatrixUtils.transformPoint(engine, const Offset(10, 5)),
        offsetMoreOrLessEquals(const Offset(120 * 1.4, 210 * 1.4)),
      );
      // z 和 w 两行不动，引擎的透视除法照旧。
      for (final i in const [2, 3, 6, 7, 10, 11, 14, 15]) {
        expect(engine.storage[i], transform.storage[i], reason: 'index $i');
      }
    });

    test('iOS 编辑菜单的 targetRect 乘回 scale，菜单项不变', () {
      final items = [
        {'type': 'copy'},
        {'type': 'paste'},
      ];
      final sent = sendThrough(
        1.147,
        SystemChannels.platform.name,
        codec.encodeMethodCall(
          MethodCall('ContextMenu.showSystemContextMenu', {
            'targetRect': {
              'x': 100.0,
              'y': 600.0,
              'width': 40.0,
              'height': 20.0
            },
            'items': items,
          }),
        ),
      );

      final args = codec.decodeMethodCall(sent).arguments as Map;
      final rect = args['targetRect'] as Map;
      expect(rect['x'], moreOrLessEquals(100 * 1.147));
      expect(rect['y'], moreOrLessEquals(600 * 1.147));
      expect(rect['width'], moreOrLessEquals(40 * 1.147));
      expect(rect['height'], moreOrLessEquals(20 * 1.147));
      expect(args['items'], items);
    });

    test('局部坐标、其他通道和 scale 为 1 时原样转发', () {
      // caret 是输入框的局部坐标，引擎会用 transform 换算，不能再乘一次。
      final caret = codec.encodeMethodCall(
        const MethodCall('TextInput.setCaretRect', {
          'x': 1.0,
          'y': 2.0,
          'width': 3.0,
          'height': 4.0,
        }),
      );
      expect(
          sendThrough(1.4, SystemChannels.textInput.name, caret), same(caret));

      final other = const StandardMethodCodec().encodeMethodCall(
        const MethodCall('write', {'x': 1.0}),
      );
      expect(sendThrough(1.4, 'plugins.example/storage', other), same(other));

      final menu = codec.encodeMethodCall(
        const MethodCall('ContextMenu.showSystemContextMenu', {
          'targetRect': {'x': 1.0, 'y': 2.0, 'width': 3.0, 'height': 4.0},
        }),
      );
      expect(sendThrough(1.0, SystemChannels.platform.name, menu), same(menu));
    });
  });

  group('ScreenAdapterMediaQuery', () {
    // 用例里的尺寸按 375 的设计宽度写，换算关系和具体宽度无关
    setUp(() => ScreenAdapter.designWidth = 375);
    tearDown(() => ScreenAdapter.designWidth = 402);

    MediaQueryData adapted(MediaQueryData outer) {
      late MediaQueryData result;
      pumpTree(
        MediaQuery(
          data: outer,
          child: ScreenAdapterMediaQuery(
            child: Builder(
              builder: (context) {
                result = MediaQuery.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      return result;
    }

    double textScale(double system, double width) {
      final data = adapted(
        MediaQueryData(
          size: Size(width, 800),
          textScaler: TextScaler.linear(system),
        ),
      );
      return data.textScaler.scale(10) / 10;
    }

    test('系统字体缩放限制在 1.0 到 1.2，scale 为 1 时也生效', () {
      for (final width in const [375.0, 525.0]) {
        expect(textScale(2.0, width), moreOrLessEquals(1.2));
        expect(textScale(1.1, width), moreOrLessEquals(1.1));
        expect(textScale(0.8, width), moreOrLessEquals(1.0));
      }
    });

    test('尺寸和各类 inset 按 scale 缩放', () {
      final data = adapted(
        const MediaQueryData(
          size: Size(525, 700),
          padding: EdgeInsets.only(top: 14, bottom: 28),
          viewPadding: EdgeInsets.only(top: 14, bottom: 28),
          viewInsets: EdgeInsets.only(bottom: 280),
          systemGestureInsets: EdgeInsets.only(left: 14),
        ),
      );

      expect(data.size.width, moreOrLessEquals(375));
      expect(data.size.height, moreOrLessEquals(500));
      expect(data.padding.top, moreOrLessEquals(10));
      expect(data.padding.bottom, moreOrLessEquals(20));
      expect(data.viewPadding.bottom, moreOrLessEquals(20));
      expect(data.viewInsets.bottom, moreOrLessEquals(200));
      expect(data.systemGestureInsets.left, moreOrLessEquals(10));
    });

    test('折叠屏铰链按 scale 缩放，弹窗才能避开铰链', () {
      final data = adapted(
        const MediaQueryData(
          size: Size(525, 700),
          displayFeatures: [
            DisplayFeature(
              bounds: Rect.fromLTRB(252, 0, 273, 700),
              type: DisplayFeatureType.hinge,
              state: DisplayFeatureState.postureHalfOpened,
            ),
          ],
        ),
      );

      final feature = data.displayFeatures.single;
      expect(feature.type, DisplayFeatureType.hinge);
      expect(feature.state, DisplayFeatureState.postureHalfOpened);

      // 铰链两侧的子屏幕要和渲染坐标系对上，showDialog 靠它决定弹窗放在哪一半。
      final subScreens = DisplayFeatureSubScreen.subScreensInBounds(
        Offset.zero & data.size,
        DisplayFeatureSubScreen.avoidBounds(data),
      ).toList();
      expect(subScreens, hasLength(2));
      expect(subScreens[0].right, moreOrLessEquals(180));
      expect(subScreens[1].left, moreOrLessEquals(195));
      expect(subScreens[1].right, moreOrLessEquals(375));
    });
  });
}

class _RecordingMessenger implements BinaryMessenger {
  final sent = <(String, ByteData?)>[];

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    sent.add((channel, message));
    return Future.value();
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) {}

  @override
  Future<void> handlePlatformMessage(
    String channel,
    ByteData? data,
    PlatformMessageResponseCallback? callback,
  ) async {}
}
