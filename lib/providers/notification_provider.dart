import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/logger.dart';
import 'repository_providers.dart';
import 'user_provider.dart';

enum AppNotificationType {
  requestPublished,
  donorBroadcast,
  donorAccepted,
  donorArrived,
  screeningPassed,
  screeningFailed,
  unitCollected,
  bloodIssued,
  requestFulfilled,
  requestClosed,
  inventory,
  staff,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.audiences,
    required this.type,
    this.requestId,
    this.route,
    this.readByAudiences = const [],
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final List<UserRole> audiences;
  final AppNotificationType type;
  final String? requestId;
  final String? route;
  final List<UserRole> readByAudiences;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawAudiences = json['audiences'] as List<dynamic>? ?? const [];
    final audiences = rawAudiences
        .map((role) => UserRole.values.byName(role as String))
        .toList();
    final legacyRead = json['read'] as bool? ?? false;
    final rawReadByAudiences =
        json['readByAudiences'] as List<dynamic>? ?? const [];
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      audiences: audiences,
      type: AppNotificationType.values.byName(
        json['type'] as String? ?? AppNotificationType.requestPublished.name,
      ),
      requestId: json['requestId'] as String?,
      route: json['route'] as String?,
      readByAudiences: legacyRead
          ? audiences
          : rawReadByAudiences
                .map((role) => UserRole.values.byName(role as String))
                .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'audiences': audiences.map((role) => role.name).toList(),
      'type': type.name,
      'requestId': requestId,
      'route': route,
      'readByAudiences': readByAudiences.map((role) => role.name).toList(),
    };
  }

  bool isReadFor(UserRole role) {
    return readByAudiences.contains(role);
  }

  AppNotification copyWith({List<UserRole>? readByAudiences}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      audiences: audiences,
      type: type,
      requestId: requestId,
      route: route,
      readByAudiences: readByAudiences ?? this.readByAudiences,
    );
  }

  IconData get icon {
    switch (type) {
      case AppNotificationType.requestPublished:
        return Icons.bloodtype;
      case AppNotificationType.donorBroadcast:
        return Icons.campaign;
      case AppNotificationType.donorAccepted:
        return Icons.volunteer_activism;
      case AppNotificationType.donorArrived:
        return Icons.login;
      case AppNotificationType.screeningPassed:
        return Icons.health_and_safety;
      case AppNotificationType.screeningFailed:
        return Icons.block;
      case AppNotificationType.unitCollected:
        return Icons.water_drop;
      case AppNotificationType.bloodIssued:
        return Icons.local_hospital;
      case AppNotificationType.requestFulfilled:
        return Icons.task_alt;
      case AppNotificationType.requestClosed:
        return Icons.check_circle;
      case AppNotificationType.inventory:
        return Icons.inventory_2;
      case AppNotificationType.staff:
        return Icons.badge;
    }
  }
}

class NotificationState {
  const NotificationState({required this.items});

  factory NotificationState.initial() {
    return const NotificationState(items: []);
  }

  factory NotificationState.fromJson(Map<String, dynamic> json) {
    return NotificationState(
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => AppNotification.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<AppNotification> items;

  Map<String, dynamic> toJson() {
    return {'items': items.map((item) => item.toJson()).toList()};
  }

  List<AppNotification> forRole(UserRole role) {
    return items
        .where((item) => item.audiences.contains(role))
        .toList(growable: false);
  }

  int unreadForRole(UserRole role) {
    return forRole(role).where((item) => !item.isReadFor(role)).length;
  }

  NotificationState copyWith({List<AppNotification>? items}) {
    return NotificationState(items: items ?? this.items);
  }
}

class NotificationNotifier extends Notifier<NotificationState> {
  static const _storageKey = 'notification_state_v1';
  static const _maxStoredNotifications = 80;

  @override
  NotificationState build() {
    return _loadFromStorage();
  }

  String add({
    String? id,
    required String title,
    required String body,
    required List<UserRole> audiences,
    required AppNotificationType type,
    String? requestId,
    String? route,
  }) {
    final notificationId =
        id ?? 'NOTIF-${DateTime.now().microsecondsSinceEpoch}';
    if (state.items.any((item) => item.id == notificationId)) {
      return notificationId;
    }

    final notification = AppNotification(
      id: notificationId,
      title: title,
      body: body,
      createdAt: DateTime.now(),
      audiences: audiences,
      type: type,
      requestId: requestId,
      route: route,
    );
    state = state.copyWith(
      items: [
        notification,
        ...state.items,
      ].take(_maxStoredNotifications).toList(),
    );
    _persist();
    return notificationId;
  }

  void markRead(String notificationId, UserRole role) {
    state = state.copyWith(
      items: state.items
          .map(
            (item) => item.id == notificationId
                ? item.copyWith(
                    readByAudiences: {...item.readByAudiences, role}.toList(),
                  )
                : item,
          )
          .toList(),
    );
    _persist();
  }

  void markAllRead(UserRole role) {
    state = state.copyWith(
      items: state.items
          .map(
            (item) => item.audiences.contains(role)
                ? item.copyWith(
                    readByAudiences: {...item.readByAudiences, role}.toList(),
                  )
                : item,
          )
          .toList(),
    );
    _persist();
  }

  void clearForRole(UserRole role) {
    state = state.copyWith(
      items: state.items
          .where((item) => !item.audiences.contains(role))
          .toList(),
    );
    _persist();
  }

  NotificationState _loadFromStorage() {
    final storage = ref.read(appStorageProvider);
    final storedState = storage.getString(_storageKey);
    if (storedState == null) return NotificationState.initial();

    try {
      final decoded = jsonDecode(storedState) as Map<String, dynamic>;
      final restoredState = NotificationState.fromJson(decoded);
      AppLogger.info(
        'Notification state loaded from storage',
        tag: 'NotificationProvider',
      );
      return restoredState;
    } on FormatException catch (e, st) {
      AppLogger.warning(
        'Invalid stored notification state format',
        tag: 'NotificationProvider',
        error: e,
        stackTrace: st,
      );
      unawaited(storage.remove(_storageKey));
    } on TypeError catch (e, st) {
      AppLogger.warning(
        'Type error loading notification state',
        tag: 'NotificationProvider',
        error: e,
        stackTrace: st,
      );
      unawaited(storage.remove(_storageKey));
    } on ArgumentError catch (e, st) {
      AppLogger.warning(
        'Argument error loading notification state',
        tag: 'NotificationProvider',
        error: e,
        stackTrace: st,
      );
      unawaited(storage.remove(_storageKey));
    }
    return NotificationState.initial();
  }

  Future<void> _persist() async {
    final storage = ref.read(appStorageProvider);
    try {
      await storage.saveString(_storageKey, jsonEncode(state.toJson()));
      AppLogger.debug(
        'Notification state persisted',
        tag: 'NotificationProvider',
      );
    } catch (e, st) {
      AppLogger.error(
        'Failed to persist notification state',
        tag: 'NotificationProvider',
        error: e,
        stackTrace: st,
      );
    }
  }
}

final notificationProvider =
    NotifierProvider<NotificationNotifier, NotificationState>(
      NotificationNotifier.new,
    );

final roleNotificationsProvider =
    Provider.family<List<AppNotification>, UserRole>((ref, role) {
      return ref.watch(notificationProvider).forRole(role);
    });

final unreadNotificationCountProvider = Provider.family<int, UserRole>((
  ref,
  role,
) {
  return ref.watch(notificationProvider).unreadForRole(role);
});
