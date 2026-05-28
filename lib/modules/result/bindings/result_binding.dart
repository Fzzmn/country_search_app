import 'package:get/get.dart';
import '../controllers/result_controller.dart';

/// Binds dependency injection for the ResultController when navigating to ResultView.
class ResultBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ResultController>(() => ResultController());
  }
}
