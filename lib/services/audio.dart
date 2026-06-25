import 'storage.dart';

class AudioService {
  static final AudioService instance = AudioService._internal();
  AudioService._internal();

  bool _isMusicPlaying = false;

  void playMusic(String path) {
    if (!StorageService.musicEnabled) return;
    if (_isMusicPlaying) return;
    _isMusicPlaying = true;
    // In a real Flame app, we would call: FlameAudio.bgm.play(path, volume: StorageService.musicVolume);
    // Since we avoid external assets failure, we just log/mock it.
    print('Playing music: $path at volume ${StorageService.musicVolume}');
  }

  void stopMusic() {
    _isMusicPlaying = false;
    // FlameAudio.bgm.stop();
    print('Stopping music');
  }

  void playSfx(String path) {
    if (!StorageService.soundEnabled) return;
    // FlameAudio.play(path, volume: StorageService.soundVolume);
    print('Playing SFX: $path at volume ${StorageService.soundVolume}');
  }

  void updateVolumes() {
    // Update active players volume if needed
  }
}
