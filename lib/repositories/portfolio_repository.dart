import '../models/portfolio.dart';
import '../services/local_storage_service.dart';

/// Abstraction over the persistence of the user's public portfolio
/// preferences.
abstract class PortfolioRepository {
  Future<PortfolioPrefs?> loadPrefs();
  Future<PortfolioPrefs> savePrefs(PortfolioPrefs prefs);
  Future<void> clearPrefs();
}

/// Local, storage-backed [PortfolioRepository].
class LocalPortfolioRepository implements PortfolioRepository {
  LocalPortfolioRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<PortfolioPrefs?> loadPrefs() => _storage.loadPortfolioPrefs();

  @override
  Future<PortfolioPrefs> savePrefs(PortfolioPrefs prefs) async {
    await _storage.savePortfolioPrefs(prefs);
    return prefs;
  }

  @override
  Future<void> clearPrefs() => _storage.clearPortfolioPrefs();
}
