import '../../core/network/app_exception.dart';
import '../../core/network/dio_client.dart';
import '../models/country_model.dart';

/// Service responsible for executing raw network calls to the REST Countries API endpoints.
class CountryService {
  final _client = DioClient.instance;

  static const _fields =
      'name,flags,latlng,capital,region,subregion,population,idd,currencies,cca2';

  Future<List<CountryModel>> searchByName(String name) async {
    try {
      final res = await _client.v3.get(
        '/name/$name',
        queryParameters: {'fields': _fields},
      );
      return _parseList(res.data);
    } catch (e) {
      throw _client.handleError(e);
    }
  }

  Future<List<CountryModel>> searchByNameExact(String name) async {
    try {
      final res = await _client.v3.get(
        '/name/$name',
        queryParameters: {
          'fields': _fields,
          'fullText': 'true',
        },
      );
      return _parseList(res.data);
    } catch (e) {
      throw _client.handleError(e);
    }
  }

  Future<List<String>> countriesByCallingCode(String callingCode) async {
    final code = callingCode.replaceAll('+', '').trim();
    try {
      final res = await _client.v2.get('/callingcode/$code');
      return _parseNameList(res.data);
    } catch (e) {
      throw _client.handleError(e);
    }
  }

  Future<List<String>> countriesByCurrency(String currencyCode) async {
    try {
      final res = await _client.v2.get('/currency/$currencyCode');
      return _parseNameList(res.data);
    } catch (e) {
      throw _client.handleError(e);
    }
  }

  List<CountryModel> _parseList(dynamic data) {
    if (data is! List) throw const AppException('Unexpected response format.');
    return data
        .whereType<Map<String, dynamic>>()
        .map(CountryModel.fromJson)
        .toList();
  }

  List<String> _parseNameList(dynamic data) {
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map((m) => m['name']?.toString() ?? '')
        .where((n) => n.isNotEmpty)
        .toList();
  }
}
