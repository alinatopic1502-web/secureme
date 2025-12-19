import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static StreamSubscription<QuerySnapshot>? _alertSubscription;
  static String? _lastAlertId;
  static bool _isInitialized = false;

  static void startListening(BuildContext context) {
    if (_isInitialized) return;
    _isInitialized = true;

    // Get the latest alert first to set as baseline
    _firestore
        .collection('communityAlerts')
        .orderBy('dateTime', descending: true)
        .limit(1)
        .get()
        .then((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        _lastAlertId = snapshot.docs.first.id;
      }

      // Now listen for new alerts
      _alertSubscription = _firestore
          .collection('communityAlerts')
          .orderBy('dateTime', descending: true)
          .limit(1)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          final latestAlert = snapshot.docs.first;
          final currentAlertId = latestAlert.id;

          // Only show notification if it's a new alert (different from last one)
          if (_lastAlertId != null && currentAlertId != _lastAlertId) {
            final data = latestAlert.data();
            final alertTitle = data['title'] ?? 'New Community Alert';
            final alertType = data['type'] ?? 'General';
            
            // Show popup notification
            _showAlertNotification(context, alertTitle, alertType);
            _lastAlertId = currentAlertId;
          } else if (_lastAlertId == null) {
            // First time, just set the ID
            _lastAlertId = currentAlertId;
          }
        }
      });
    });
  }

  static void _showAlertNotification(BuildContext context, String title, String type) {
    // Only show if context is still mounted
    if (!context.mounted) return;

    // Show a dialog/popup notification
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(
              _getAlertIcon(type),
              color: _getAlertColor(type),
              size: 28,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'New Alert!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'New community alert has been posted',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Dismiss'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to community alerts screen
              Navigator.pushNamed(context, '/home');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pinkAccent,
            ),
            child: const Text('View Alert'),
          ),
        ],
      ),
    );
  }

  static IconData _getAlertIcon(String type) {
    switch (type) {
      case 'Weather':
        return Icons.wb_cloudy;
      case 'Fire':
        return Icons.local_fire_department;
      case 'Police':
        return Icons.local_police;
      case 'Medical':
        return Icons.medical_services;
      case 'Missing':
        return Icons.person_search;
      case 'Traffic':
        return Icons.traffic;
      default:
        return Icons.notifications;
    }
  }

  static Color _getAlertColor(String type) {
    switch (type) {
      case 'Weather':
        return Colors.blue;
      case 'Fire':
        return Colors.red;
      case 'Police':
        return Colors.indigo;
      case 'Medical':
        return Colors.green;
      case 'Missing':
        return Colors.orange;
      case 'Traffic':
        return Colors.amber;
      default:
        return Colors.pinkAccent;
    }
  }

  static void stopListening() {
    _alertSubscription?.cancel();
    _alertSubscription = null;
    _isInitialized = false;
    _lastAlertId = null;
  }
}

