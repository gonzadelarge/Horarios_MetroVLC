import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../home/home_view.dart';
import '../incidents/incidents_controller.dart';
import '../incidents/incidents_view.dart';
import '../lookup/lookup_view.dart';
import 'shell_controller.dart';
import '../../l10n/l10n.dart';

class ShellView extends GetView<ShellController> {
  const ShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final incidents = Get.find<IncidentsController>();
    return Obx(() {
      final count = incidents.unseen.value;
      return Scaffold(
        // All tabs stay alive, so switching keeps their state and data.
        body: IndexedStack(
          index: controller.tab.value.index,
          children: const [HomeView(), LookupView(), IncidentsView()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.tab.value.index,
          onDestinationSelected: controller.select,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.train_outlined),
              selectedIcon: const Icon(Icons.train_rounded),
              label: l10n.tabHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.schedule_outlined),
              selectedIcon: const Icon(Icons.schedule_rounded),
              label: l10n.timetables,
            ),
            NavigationDestination(
              icon: Badge.count(count: count, isLabelVisible: count > 0, child: const Icon(Icons.info_outline_rounded)),
              selectedIcon:
                  Badge.count(count: count, isLabelVisible: count > 0, child: const Icon(Icons.info_rounded)),
              label: l10n.incidents,
            ),
          ],
        ),
      );
    });
  }
}
