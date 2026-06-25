# 📏 Reglas y Estándares de Código

Este documento establece las directrices obligatorias para cualquier desarrollador que extienda el código de **Pixel Kick**. El objetivo es mantener el rendimiento a 60 FPS estables y asegurar la escalabilidad del proyecto.

---

## 🚀 Optimización del Garbage Collector (Crítico para 60 FPS)

Flame Engine ejecuta los métodos `update(dt)` y `render(canvas)` aproximadamente 60 veces por segundo. Instanciar objetos dentro de estos métodos satura la memoria intermedia, obligando al recolector de basura (GC) de Dart a actuar, lo que produce micro-cortes (*stutter*).

### ❌ Práctica Incorrecta
```dart
@override
void render(Canvas canvas) {
  // Evitar instanciar Paints o Vectores dentro del bucle de dibujo
  final paint = Paint()..color = Colors.red;
  final rect = Rect.fromLTWH(0, 0, 10, 10);
  canvas.drawRect(rect, paint);
}
```

###  Práctica Correcta
```dart
// Declarar objetos pesados una sola vez como miembros de la clase
final Paint _redPaint = Paint()..color = Colors.red;
late Rect _cachedRect;

@override
void onMount() {
  super.onMount();
  _cachedRect = Rect.fromLTWH(0, 0, size.x, size.y);
}

@override
void render(Canvas canvas) {
  canvas.drawRect(_cachedRect, _redPaint);
}
```

---

## 🧩 Separación de Responsabilidades

1. **Componentes (`lib/game/components/`)**:
   - Tienen la exclusiva responsabilidad de almacenar su estado visual y renderizar.
   - No deben tomar decisiones lógicas globales ni buscar intersecciones con otros elementos directamente.
2. **Sistemas (`lib/game/systems/`)**:
   - Contienen la lógica pura del juego.
   - Leen datos de múltiples componentes y los modifican de manera centralizada.
3. **Servicios (`lib/services/`)**:
   - Actúan como puentes estáticos o *Singletons* globales. No deben tener dependencias directas con clases internas de Flame.

---

## 🎨 Normas de Renderizado Procedimental

- Para mantener la estética *low-poly/arcade*, todos los elementos se dibujan a base de formas geométricas básicas (`drawOval`, `drawRect`, `drawCircle`, `drawRRect`, `drawPath`).
- Al realizar rotaciones o traslaciones en el canvas, utiliza siempre bloque de protección `canvas.save()` y `canvas.restore()` para evitar corromper la matriz de transformación del resto de componentes.

---

## 📝 Convenciones de Nomenclatura

- Clases de Componentes: Sufijo `Component` (ej. `BallComponent`, `GoalComponent`).
- Clases de Sistemas: Sufijo `System` (ej. `PhysicsSystem`, `CollisionSystem`).
- Managers: Sufijo `Manager` (ej. `MatchManager`, `PowerManager`).
- Métodos de cambio de pantalla: Deben usar la navegación tipada o el sistema de overlays de Flame.
