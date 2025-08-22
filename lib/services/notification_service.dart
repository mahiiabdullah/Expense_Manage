import 'dart:async';
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final _notificationController = StreamController<Map<String, dynamic>>.broadcast();
  
  Stream<Map<String, dynamic>> get notificationStream => _notificationController.stream;

  Future<void> initialize() async {
    // In a real app, initialize Firebase Cloud Messaging or local notifications
    debugPrint('NotificationService initialized');
  }

  Future<void> sendNotification({
    required String title,
    required String body,
    Map<String, dynamic> data = const {},
  }) async {
    // In a real app, this would send to FCM or show local notification
    debugPrint('Notification: $title - $body');
    
    _notificationController.add({
      'title': title,
      'body': body,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    // Show in-app notification or system notification
    await sendNotification(title: title, body: body, data: data ?? {});
  }

  void dispose() {
    _notificationController.close();
  }
}
