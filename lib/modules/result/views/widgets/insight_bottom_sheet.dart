import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/view_state.dart';
import '../../controllers/result_controller.dart';

/// Bottom sheet display mapping other countries that share the same calling code or currency.
class InsightBottomSheet extends StatelessWidget {
  final ResultController controller;

  const InsightBottomSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Obx(() {
                      final type = controller.insightType.value;
                      String title = 'Same Info';
                      String subtitle = 'Countries with same info:';

                      if (type == InsightType.currency) {
                        final currency = controller.country.currencyName ??
                            controller.country.currencyCode ??
                            '';
                        title = 'Same Currency ($currency)';
                        subtitle = 'Countries using the same currency:';
                      } else if (type == InsightType.callingCode) {
                        final code = controller.country.callingCode ?? '';
                        title = 'Same Calling Code ($code)';
                        subtitle = 'Countries using the same calling code:';
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black54),
                    onPressed: () => Get.back(),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Content Section
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Obx(() => _buildContent(context)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (controller.insightState.value) {
      case ViewState.loading:
      case ViewState.initial:
        return const SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );

      case ViewState.success:
        final allItems = controller.insightItems;
        final isExpanded = controller.isInsightExpanded.value;
        final displayItems = isExpanded ? allItems : allItems.take(6).toList();
        final hasMore = !isExpanded && allItems.length > 6;
        final remainingCount = allItems.length - 6;

        return Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            ...displayItems.map((item) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade200, width: 1.5),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                )),
            if (hasMore)
              GestureDetector(
                onTap: () => controller.isInsightExpanded.value = true,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5C60F5),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    '...and $remainingCount more',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        );

      case ViewState.empty:
        return const SizedBox(
          height: 100,
          child: Center(
            child: Text(
              'No countries found.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        );

      case ViewState.error:
        return const SizedBox(
          height: 100,
          child: Center(
            child: Text(
              'Failed to load data.',
              style: TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
        );
    }
  }
}
