class CountryModel {
  final String name;
  final String? officialName;
  final String? flagUrl;
  final double? latitude;
  final double? longitude;
  final String? capital;
  final String? region;
  final String? subregion;
  final int? population;
  final String? callingCode;
  final String? currencyCode;
  final String? currencyName;
  final String? currencySymbol;
  final String? cca2;

  const CountryModel({
    required this.name,
    this.officialName,
    this.flagUrl,
    this.latitude,
    this.longitude,
    this.capital,
    this.region,
    this.subregion,
    this.population,
    this.callingCode,
    this.currencyCode,
    this.currencyName,
    this.currencySymbol,
    this.cca2,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    final nameMap = json['name'] as Map<String, dynamic>?;
    final name = nameMap?['common']?.toString() ?? '';
    final officialName = nameMap?['official']?.toString();

    final flagsMap = json['flags'] as Map<String, dynamic>?;
    final flagUrl =
        flagsMap?['png']?.toString() ?? flagsMap?['svg']?.toString();

    final latlng = json['latlng'] as List?;
    final latitude = latlng != null && latlng.isNotEmpty
        ? (latlng[0] as num).toDouble()
        : null;
    final longitude = latlng != null && latlng.length > 1
        ? (latlng[1] as num).toDouble()
        : null;

    final capitalList = json['capital'] as List?;
    final capital = capitalList != null && capitalList.isNotEmpty
        ? capitalList.first?.toString()
        : null;

    final region = json['region']?.toString();
    final subregion = json['subregion']?.toString();

    final population = json['population'] as int?;

    final iddMap = json['idd'] as Map<String, dynamic>?;
    final root = iddMap?['root']?.toString() ?? '';
    final suffixes = iddMap?['suffixes'] as List?;
    String? callingCode;
    if (root.isNotEmpty) {
      final suffix = suffixes != null && suffixes.isNotEmpty
          ? suffixes.first.toString()
          : '';
      callingCode = '$root$suffix';
    }

    final currenciesMap = json['currencies'] as Map<String, dynamic>?;
    String? currencyCode;
    String? currencyName;
    String? currencySymbol;
    if (currenciesMap != null && currenciesMap.isNotEmpty) {
      currencyCode = currenciesMap.keys.first;
      final currencyData = currenciesMap.values.first as Map<String, dynamic>?;
      currencyName = currencyData?['name']?.toString();
      currencySymbol = currencyData?['symbol']?.toString();
    }

    final cca2 = json['cca2']?.toString();

    return CountryModel(
      name: name,
      officialName: officialName,
      flagUrl: flagUrl,
      latitude: latitude,
      longitude: longitude,
      capital: capital,
      region: region,
      subregion: subregion,
      population: population,
      callingCode: callingCode,
      currencyCode: currencyCode,
      currencyName: currencyName,
      currencySymbol: currencySymbol,
      cca2: cca2,
    );
  }

  String get currencyDisplay {
    if (currencyCode == null) return 'N/A';
    final parts = <String>[currencyCode!];
    if (currencyName != null) parts.add(currencyName!);
    if (currencySymbol != null) parts.add('(${currencySymbol!})');
    return parts.join(' · ');
  }
}
