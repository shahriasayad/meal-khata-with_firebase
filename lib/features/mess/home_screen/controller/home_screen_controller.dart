import 'package:get/get.dart';

import '../../expense_screen/controller/expense_screen_controller.dart';

class HomeScreenController extends GetxController {
  HomeScreenController();

  static HomeScreenController get instance =>
      Get.isRegistered<HomeScreenController>()
      ? Get.find<HomeScreenController>()
      : Get.put(HomeScreenController());

  final currentTabIndex = 0.obs;

  void setTabIndex(int index) {
    currentTabIndex.value = index;
  }

  void openMealsTab() {
    currentTabIndex.value = 1;
  }

  void openExpensesTab({int segment = 0}) {
    if (Get.isRegistered<ExpenseScreenController>()) {
      Get.find<ExpenseScreenController>().setSegment(segment);
    } else {
      ExpenseScreenController.instance.setSegment(segment);
    }
    currentTabIndex.value = 2;
  }
}
