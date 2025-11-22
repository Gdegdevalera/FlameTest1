import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

class CollisionBlock extends PositionComponent with CollisionCallbacks {
  CollisionBlock({super.position, super.size});

  final Vector2 d = Vector2.all(2);

  @override
  FutureOr<void> onLoad() {
    add(RectangleHitbox() //position: d, size: size - d * 2)
      // ..debugMode = true
      ..collisionType = CollisionType.passive);
    return super.onLoad();
  }
}
