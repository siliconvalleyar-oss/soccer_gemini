Crea un videojuego de fútbol arcade completo llamado "Pixel Kick" usando Flutter y Flame Engine, con las siguientes características:

VISIÓN GENERAL:
- Juego 2.5D con estética low‑poly.
- Inspirado en Super Liquid Soccer, Soccer Physics y Tiny Football.
- Funciona en móviles (Android/iOS), PC (Windows/macOS/Linux) y web.
- Rendimiento estable a 60 FPS.

ESTILO VISUAL:
- Cámara inclinada tipo transmisión televisiva, seguimiento suave del balón y zoom en jugadas clave.
- Colores vibrantes: césped con franjas verde claro/oscuro, líneas blancas gruesas, uniformes coloridos (rojo, azul, amarillo, verde, blanco, negro), cielo luminoso y sombras cálidas de tarde.
- Personajes estilo chibi (cabezones): cabeza ≈55%, cuerpo ≈35%, extremidades ≈15%. Rostros simplificados. Uniformes con números. Formas geométricas suaves.
- Iluminación cálida de tarde con sombras largas dinámicas, oclusión ambiental, bloom ligero y corrección de color cinematográfica.
- Entorno: estadio con tribunas, público de puntos de colores, vallas publicitarias, arcos con redes.
- Efectos: partículas al golpear el balón, estela de velocidad, destellos de poderes, confeti y texto "GOOOOL!" en goles, cámara lenta en repeticiones.
- UI: marcador minimalista, tipografía sans‑serif moderna, elementos semitransparentes, minimapa táctico y cronómetro.

MECÁNICAS DE JUEGO:
- Partidos de 2‑5 minutos (ajustable). Tiempo regresivo, prórroga y penales en empate.
- Controles móviles: joystick virtual + botones (Pase, Disparo, Sprint, Poder). PC/Web: teclado.
- Física arcade: rebotes exagerados, velocidad alta, control responsivo.
- IA con comportamiento creíble: marcaje, pases, tiros, barridas. Reacciones exageradas para humor.
- Sistema de poderes: energía (estrellas) recargable. Poderes: Super Tiro, Velocidad, Escudo, Congelar, Tornado. Activación con botón, duración limitada, efectos visuales llamativos.
- Modos: Amistoso, Torneo (8 equipos), Desafíos (retos), Penales.

JUGADORES Y EQUIPOS:
- 6‑11 jugadores visibles por equipo. Uniformes con colores y números.
- Estados y animaciones fluidas: Idle, Running, Sprinting, Passing, Shooting, Tackling, Celebrating, Falling, Defending, Recovering.

INTERFAZ Y PANTALLAS:
- HUD superior: marcador, cronómetro, estrellas, pausa.
- HUD inferior: joystick, botones, indicador de posesión.
- Pantallas: Splash, Menú principal, Selección de equipos, Configuración, Juego, Pausa, Repetición de gol, Descanso, Resultado final, Bracket de torneo, Ajustes.

AUDIO:
- Música de fondo alegre.
- Efectos: pase, disparo, gol, silbato, falta, esquina, penal, poder, celebración.
- Volumen independiente para música y efectos (guardado en SharedPreferences).

EFECTOS VISUALES ADICIONALES:
- Partículas, estela de velocidad, indicador circular de selección, flecha de dirección para pases, ondas de energía, confeti, cámara lenta en momentos clave, transiciones suaves.

TECNOLOGÍAS Y ARQUITECTURA OBLIGATORIAS:
- Flutter (última versión estable) + Flame Engine (v1.11+).
- Arquitectura limpia: Componentes, Sistemas, Managers, Modelos, Utilidades.
- Estado: Provider + SharedPreferences.
- Assets: generación procedural con CustomPainter o sprites SVG/PNG optimizados.
- 60 FPS, bajo consumo de memoria, diseño responsive.

ESTRUCTURA DE CARPETAS EXACTA (debes seguirla):
lib/
├── main.dart
├── game/
│   ├── pixel_kick_game.dart
│   ├── components/ (player, ball, goal, field, stadium)
│   ├── systems/ (physics, ai, collision, particle, audio)
│   ├── managers/ (match, power, scene, stats)
│   ├── models/ (team, player_model, match_config, power)
│   └── utils/ (math, color, animation, asset_loader)
├── ui/
│   ├── screens/ (splash, main_menu, team_select, match_setup, game_screen, pause, goal_replay, halftime, match_result, tournament_bracket, settings)
│   ├── widgets/ (hud_score, hud_timer, joystick, action_buttons, power_indicator, minimap, custom_dialog)
│   └── themes/ (app_theme, typography)
├── services/ (audio, storage, input)
└── config/ (constants, game_config, assets_paths)

REQUISITOS NO FUNCIONALES:
- Soporte para Android, iOS, Web, Windows, macOS, Linux.
- 60 FPS estables en dispositivos de gama media.
- Diseño responsive para cualquier relación de aspecto.
- Pruebas unitarias y de widgets.
- Código comentado en inglés/español, README con instrucciones.

ENTREGABLES:
- Código fuente completo funcional.
- Assets gráficos y de audio (o generación procedural).
- pubspec.yaml con dependencias: flame, provider, shared_preferences, etc.
- Instrucciones de compilación y ejecución.

IMPLEMENTA este juego siguiendo TODAS las especificaciones. Asegura una estética low‑poly 2.5D cuidada, jugabilidad arcade inmediata y rendimiento óptimo. El juego debe sentirse como un título deportivo independiente moderno y de calidad consola.
