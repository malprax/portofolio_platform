import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../config/site_config.dart';

abstract interface class AnalyticsAdapter {
  Future<void> send(AnalyticsEvent event);
}

class NoopAnalyticsAdapter implements AnalyticsAdapter {
  const NoopAnalyticsAdapter();

  @override
  Future<void> send(AnalyticsEvent event) async {}
}

class InMemoryAnalyticsAdapter implements AnalyticsAdapter {
  final events = <AnalyticsEvent>[];

  @override
  Future<void> send(AnalyticsEvent event) async => events.add(event);
}

class AnalyticsService extends GetxService {
  AnalyticsService({
    AnalyticsAdapter? adapter,
    this.enabled = SiteConfig.analyticsEnabled,
  }) : adapter = adapter ?? const NoopAnalyticsAdapter();

  final AnalyticsAdapter adapter;
  final bool enabled;
  final events = <AnalyticsEvent>[].obs;

  void trackScreen(String route) => track('screen_view', {'route': route});

  void track(String name, [Map<String, String> parameters = const {}]) {
    if (!enabled) return;

    final event = AnalyticsEvent(
      name: name,
      parameters: Map.unmodifiable(parameters),
      timestamp: DateTime.now(),
    );
    events.add(event);
    unawaited(_sendSafely(event));

    if (kDebugMode) debugPrint('Analytics: $name ${event.parameters}');
  }

  Future<void> _sendSafely(AnalyticsEvent event) async {
    try {
      await adapter.send(event);
    } catch (error) {
      if (kDebugMode) debugPrint('Analytics delivery ignored: $error');
    }
  }
}

class AnalyticsEvent {
  final String name;
  final Map<String, String> parameters;
  final DateTime timestamp;

  const AnalyticsEvent({
    required this.name,
    required this.parameters,
    required this.timestamp,
  });
}
