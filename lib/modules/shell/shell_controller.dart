import 'package:get/get.dart';

import '../../core/clock.dart';
import '../../data/storage/local_store.dart';
import '../incidents/incidents_controller.dart';
import '../release_notes/release_notes.dart';

enum ShellTab { home, lookup, incidents }

class ShellController extends GetxController {
  ShellController(this._store, this._clock);

  final LocalStore _store;
  final Clock _clock;

  final tab = ShellTab.home.obs;

  @override
  void onReady() {
    super.onReady();
    showReleaseNotesOnce(_store, _clock.now());
  }

  void select(int index) {
    final next = ShellTab.values[index];
    final incidents = Get.find<IncidentsController>();
    if (next == ShellTab.incidents) incidents.refreshIfOld();
    incidents.setVisible(next == ShellTab.incidents);
    tab.value = next;
  }
}
