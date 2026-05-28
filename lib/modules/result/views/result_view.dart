import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/result_controller.dart';
import '../../../data/models/country_model.dart';
import 'widgets/insight_bottom_sheet.dart';

class ResultView extends GetView<ResultController> {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final country = controller.country;
    final numFmt = NumberFormat('#,###');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        titleSpacing: 0,
        title: const Text('Country'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (country.flagUrl != null)
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    country.flagUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.flag_outlined, size: 48, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 24),

            Text(
              country.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${country.region ?? 'N/A'} • ${country.subregion ?? 'N/A'}',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),

            _buildDetailCard(
              icon: Icons.business,
              label: 'CAPITAL',
              value: country.capital ?? 'N/A',
            ),
            const SizedBox(height: 12),

            _buildDetailCard(
              icon: Icons.people,
              label: 'POPULATION',
              value: country.population != null
                  ? numFmt.format(country.population)
                  : 'N/A',
            ),
            const SizedBox(height: 12),

            _buildDetailCard(
              icon: Icons.explore,
              label: 'COORDINATES',
              value: _formatCoordinates(country.latitude, country.longitude),
            ),
            const SizedBox(height: 12),

            _buildDetailCard(
              icon: Icons.phone,
              label: 'CALLING CODE',
              value: country.callingCode ?? 'N/A',
              trailing: const Icon(Icons.open_in_new, color: Colors.blue, size: 20),
              onTap: () => _showInsight(
                context,
                loader: controller.loadCallingCodeInsight,
              ),
            ),
            const SizedBox(height: 12),

            _buildDetailCard(
              icon: Icons.payments,
              label: 'CURRENCY',
              value: country.currencyDisplay,
              trailing: const Icon(Icons.info_outline, color: Colors.blue, size: 20),
              onTap: () => _showInsight(
                context,
                loader: controller.loadCurrencyInsight,
              ),
            ),
            const SizedBox(height: 12),

            _buildLocationCard(country.cca2),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final cardContent = Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: Colors.grey.shade600),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                child: cardContent,
              )
            : cardContent,
      ),
    );
  }

  Widget _buildLocationCard(String? cca2) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.map, size: 22, color: Colors.grey.shade600),
              const SizedBox(width: 16),
              Text(
                'LOCATION',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: cca2 != null
                  ? Image.network(
                      'https://raw.githubusercontent.com/djaiss/mapsicon/master/all/${cca2.toLowerCase()}/128.png',
                      height: 100,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(
                          Icons.map_outlined,
                          size: 48,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.map_outlined,
                        size: 48,
                        color: Colors.grey,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }



  String _formatCoordinates(double? lat, double? lng) {
    if (lat == null || lng == null) return 'N/A';
    final latDirection = lat >= 0 ? 'N' : 'S';
    final lngDirection = lng >= 0 ? 'E' : 'W';
    return '${lat.abs().toStringAsFixed(4)}° $latDirection, ${lng.abs().toStringAsFixed(4)}° $lngDirection';
  }

  Future<void> _showInsight(
    BuildContext context, {
    required Future<void> Function() loader,
  }) async {
    controller.resetInsight();

    loader();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => InsightBottomSheet(controller: controller),
    );

    controller.resetInsight();
  }
}
