import 'package:flame/components.dart';

enum CameraState {
  followBall,
  followPlayer,
  staticStadium,
  replayFocus,
}

class SceneManager {
  CameraState cameraState = CameraState.followBall;
  Vector2? focusTarget;
  double targetZoom = 1.0;
  double currentZoom = 1.0;

  void update(double dt) {
    // Zoom interpolation for cinema-like transitions
    if ((currentZoom - targetZoom).abs() > 0.01) {
      currentZoom += (targetZoom - currentZoom) * 4.0 * dt;
    } else {
      currentZoom = targetZoom;
    }
  }

  void setCameraState(CameraState state, {double zoom = 1.0, Vector2? target}) {
    cameraState = state;
    targetZoom = zoom;
    focusTarget = target;
  }
}
