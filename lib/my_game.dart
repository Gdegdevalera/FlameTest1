import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:test1/level.dart';

class MyGame extends FlameGame
    with HasKeyboardHandlerComponents, HasCollisionDetection {
  @override
  backgroundColor() => const Color(0xFF211F30);

  late final CameraComponent cam;
  var _dtSum = 0.0;
  final fixedRate = 1 / 60; // 60 updates per second

  @override
  final world = Level();

  @override
  void updateTree(double dt) {
    _dtSum += dt;
    if (_dtSum > fixedRate) {
      super.updateTree(fixedRate);
      _dtSum -= fixedRate;
    }
  }

  @override
  FutureOr<void> onLoad() async {
    await images.loadAllImages();

    cam = CameraComponent.withFixedResolution(
        world: world, width: 360, height: 640);
    cam.viewfinder.anchor = Anchor.topLeft;
    addAll([cam, world]);

    return super.onLoad();
  }
}
