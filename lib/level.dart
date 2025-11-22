import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:test1/collision_block.dart';
import 'package:test1/player.dart';

class Level extends World {
  late TiledComponent level;
  late Player player;

  @override
  FutureOr<void> onLoad() async {
    level = await TiledComponent.load('test1.tmx', Vector2.all(16));
    add(level);

    final spawnPointsLayer = level.tileMap.getLayer<ObjectGroup>('Spawnpoints');

    for (final p in spawnPointsLayer?.objects ?? []) {
      switch (p.class_) {
        case 'Player':
          add(player = Player(position: Vector2(p.x, p.y)));
          break;
      }
    }

    final collisions = level.tileMap.getLayer<ObjectGroup>('Collisions');

    for (final p in collisions?.objects ?? []) {
      add(CollisionBlock(
          position: Vector2(p.x, p.y), size: Vector2(p.width, p.height)));
    }

    return super.onLoad();
  }
}
