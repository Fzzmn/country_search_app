import 'package:get/get.dart';
import '../controllers/home_controller.dart';

/// Binds dependency injection for the HomeController when navigating to HomeView.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
