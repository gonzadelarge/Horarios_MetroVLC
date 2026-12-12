import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_info.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_theme.dart';
import '../../core/time_format.dart';
import '../../data/models/favorite_trip.dart';
import '../../data/services/nearby_direction.dart';
import '../../shared/section_header.dart';
import 'home_controller.dart';
import 'widgets/go_to.dart';
import 'widgets/trip_card.dart';
import '../../l10n/l10n.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const GoToButtons(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.refreshAll(force: true),
          child: Obx(() {
            final trips = controller.orderedTrips;
            // Read these so Obx rebuilds on every tick and data change.
            final now = controller.now.value;
            controller.states.length;
            controller.nearby.highlighted.length;
            controller.nearby.reason.value;
            final showPrompt = controller.nearby.promptVisible.value && trips.isNotEmpty;

            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _header(context, now)),
                if (controller.offline.value && trips.isNotEmpty) const SliverToBoxAdapter(child: _OfflineNote()),
                if (showPrompt) const SliverToBoxAdapter(child: _LocationPrompt()),
                if (trips.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: _EmptyState(onAdd: controller.addTrip))
                else
                  SliverPadding(
                    // Bottom space so the floating buttons do not cover the last card: their
                    // column (40 + 10 + 40 + 10 + 56) and the 16 px margin, plus 24 px of air.
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 196),
                    sliver: SliverList.separated(
                      itemCount: trips.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 28),
                      itemBuilder: (context, i) => _TripGroup(trip: trips[i], now: now),
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

Widget _header(BuildContext context, DateTime now) {
  final t = AppTokens.of(context);
  final day = formatDayLong(now);
  return SectionHeader(
    overline: appName,
    title: '${day[0].toUpperCase()}${day.substring(1)}',
    action: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => Get.toNamed(Routes.about),
          tooltip: l10n.about,
          icon: Icon(Icons.info_outline_rounded, color: t.muted),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: Get.find<HomeController>().addTrip,
          tooltip: l10n.addTrip,
          style: IconButton.styleFrom(
            backgroundColor: t.surface,
            side: BorderSide(color: t.border),
            fixedSize: const Size(48, 48),
          ),
          icon: Icon(Icons.add_rounded, color: t.text),
        ),
      ],
    ),
  );
}

class _TripGroup extends GetView<HomeController> {
  const _TripGroup({required this.trip, required this.now});

  final FavoriteTrip trip;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (i, d) in controller.directionsOf(trip).indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          TripCard(
            direction: d,
            highlight: _highlightLabel(d),
            state: controller.stateOf(d),
            next: controller.nextOf(d),
            connections: controller.connectionsOf(d, controller.nextOf(d)),
            route: controller.routeOf(d),
            durationMinutes: controller.durationOf(d),
            now: now,
            onTap: () => controller.openDay(d),
            onLongPress: () => _confirmDelete(context),
            onDelete: () => _confirmDelete(context),
            onRetry: () => controller.refreshAll(force: true),
          ),
        ],
      ],
    );
  }

  String? _highlightLabel(TripDirection d) {
    if (!controller.nearby.highlighted.contains(d.key)) return null;
    return controller.nearby.reason.value == NearbyReason.learnedPlace ? l10n.highlightLearned : l10n.highlightNear;
  }

  void _confirmDelete(BuildContext context) {
    final t = AppTokens.of(context);
    // Not Get.bottomSheet: it defaults to a transparent background and
    // ignores bottomSheetTheme, so the bottom bar showed through.
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${trip.aName}  ⇄  ${trip.bName}',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: t.text)),
              const SizedBox(height: 6),
              Text(l10n.deleteTripText, style: TextStyle(color: t.muted)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(sheet);
                    controller.deleteTrip(trip);
                  },
                  child: Text(l10n.deleteTrip),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(onPressed: () => Navigator.pop(sheet), child: Text(l10n.cancel)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationPrompt extends GetView<HomeController> {
  const _LocationPrompt();

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final nearby = controller.nearby;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 12, 8),
        decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(radius)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.near_me_rounded, size: 20, color: t.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.locationPromptTitle,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text)),
                      const SizedBox(height: 4),
                      Text(
                        l10n.locationPromptText,
                        style: TextStyle(fontSize: 13, height: 1.4, color: t.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: nearby.dismissPrompt,
                  style: TextButton.styleFrom(foregroundColor: t.muted),
                  child: Text(l10n.notNow),
                ),
                TextButton(onPressed: nearby.enable, child: Text(l10n.enable)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineNote extends StatelessWidget {
  const _OfflineNote();

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 16, color: t.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(l10n.offlineNote,
                style: TextStyle(fontSize: 13, color: t.muted)),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.swap_horiz_rounded, size: 40, color: t.faint),
          const SizedBox(height: 16),
          Text(l10n.emptyTitle,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: t.text)),
          const SizedBox(height: 8),
          Text(
            l10n.emptyText,
            textAlign: TextAlign.center,
            style: TextStyle(color: t.muted, height: 1.4),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addTrip),
          ),
        ],
      ),
    );
  }
}
