# 📖 Referencia de la API del Proyecto

Este documento describe la interfaz pública, propiedades y firmas de métodos de las clases principales en **Pixel Kick**.

---

## 🎮 Clase Principal: `PixelKickGame`

Clase núcleo que hereda de `FlameGame` e implementa `KeyboardEvents`.

### Propiedades Clave
- `MatchManager matchManager`: Instancia que controla los goles, el cronómetro y la fase del juego.
- `BallComponent ball`: El componente del balón de juego.
- `List<PlayerComponent> players`: Lista completa de jugadores en el campo.
- `PlayerComponent? activeUserPlayer`: El jugador que responde a las entradas de teclado/virtual joystick.

### Métodos Clave
- `void _selectClosestPlayerToBall()`: Evalúa qué compañero de equipo está más cerca de la bola y le otorga `isUserControlled = true`.
- `void _executeShot(PlayerComponent user)`: Calcula un vector hacia el arco rival e invoca `ball.kick(...)` con multiplicadores de potencia.
- `void _executePass(PlayerComponent user)`: Detecta compañeros dentro de un cono de visión de $60^{\circ}$ y ejecuta un pase direccionado.

---

## ⚽ Componente: `BallComponent`

Componente físico del balón.

### Propiedades
- `Vector2 velocity`: Velocidad actual bidimensional sobre el terreno.
- `double z`: Altura tridimensional sobre el césped.
- `double zSpeed`: Impulso vertical.
- `bool isPossessed`: Indica si el balón está controlado por un jugador.

### Métodos
- `void kick(Vector2 direction, double speed, double lobForce)`: Pone al balón en movimiento libre, aplicando una fuerza horizontal de velocidad (`speed`) y una fuerza de elevación vertical (`lobForce`).
- `void resetPosition()`: Reposiciona la bola en el centro del campo y limpia las velocidades y rebotes.

---

## 🏃 Componente: `PlayerComponent`

Componente que controla los movimientos y animaciones procedimentales de los chibis.

### Métodos
- `void freeze(double duration)`: Congela al jugador (Poder "Congelar"), anulando su vector de velocidad y aplicando un filtro azul claro.
- `void fall()`: Aplica un retroceso físico, hace rotar la cabeza del chibi $90^{\circ}$ sobre el suelo y anula sus entradas de control por un segundo.
- `void tackle()`: Lanza al jugador en una barrida deslizante en la dirección a la que apunta. Posee un cooldown de 2 segundos.

---

## 🛠️ Servicios Globales

### `InputService`
Servicio *Singleton* para sincronizar las entradas táctiles de Flutter con la actualización física del juego en Flame.
- `Offset joystickDelta`: Offset normalizado del stick.
- `bool isSprintPressed`: Indica si el jugador está corriendo a máxima velocidad.
- `bool isPassPressed` / `isShootPressed`: Disparadores de acciones.

### `StorageService`
Servicio estático para interactuar con `SharedPreferences`.
- `static bool soundEnabled` / `musicEnabled`: Control de reproducción.
- `static int tournamentStage`: Índice de la copa actual (0: Cuartos, 1: Semifinal, 2: Final, 3: Campeón).
