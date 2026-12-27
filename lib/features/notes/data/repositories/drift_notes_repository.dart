import '../../../../core/database/user_dao.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';

class DriftNotesRepository implements NotesRepository {
  DriftNotesRepository(this._dao);

  final UserDao _dao;

  @override
  Stream<List<Note>> watchNotes() {
    return _dao.watchNotes().map(
      (rows) => rows
          .map(
            (row) => Note(
              surah: row.surah,
              ayah: row.ayah,
              page: row.page,
              body: row.body,
              updatedAt: row.updatedAt,
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<Note?> findNote(int surah, int ayah) async {
    final row = await _dao.findNote(surah, ayah);
    if (row == null) return null;
    return Note(
      surah: row.surah,
      ayah: row.ayah,
      page: row.page,
      body: row.body,
      updatedAt: row.updatedAt,
    );
  }

  @override
  Future<void> saveNote(int surah, int ayah, int page, String body) {
    return _dao.saveNote(surah, ayah, page, body);
  }

  @override
  Future<void> deleteNote(int surah, int ayah) {
    return _dao.deleteNote(surah, ayah);
  }
}
