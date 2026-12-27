import '../entities/note.dart';

abstract interface class NotesRepository {
  Stream<List<Note>> watchNotes();

  Future<Note?> findNote(int surah, int ayah);

  Future<void> saveNote(int surah, int ayah, int page, String body);

  Future<void> deleteNote(int surah, int ayah);
}
