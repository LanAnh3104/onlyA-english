import 'package:get/get.dart';
import 'package:onlya_english/app/modules/notifications/controllers/notification_controller.dart';
import 'package:onlya_english/app/services/personalization_service.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put(NotificationController());
    Get.put(PersonalizationService());
  }
}
