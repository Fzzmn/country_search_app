import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/country_model.dart';
import '../../../data/repositories/country_repository.dart';
import '../../../routes/routes.dart';

class HomeController extends GetxController {
  final _repo = CountryRepository();

  final state = ViewState.initial.obs;
  final suggestions = <CountryModel>[].obs;
  final errorMessage = ''.obs;

  final searchController = TextEditingController();
  Timer? _debounce;
  String _lastQuery = '';

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onTextChanged);
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.removeListener(_onTextChanged);
    searchController.dispose();
    super.onClose();
  }

  void _onTextChanged() {
    final query = searchController.text.trim();

    if (query.isEmpty) {
      _debounce?.cancel();
      _reset();
      return;
    }

    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: AppConstants.debounceMs),
      () => _search(query),
    );
  }

  void onSubmitted(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    _debounce?.cancel();
    _searchExact(query);
  }

  Future<void> _search(String query) async {
    _lastQuery = query;
    state.value = ViewState.loading;

    try {
      final results = await _repo.searchByName(query);
      _applyResults(results, query);
    } on AppException catch (e) {
      _handleError(e);
    } catch (_) {
      _setError('Something went wrong. Please try again.');
    }
  }

  Future<void> _searchExact(String query) async {
    _lastQuery = query;
    state.value = ViewState.loading;

    try {
      final results = await _repo.searchByNameExact(query);
      _applyResults(results, query);
    } on AppException catch (e) {
      if (e.statusCode == 404) {
        await _search(query);
      } else {
        _handleError(e);
      }
    } catch (_) {
      _setError('Something went wrong. Please try again.');
    }
  }

  Future<void> doRefresh() async {
    if (_lastQuery.isEmpty) return;
    _repo.clearCache();
    await _search(_lastQuery);
  }

  void _applyResults(List<CountryModel> results, String query) {
    if (results.isEmpty) {
      state.value = ViewState.empty;
      suggestions.clear();
      return;
    }

    final q = query.toLowerCase();

    var filtered = results.where((c) {
      final commonMatch = c.name.toLowerCase().contains(q);
      final officialMatch =
          c.officialName?.toLowerCase().contains(q) ?? false;
      return commonMatch || officialMatch;
    }).toList();

    if (filtered.isEmpty) {
      filtered = results;
    }

    // Prioritize exact or starts-with name matches over contains-only matches
    // to improve relevance for short queries (e.g., placing "India" and "Indonesia" first for "in").
    filtered.sort((a, b) {
      final aName = a.name.toLowerCase();
      final bName = b.name.toLowerCase();
      final aOfficial = a.officialName?.toLowerCase() ?? '';
      final bOfficial = b.officialName?.toLowerCase() ?? '';

      final aStartsCommon = aName.startsWith(q);
      final bStartsCommon = bName.startsWith(q);
      if (aStartsCommon && !bStartsCommon) return -1;
      if (!aStartsCommon && bStartsCommon) return 1;

      final aStartsOfficial = aOfficial.startsWith(q);
      final bStartsOfficial = bOfficial.startsWith(q);
      if (aStartsOfficial && !bStartsOfficial) return -1;
      if (!aStartsOfficial && bStartsOfficial) return 1;

      final aIndexCommon = aName.indexOf(q);
      final bIndexCommon = bName.indexOf(q);
      if (aIndexCommon != bIndexCommon) {
        if (aIndexCommon != -1 && bIndexCommon != -1) {
          return aIndexCommon.compareTo(bIndexCommon);
        }
        if (aIndexCommon != -1) return -1;
        if (bIndexCommon != -1) return 1;
      }

      final aIndexOfficial = aOfficial.indexOf(q);
      final bIndexOfficial = bOfficial.indexOf(q);
      if (aIndexOfficial != bIndexOfficial) {
        if (aIndexOfficial != -1 && bIndexOfficial != -1) {
          return aIndexOfficial.compareTo(bIndexOfficial);
        }
        if (aIndexOfficial != -1) return -1;
        if (bIndexOfficial != -1) return 1;
      }

      return aName.compareTo(bName);
    });

    suggestions.assignAll(
      filtered.take(AppConstants.maxSuggestions).toList(),
    );
    state.value =
        filtered.isEmpty ? ViewState.empty : ViewState.success;
  }

  void _handleError(AppException e) {
    if (e.statusCode == 404) {
      state.value = ViewState.empty;
      suggestions.clear();
    } else {
      _setError(e.message);
    }
  }

  void _setError(String msg) {
    state.value = ViewState.error;
    errorMessage.value = msg;
  }

  void resetToInitial() {
    _debounce?.cancel();
    searchController.clear();
    _lastQuery = '';
    _reset();
  }

  void _reset() {
    state.value = ViewState.initial;
    suggestions.clear();
    errorMessage.value = '';
  }

  void openResult(CountryModel country) {
    Get.toNamed(Routes.result, arguments: country);
  }
}
