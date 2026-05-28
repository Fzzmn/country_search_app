import '../models/country_model.dart';
import '../services/country_service.dart';

/// Repository that acts as the single source of truth for country data.
/// Implements simple in-memory caching for network request optimization.
class CountryRepository {
  final _service = CountryService();

  final Map<String, List<CountryModel>> _cache = {};

  Future<List<CountryModel>> searchByName(String name) =>
      _cached('name:$name', () => _service.searchByName(name));

  Future<List<CountryModel>> searchByNameExact(String name) =>
      _cached('exact:$name', () => _service.searchByNameExact(name));

  Future<List<String>> countriesByCallingCode(String code) => _cachedStrings(
      'calling:$code', () => _service.countriesByCallingCode(code));

  Future<List<String>> countriesByCurrency(String currencyCode) =>
      _cachedStrings('currency:$currencyCode',
          () => _service.countriesByCurrency(currencyCode));

  Future<List<CountryModel>> _cached(
    String key,
    Future<List<CountryModel>> Function() fetch,
  ) async {
    if (_cache.containsKey(key)) return _cache[key]!;
    final result = await fetch();
    _cache[key] = result;
    return result;
  }

  final Map<String, List<String>> _strCache = {};

  Future<List<String>> _cachedStrings(
    String key,
    Future<List<String>> Function() fetch,
  ) async {
    if (_strCache.containsKey(key)) return _strCache[key]!;
    final result = await fetch();
    _strCache[key] = result;
    return result;
  }

  void clearCache() {
    _cache.clear();
    _strCache.clear();
  }
}
