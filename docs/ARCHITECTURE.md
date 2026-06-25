# 🏗️ Arquitectura de Pixel Kick

Este documento detalla el diseño técnico, la estructura de datos y los flujos de comunicación entre **Flutter** y **Flame Engine** en **Pixel Kick**.

---

## 🗺️ Visión General del Sistema

Pixel Kick utiliza un patrón híbrido que separa la capa de renderizado interactivo (gestionado por **Flame Engine** en el hilo del Game Loop) y la capa de menús y HUD declarativos (gestionados por **Flutter UI**).

```mermaid
graph TD
    subgraph Flutter UI Overlay
        MainMenu[Main Menu Screen]
        GameScreen[Game Screen Widget]
        HudOverlay[Score / Timer / Action Controls]
        PauseOverlay[Pause Menu Overlay]
    end

    subgraph Flame Game Loop
        GameEngine[PixelKickGame]
        FieldComp[Field Component]
        BallComp[Ball Component]
        PlayerComp[Player Components]
        
        PhysicsSys[Physics System]
        CollisionSys[Collision System]
        AISys[AI System]
    end

    subgraph Services & State
        StorageService[Storage Service - SharedPrefs]
        InputService[Input Service - Joystick/Buttons]
        AudioService[Audio Service - Sound FX]
    end

    GameScreen -->|Monta| GameEngine
    HudOverlay -->|Escribe| InputService
    InputService -->|Lee| PlayerComp
    GameEngine -->|Ejecuta| PhysicsSys & CollisionSys & AISys
    PhysicsSys -->|Aplica fuerzas| BallComp & PlayerComp
    StorageService -->|Persistencia| GameScreen
    AudioService -->|Reproduce| GameEngine
```

---

## 🎨 Renderizado y Proyección 2.5D

El juego simula un espacio tridimensional de forma simplificada en un lienzo bidimensional.

1. **Ejes de Coordenadas Internas**:
   - `position.x`: Eje longitudinal del campo (de izquierda a derecha, de `0` a `fieldWidth`).
   - `position.y`: Eje transversal del campo (de arriba a abajo, de `0` a `fieldHeight`).
   - `z`: Altura del elemento sobre el césped (de `0` a `infinity`).

2. **Fórmula de Proyección en Pantalla**:
   Para los elementos tridimensionales como el balón, la posición visual de renderizado en el plano bidimensional se calcula aplicando el desplazamiento del eje Z en la vertical:
   $$\text{Visual}_x = \text{position.x}$$
   $$\text{Visual}_y = \text{position.y} - z$$

3. **Cálculo de Sombra Proyectada**:
   La sombra se dibuja siempre en la coordenada real del campo `(position.x, position.y)`. A medida que la altura `z` aumenta, el radio de la sombra disminuye y su opacidad se reduce para simular distancia de la fuente de luz:
   $$\text{Radio Sombra} = \text{Radio Base} \times \left(1.0 - \text{clamp}\left(\frac{z}{H_{\text{max}}}, 0.0, 0.65\right)\right)$$

---

## 🔄 El Ciclo de Vida del Game Loop (Update & Render)

Flame Engine mantiene un bucle constante a 60 FPS llamando a los métodos `update(dt)` y `render(canvas)` secuencialmente:

1. **Lectura de Entradas**: `InputService` captura las pulsaciones del teclado o el arrastre del joystick en la UI y actualiza la dirección para el jugador activo.
2. **Actualización de Sistemas (Update)**:
   - **PhysicsSystem**: Modifica la posición y fricción del balón e interpola la posición del balón con el jugador poseedor.
   - **CollisionSystem**: Comprueba colisiones por barridas y de cruce de línea de gol.
   - **AISystem**: Calcula los vectores de movimiento y decisión de pase/tiro para los compañeros y rivales controlados por la computadora.
3. **Cámara**: El viewfinder de la cámara calcula la interpolación hacia el balón (`camera.viewfinder.position += (ball.position - camera.position) * speed * dt`) y ajusta el nivel de zoom dinámico en función de la proximidad a los arcos.
4. **Renderizado (Render)**: Se ejecutan los métodos `render` de cada componente procedimentalmente en orden de profundidad visual (Z-Index).
