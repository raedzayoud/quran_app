import '../../../../core/database/user_dao.dart';
import '../../domain/repositories/reading_progress_repository.dart';

class DriftReadingProgressRepository implements ReadingProgressRepository {
  DriftReadingProgressRepository(this._dao);

  final UserDao _dao;

  @override
  Future<int?> loadLastPage() => _dao.readLastPage();

  @override
  Future<void> saveLastPage(int page) => _dao.saveLastPage(page);
}
