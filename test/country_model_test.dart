import 'package:flutter_test/flutter_test.dart';
import 'package:country_search_app/data/models/country_model.dart';

void main() {
  group('CountryModel Parser Tests', () {
    test('should parse valid JSON successfully', () {
      final json = {
        'name': {
          'common': 'Indonesia',
          'official': 'Republic of Indonesia',
        },
        'flags': {
          'png': 'https://flagcdn.com/w320/id.png',
          'svg': 'https://flagcdn.com/id.svg',
        },
        'latlng': [-5.0, 120.0],
        'capital': ['Jakarta'],
        'region': 'Asia',
        'subregion': 'South-Eastern Asia',
        'population': 273523615,
        'idd': {
          'root': '+6',
          'suffixes': ['2'],
        },
        'currencies': {
          'IDR': {
            'name': 'Indonesian rupiah',
            'symbol': 'Rp',
          }
        },
        'cca2': 'ID'
      };

      final model = CountryModel.fromJson(json);

      expect(model.name, 'Indonesia');
      expect(model.officialName, 'Republic of Indonesia');
      expect(model.flagUrl, 'https://flagcdn.com/w320/id.png');
      expect(model.latitude, -5.0);
      expect(model.longitude, 120.0);
      expect(model.capital, 'Jakarta');
      expect(model.region, 'Asia');
      expect(model.subregion, 'South-Eastern Asia');
      expect(model.population, 273523615);
      expect(model.callingCode, '+62');
      expect(model.currencyCode, 'IDR');
      expect(model.currencyName, 'Indonesian rupiah');
      expect(model.currencySymbol, 'Rp');
      expect(model.currencyDisplay, 'IDR · Indonesian rupiah · (Rp)');
      expect(model.cca2, 'ID');
    });

    test('should handle missing or empty fields gracefully', () {
      final json = {
        'name': {
          'common': 'Unknown',
        },
      };

      final model = CountryModel.fromJson(json);

      expect(model.name, 'Unknown');
      expect(model.officialName, isNull);
      expect(model.flagUrl, isNull);
      expect(model.latitude, isNull);
      expect(model.longitude, isNull);
      expect(model.capital, isNull);
      expect(model.region, isNull);
      expect(model.subregion, isNull);
      expect(model.population, isNull);
      expect(model.callingCode, isNull);
      expect(model.currencyCode, isNull);
      expect(model.currencyDisplay, 'N/A');
    });
  });
}
