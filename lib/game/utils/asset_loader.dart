import 'package:flame/game.dart';

class AssetLoader {
  static Future<void> loadAll(FlameGame game) async {
    // If we had images to load:
    // await game.images.loadAll(['player_sheet.png', 'ball.png']);
    // Since we generate all graphics procedurally, we don't have to load sprite sheets.
    print('Procedural Asset Loader: Assets configured successfully.');
  }
}
