import 'package:get/get.dart';

import '../incidents/incidents_controller.dart';

enum ShellTab { home, lookup, incidents }

class ShellController extends GetxController {
  final tab = ShellTab.home.obs;

  void select(int index) {
    final next = ShellTab.values[index];
    final incidents = Get.find<IncidentsController>();
    if (next == ShellTab.incidents) incidents.refreshIfOld();
    incidents.setVisible(next == ShellTab.incidents);
    tab.value = next;
  }
}
