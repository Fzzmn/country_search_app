import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/view_state.dart';
import '../controllers/home_controller.dart';
import 'widgets/country_list_item.dart';
import 'widgets/search_field.dart';
import 'widgets/skeleton_list.dart';
import 'widgets/state_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.public, color: Colors.black87),
        titleSpacing: 0,
        title: const Text('Country'),
        elevation: 0,
      ),
      body: Obx(() {
        final isInitial = controller.state.value == ViewState.initial;

        return Stack(
          children: [
            // 1. Header Section (Discover the World)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOutCubic,
              top: isInitial ? 40 : -150,
              left: 24,
              right: 24,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: isInitial ? 1.0 : 0.0,
                child: Column(
                  children: [
                    const Text(
                      'Discover the World',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Search for any country to see detailed statistics and insights.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            // 2. Circular Illustration (Initial State Only)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOutCubic,
              top: isInitial ? 260 : 400,
              left: 24,
              right: 24,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 450),
                opacity: isInitial ? 1.0 : 0.0,
                child: Center(
                  child: CustomPaint(
                    painter: DashedCirclePainter(
                      color: Colors.grey.shade300,
                      strokeWidth: 2.0,
                      dashCount: 40,
                    ),
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: Center(
                        child: Icon(
                          Icons.public_outlined,
                          size: 80,
                          color: Colors.grey.shade300,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 3. Results / Loading / Error
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOutCubic,
              top: isInitial ? 450 : 80,
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 450),
                opacity: isInitial ? 0.0 : 1.0,
                child: IgnorePointer(
                  ignoring: isInitial,
                  child: _buildBody(),
                ),
              ),
            ),

            // 4. Search Input Bar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOutCubic,
              top: isInitial ? 175 : 12,
              left: 16,
              right: 16,
              height: 56,
              child: SearchField(
                controller: controller.searchController,
                onSubmitted: controller.onSubmitted,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildBody() {
    switch (controller.state.value) {
      case ViewState.initial:
        return const SizedBox.shrink();

      case ViewState.loading:
        return const SkeletonList();

      case ViewState.success:
        return RefreshIndicator(
          onRefresh: controller.doRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: controller.suggestions.length,
            itemBuilder: (_, i) {
              final country = controller.suggestions[i];
              return CountryListItem(
                country: country,
                onTap: () {
                  controller.resetToInitial();
                  controller.openResult(country);
                },
              );
            },
          ),
        );

      case ViewState.empty:
        return const StateWidget(
          icon: Icons.search_off,
          message: 'Data not found',
        );

      case ViewState.error:
        return StateWidget(
          icon: Icons.error_outline,
          message: controller.errorMessage.value,
        );
    }
  }
}

class DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashCount;

  DashedCirclePainter({
    required this.color,
    this.strokeWidth = 2.0,
    this.dashCount = 40,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final double radius = size.width / 2;
    final Offset center = Offset(size.width / 2, size.height / 2);

    final double dashAngle = (2 * 3.141592653589793) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      final double startAngle = i * dashAngle;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashAngle / 2,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
