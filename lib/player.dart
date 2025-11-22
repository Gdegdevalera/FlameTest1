import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import 'package:test1/my_game.dart';
import 'package:test1/collision_block.dart';

enum PlayerAnimations { idle, running }

enum PrevHorizontalDirection { left, right, none }

class Player extends SpriteAnimationGroupComponent
    with HasGameReference<MyGame>, KeyboardHandler, CollisionCallbacks {
  Player({super.position});
  final Vector2 fromAbove = Vector2(0, -1);

  double moveSpeed = 300;
  double gravity = 20;
  double jumpForce = 500;
  double terminalVelocity = 300;
  late double halfSize;

  int horizontalDirection = 0;
  Vector2 velocity = Vector2.zero();

  Vector2 hitboxSize = Vector2(16, 32);
  bool isJumped = false;

  @override
  FutureOr<void> onLoad() {
    _loadAnimations();
    add(RectangleHitbox(position: Vector2(8, 0), size: hitboxSize)
        //..debugMode = true
        );
    halfSize = size.x / 2;
    return super.onLoad();
  }

  @override
  void update(double dt) {
    _handleJumpKey();
    velocity.x = horizontalDirection * moveSpeed;
    _applyGravity();
    position += velocity * dt;
    _updateAnimation();

    if (position.x > 360 ||
        position.x < 0 ||
        position.y < 0 ||
        position.y > 640) {
      position = Vector2(150, 150);
    }

    super.update(dt);
  }

  void _handleJumpKey() {
    final up = keys.contains(LogicalKeyboardKey.keyW);

    if (up && !isJumped) {
      isJumped = true;
      velocity.y = -jumpForce;
    }
  }

  void _applyGravity() {
    velocity.y += gravity;
    velocity.y = velocity.y.clamp(-jumpForce, terminalVelocity);
  }

  void _updateAnimation() {
    current =
        velocity.x != 0 ? PlayerAnimations.running : PlayerAnimations.idle;

    if (velocity.x < 0 && scale.x > 0 || velocity.x > 0 && scale.x < 0) {
      flipHorizontallyAroundCenter();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    if (other is CollisionBlock) {
      if (intersectionPoints.length > 1) {
        handleCollision(
            intersectionPoints.elementAt(0), intersectionPoints.elementAt(1));
      }
      // if (intersectionPoints.length > 2) {
      //   handleCollision(
      //       intersectionPoints.elementAt(1), intersectionPoints.elementAt(2));
      // }
    }
    super.onCollision(intersectionPoints, other);
  }

  void handleCollision(Vector2 point1, Vector2 point2) {
    final mid = (point1 + point2) / 2;
    final collisionNormal = absoluteCenter - mid;
    var separationDistance = halfSize - collisionNormal.normalize();

    var dot = fromAbove.dot(collisionNormal);
    if (dot >= 0.5) {
      collisionNormal.x = 0;
      isJumped = false;
    } else if (dot >= -0.5) {
      // horizontal movement
      separationDistance -= 4;
    }

    position += collisionNormal.scaled(separationDistance);
  }

  double maxX(Iterable<Vector2> source) {
    double result = source.first.x;
    for (final v in source) {
      if (v.x > result) {
        result = v.x;
      }
    }
    return result;
  }

  double minY(Iterable<Vector2> source) {
    double result = source.first.y;
    for (final v in source) {
      if (v.y < result) {
        result = v.x;
      }
    }
    return result;
  }

  PrevHorizontalDirection prevHorizontal = PrevHorizontalDirection.none;
  Set<LogicalKeyboardKey> keys = {};

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    keys = keysPressed;
    final left = keysPressed.contains(LogicalKeyboardKey.keyA);
    final right = keysPressed.contains(LogicalKeyboardKey.keyD);
    // final down = keysPressed.contains(LogicalKeyboardKey.keyS);

    if (!left && !right) {
      horizontalDirection = 0;
      prevHorizontal = PrevHorizontalDirection.none;
    } else if (left && right) {
      if (prevHorizontal == PrevHorizontalDirection.left) {
        horizontalDirection = 1;
      } else if (prevHorizontal == PrevHorizontalDirection.right) {
        horizontalDirection = -1;
      } else {
        velocity.x = 0;
      }
    } else if (left) {
      horizontalDirection = -1;
      prevHorizontal = PrevHorizontalDirection.left;
    } else if (right) {
      horizontalDirection = 1;
      prevHorizontal = PrevHorizontalDirection.right;
    }

    return super.onKeyEvent(event, keysPressed);
  }

  void _loadAnimations() {
    animations = {
      PlayerAnimations.idle: _loadAnimation('Idle', 11),
      PlayerAnimations.running: _loadAnimation('Run', 12)
    };

    current = PlayerAnimations.idle;
  }

  SpriteAnimation _loadAnimation(String state, int amount) {
    return SpriteAnimation.fromFrameData(
        game.images.fromCache('Main Characters/Mask Dude/$state (32x32).png'),
        SpriteAnimationData.sequenced(
            amount: amount, stepTime: 0.05, textureSize: Vector2.all(32)));
  }
}
