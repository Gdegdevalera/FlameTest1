import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:test1/my_game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final game = MyGame();
  runApp(Focus(
      onKeyEvent: (node, event) => KeyEventResult.handled,
      child: GameWidget(game: kDebugMode ? MyGame() : game)));
}
