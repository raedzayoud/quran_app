abstract interface class AdhanAudioPlayer {
  Future<bool> isAvailable();

  Future<void> play({required bool fajr});

  Future<void> stop();

  Future<void> dispose();
}
