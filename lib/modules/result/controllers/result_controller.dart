import 'package:get/get.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/country_model.dart';
import '../../../data/repositories/country_repository.dart';

enum InsightType { currency, callingCode }

/// Controller managing detailed country insights (calling codes and currencies).
class ResultController extends GetxController {
  final _repo = CountryRepository();

  late final CountryModel country;

  final insightState = ViewState.initial.obs;
  final insightItems = <String>[].obs;
  final insightTitle = ''.obs;
  final insightType = Rxn<InsightType>();
  final isInsightExpanded = false.obs;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is CountryModel) {
      country = arg;
    } else {
      Get.back();
    }
  }

  Future<void> loadCallingCodeInsight() async {
    insightType.value = InsightType.callingCode;
    final code = country.callingCode;
    if (code == null || code.isEmpty) {
      insightTitle.value = 'Calling Code';
      insightState.value = ViewState.empty;
      insightItems.clear();
      return;
    }

    insightTitle.value = 'Countries with calling code $code';
    await _loadInsight(() => _repo.countriesByCallingCode(code));
  }

  Future<void> loadCurrencyInsight() async {
    insightType.value = InsightType.currency;
    final code = country.currencyCode;
    if (code == null || code.isEmpty) {
      insightTitle.value = 'Currency';
      insightState.value = ViewState.empty;
      insightItems.clear();
      return;
    }

    final name = country.currencyName ?? code;
    insightTitle.value = 'Countries using $name ($code)';
    await _loadInsight(() => _repo.countriesByCurrency(code));
  }

  Future<void> _loadInsight(Future<List<String>> Function() fetch) async {
    insightState.value = ViewState.loading;
    insightItems.clear();

    try {
      final items = await fetch();
      if (items.isEmpty) {
        insightState.value = ViewState.empty;
      } else {
        insightItems.assignAll(items);
        insightState.value = ViewState.success;
      }
    } on AppException catch (e) {
      insightState.value = ViewState.error;
      insightItems.clear();
      insightTitle.value = e.message;
    } catch (_) {
      insightState.value = ViewState.error;
      insightItems.clear();
    }
  }

  void resetInsight() {
    insightState.value = ViewState.initial;
    insightItems.clear();
    insightTitle.value = '';
    insightType.value = null;
    isInsightExpanded.value = false;
  }
}
