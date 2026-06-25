# 🧪 Guía de Pruebas (Testing)

Este documento detalla la estrategia de pruebas unitarias, de widgets y pruebas visuales (Golden Tests) en **Pixel Kick**.

---

## 📐 1. Pruebas Unitarias (Lógica de Sistemas y Matemáticas)

Las pruebas unitarias se enfocan en validar la física del balón, el cómputo de colisiones y las funciones matemáticas de asistencia. Se guardan en `test/unit/`.

### Ejemplo: Probar la altura Z del Balón y su Rebote
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flame/extensions.dart';
import 'package:soccer_gemini/game/components/ball.dart';
import 'package:soccer_gemini/config/constants.dart';

void main() {
  test('El balón cae bajo el efecto de la gravedad y rebota', () {
    final ball = BallComponent();
    
    // Altura inicial = 10px, Velocidad vertical descendente = -10px/s
    ball.z = 10.0;
    ball.zSpeed = -10.0;
    ball.isPossessed = false;

    // Ejecutar actualización física de un paso
    ball.update(0.1); // dt = 0.1s

    // zSpeed debió acelerar hacia abajo por efecto de la gravedad
    expect(ball.zSpeed, lessThan(-10.0));
  });
}
```

---

## 📱 2. Pruebas de Widgets (HUD e Interfaz Flutter)

Las pruebas de widgets aseguran que el HUD reaccione en tiempo real al puntaje de los equipos y muestre los contadores correctos. Se almacenan en `test/widgets/`.

### Ejemplo: Validar el Marcador del HUD
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soccer_gemini/ui/widgets/hud_score.dart';
import 'package:soccer_gemini/game/pixel_kick_game.dart';
import 'package:soccer_gemini/models/match_config.dart';
import 'package:soccer_gemini/config/game_config.dart';

void main() {
  testWidgets('HUD muestra el puntaje correcto y abre abreviaciones', (WidgetTester tester) async {
    final game = PixelKickGame(
      matchConfig: MatchConfig(
        mode: MatchMode.friendly,
        durationSeconds: 120,
        teamA: GameConfig.teams[0], // Argentina
        teamB: GameConfig.teams[1], // Brazil
        difficulty: Difficulty.medium,
        stadiumStyle: StadiumStyle.warmAfternoon,
      ),
    );

    // Inicializar el motor
    await game.onLoad();
    game.matchManager.scoreA = 2;
    game.matchManager.scoreB = 1;

    // Cargar HUD
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HudScore(game: game),
        ),
      ),
    );

    // Buscar marcadores numéricos en pantalla
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('ARG'), findsOneWidget);
    expect(find.text('BRA'), findsOneWidget);
  });
}
```

---

## 📸 3. Golden Tests (Pruebas Visuales Procedimentales)

Puesto que renderizamos todos los elementos con dibujos geométricos procedimentales en el Canvas de HTML5 / Flutter, los Golden Tests nos permiten capturar imágenes de referencia del jugador Chibi en diferentes estados (Corriendo, Celebrando o Congelado) y alertar si algún cambio de código distorsiona el diseño visual básico.

### Comando para generar los Goldens de referencia
```bash
flutter test --update-goldens
```
