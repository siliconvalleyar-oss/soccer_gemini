# 📋 Tareas Pendientes y Roadmap (TODO)

Este documento detalla las tareas organizadas por prioridad para el escalado del videojuego **Pixel Kick**.

---

## 🟥 Prioridad Alta (Corto Plazo)
- [ ] **Configuración de Assets de Audio**: Reemplazar los mocks de sonido en `AudioService` integrando la dependencia `flame_audio` y cargando archivos `.wav`/`.mp3` reales en la carpeta `assets/audio/`.
- [ ] **Ajustes de Balance de IA**: Calibrar las velocidades de reacción de la IA en la dificultad `Hard` (añadiendo retardos aleatorios para simular tiempos de respuesta humanos).
- [ ] **Esquinas y Saques de Banda**: Implementar la detección física cuando el balón sale de la cancha y gatillar estados de reanudación específicos (saques de arco, esquinas o saques de banda).
- [ ] **Penales Interactivos**: Crear la mecánica para el modo de penales donde el usuario arrastra una flecha en pantalla para apuntar el tiro y el arquero CPU elige una dirección de vuelo aleatoria.

---

## 🟨 Prioridad Media (Mediano Plazo)
- [ ] **Editor de Equipos / Personalización**:
  - Permitir cambiar el color de la camiseta y el nombre de los equipos.
  - Añadir variedad de peinados y tonos de piel procedimentales a los jugadores chibis.
- [ ] **Modo Desafíos Estructurado**:
  - Crear 5 niveles iniciales (ej: "Anota un gol de tiro libre", "Gana remontando un 0-2 en 30 segundos").
- [ ] **Cámara Lenta en Replay**: Implementar una distorsión temporal en el Game Loop (`timeScale` en Flame) cuando se anota un gol para mostrar el último tiro en cámara lenta.
- [ ] **Localización / Idiomas**: Soportar múltiples idiomas (Español, Inglés, Portugués) guardando la configuración en `StorageService`.

---

## 🟩 Prioridad Baja (Largo Plazo)
- [ ] **Multijugador Local (Pantalla Dividida o Doble Mandos)**:
  - Añadir soporte para dos mandos Bluetooth o teclados en PC para jugar cooperativo o versus en el mismo dispositivo.
- [ ] **Modo Carrera / Torneo con Fichajes**:
  - Ganar monedas arcade por partido para comprar mejoras de velocidad, tiro o fuerza de barrida para tus jugadores.
- [ ] **Integración de Modelos Rive / Animaciones 3D**:
  - Migrar las formas procedimentales de chibis a animaciones fluidas vectoriales mediante Rive.
