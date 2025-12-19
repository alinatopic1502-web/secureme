import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// -----------------------------
/// Helper functions (top-level)
/// -----------------------------
IconData getAlertIcon(String type) {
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

Color getAlertColor(String type) {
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

/// -----------------------------
/// Alert model
/// -----------------------------
class AlertModel {
  final String id;
  final String type;
  final String title;
  final String description;
  final String location;
  final DateTime dateTime;
  final String fullDescription;
  final String safetyInstructions;

  AlertModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.location,
    required this.dateTime,
    required this.fullDescription,
    required this.safetyInstructions,
  });
}

/// -----------------------------
/// Main screen
/// -----------------------------
class CommunityAlertsScreen extends StatefulWidget {
  const CommunityAlertsScreen({super.key});

  @override
  State<CommunityAlertsScreen> createState() => _CommunityAlertsScreenState();
}

class _CommunityAlertsScreenState extends State<CommunityAlertsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  List<AlertModel> _alerts = [];
  List<AlertModel> _filteredAlerts = [];
  bool _isLoading = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<String> _filters = [
    'All',
    'Weather',
    'Fire',
    'Police',
    'Medical',
    'Missing',
    'Traffic'
  ];

  @override
  void initState() {
    super.initState();
    _loadAlerts();
    _searchController.addListener(_filterAlerts);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterAlerts);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAlerts() async {
    setState(() => _isLoading = true);

    try {
      final snapshot = await _firestore
          .collection('communityAlerts')
          .orderBy('dateTime', descending: true)
          .get();

      final alerts = snapshot.docs.map((doc) {
        final data = doc.data();
        return AlertModel(
          id: doc.id,
          type: (data['type'] as String?) ?? 'General',
          title: (data['title'] as String?) ?? '',
          description: (data['description'] as String?) ?? '',
          location: (data['location'] as String?) ?? '',
          dateTime:
              (data['dateTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
          fullDescription:
              (data['fullDescription'] as String?) ?? (data['description'] as String?) ?? '',
          safetyInstructions:
              (data['safetyInstructions'] as String?) ?? '• Stay safe and follow local authorities',
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _alerts = alerts;
        // apply current filter & search
        _filterAlerts();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading alerts: $e')),
      );
    }
  }

  /// Local sample alerts (unused by default, but kept for dev/testing)
  List<AlertModel> _getSampleAlerts() {
    return [
      AlertModel(
        id: '1',
        type: 'Traffic',
        title: 'Road Blocked Due to Accident',
        description:
            'Major accident on Main Street. Traffic is being diverted. Please use alternate routes.',
        location: 'Main Street & 5th Avenue',
        dateTime: DateTime.now().subtract(const Duration(hours: 2)),
        fullDescription:
            'A major traffic accident has occurred at the intersection of Main Street and 5th Avenue. Emergency services are on the scene. The road is completely blocked in both directions. Motorists are advised to use alternate routes via Oak Street or Park Avenue. Expected clearance time: 2-3 hours.',
        safetyInstructions:
            '• Avoid the area if possible\n• Follow traffic detour signs\n• Drive carefully in surrounding areas',
      ),
    ];
  }

  void _filterAlerts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredAlerts = _alerts.where((alert) {
        final matchesFilter = _selectedFilter == 'All' || alert.type == _selectedFilter;
        final matchesSearch = query.isEmpty ||
            alert.title.toLowerCase().contains(query) ||
            alert.location.toLowerCase().contains(query) ||
            alert.description.toLowerCase().contains(query);
        return matchesFilter && matchesSearch;
      }).toList();
    });
  }

  void _onFilterSelected(String filter) {
    setState(() => _selectedFilter = filter);
    _filterAlerts();
  }

  void _showAlertDetails(AlertModel alert) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AlertDetailsSheet(
        alert: alert,
        onDelete: () => _deleteAlert(alert),
      ),
    );
  }

  Future<void> _deleteAlert(AlertModel alert) async {
    if (!mounted) return;
    try {
      await _firestore.collection('communityAlerts').doc(alert.id).delete();

      // update local list
      setState(() {
        _alerts.removeWhere((a) => a.id == alert.id);
        _filterAlerts();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alert deleted successfully'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting alert: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAddAlertDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddAlertSheet(
        onAlertAdded: (alert) async {
          // Save to Firestore
          try {
            final docRef = await _firestore.collection('communityAlerts').add({
              'type': alert.type,
              'title': alert.title,
              'description': alert.description,
              'location': alert.location,
              'dateTime': Timestamp.fromDate(alert.dateTime),
              'fullDescription': alert.fullDescription,
              'safetyInstructions': alert.safetyInstructions,
              'createdBy': FirebaseAuth.instance.currentUser?.uid,
              'createdAt': FieldValue.serverTimestamp(),
            });

            if (!mounted) return;
            setState(() {
              final updatedAlert = AlertModel(
                id: docRef.id,
                type: alert.type,
                title: alert.title,
                description: alert.description,
                location: alert.location,
                dateTime: alert.dateTime,
                fullDescription: alert.fullDescription,
                safetyInstructions: alert.safetyInstructions,
              );
              _alerts.insert(0, updatedAlert);
              _filterAlerts();
            });

            Navigator.pop(context); 

            // show popup dialog that a new alert is added
            _showNewAlertNotification(context, alert.title, alert.type);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Alert added successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error saving alert: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildAlertCard(AlertModel alert) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () => _showAlertDetails(alert),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Alert Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: getAlertColor(alert.type).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  getAlertIcon(alert.type),
                  color: getAlertColor(alert.type),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              // Alert Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      alert.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            alert.location,
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          _formatDateTime(alert.dateTime),
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  void _showNewAlertNotification(BuildContext context, String title, String type) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(getAlertIcon(type), color: getAlertColor(type), size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('New Alert!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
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
                  Expanded(
                    child: Text(
                      'New community alert has been posted',
                      style: TextStyle(fontSize: 14, color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Dismiss')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F2),
      appBar: AppBar(
        title: const Text(
          'Community Alerts',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFFFF9AA2),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              _loadAlerts();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing alerts...'), duration: Duration(seconds: 1)),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search alerts by name, location, or date...',
                prefixIcon: const Icon(Icons.search, color: Colors.pinkAccent),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          _filterAlerts();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.pinkAccent, width: 2),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),

          // Filter Chips
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) => _onFilterSelected(filter),
                    selectedColor: Colors.pinkAccent,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    backgroundColor: Colors.grey[200],
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                );
              },
            ),
          ),

          // Alerts List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.pinkAccent))
                : _filteredAlerts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off, size: 80, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text('No Community Alerts at the moment.',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey[600])),
                            const SizedBox(height: 8),
                            Text('Stay safe!', style: TextStyle(fontSize: 16, color: Colors.grey[500])),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async => await _loadAlerts(),
                        color: Colors.pinkAccent,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredAlerts.length,
                          itemBuilder: (context, index) {
                            final alert = _filteredAlerts[index];
                            return _buildAlertCard(alert);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAlertDialog(context),
        backgroundColor: const Color(0xFFFF9AA2),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Alert', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

/// -----------------------------
/// Details sheet (Stateless) - uses top-level helpers
/// -----------------------------
class AlertDetailsSheet extends StatelessWidget {
  final AlertModel alert;
  final VoidCallback onDelete;

  const AlertDetailsSheet({super.key, required this.alert, required this.onDelete});

  String _formatFullDateTime(DateTime dateTime) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
    final amPm = dateTime.hour >= 12 ? 'PM' : 'AM';
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year} at $hour:$minute $amPm';
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Alert'),
          content: Text('Are you sure you want to delete "${alert.title}"? This action cannot be undone.'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // close details sheet
                // short delay to ensure UI updates before delete callback
                await Future.delayed(const Duration(milliseconds: 100));
                onDelete();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      child: Column(
        children: [
          // handle
          Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: getAlertColor(alert.type).withOpacity(0.15), borderRadius: BorderRadius.circular(15)),
                    child: Icon(getAlertIcon(alert.type), color: getAlertColor(alert.type), size: 32),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(alert.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: getAlertColor(alert.type), borderRadius: BorderRadius.circular(12)),
                        child: Text(alert.type, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  ),
                ]),
                const SizedBox(height: 24),
                const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                Text(alert.fullDescription, style: TextStyle(fontSize: 15, color: Colors.grey[700], height: 1.5)),
                const SizedBox(height: 24),
                const Text('Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                Row(children: [Icon(Icons.location_on, color: Colors.pinkAccent), const SizedBox(width: 8), Expanded(child: Text(alert.location, style: TextStyle(fontSize: 15, color: Colors.grey[700])))]),
                const SizedBox(height: 24),
                const Text('Safety Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange[200]!)),
                  child: Text(alert.safetyInstructions, style: TextStyle(fontSize: 15, color: Colors.orange[900], height: 1.6)),
                ),
                const SizedBox(height: 24),
                Row(children: [Icon(Icons.access_time, size: 18, color: Colors.grey[600]), const SizedBox(width: 8), Text(_formatFullDateTime(alert.dateTime), style: TextStyle(fontSize: 14, color: Colors.grey[600]))]),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calling emergency services...'), backgroundColor: Colors.red));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.phone, color: Colors.white), SizedBox(width: 8), Text('Emergency Contact', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white))]),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _showDeleteConfirmation(context),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red, width: 2), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.delete_outline, color: Colors.red), SizedBox(width: 8), Text('Delete Alert', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red))]),
                  ),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// -----------------------------
/// Add Alert bottom sheet
/// -----------------------------
class AddAlertSheet extends StatefulWidget {
  final Function(AlertModel) onAlertAdded;

  const AddAlertSheet({super.key, required this.onAlertAdded});

  @override
  State<AddAlertSheet> createState() => _AddAlertSheetState();
}

class _AddAlertSheetState extends State<AddAlertSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _fullDescriptionController = TextEditingController();
  final _safetyInstructionsController = TextEditingController();
  String _selectedType = 'Traffic';

  final List<String> _alertTypes = ['Weather', 'Fire', 'Police', 'Medical', 'Missing', 'Traffic'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _fullDescriptionController.dispose();
    _safetyInstructionsController.dispose();
    super.dispose();
  }

  void _submitAlert() {
    if (_formKey.currentState!.validate()) {
      final newAlert = AlertModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _selectedType,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        dateTime: DateTime.now(),
        fullDescription: _fullDescriptionController.text.trim().isNotEmpty
            ? _fullDescriptionController.text.trim()
            : _descriptionController.text.trim(),
        safetyInstructions: _safetyInstructionsController.text.trim().isNotEmpty
            ? _safetyInstructionsController.text.trim()
            : '• Stay safe and follow local authorities\n• Avoid the area if possible\n• Share this information responsibly',
      );
      widget.onAlertAdded(newAlert);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      child: Column(children: [
        // handle
        Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
        // header
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Add Community Alert', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ]),
        ),
        Expanded(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Alert Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey[300]!)),
                  child: DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: const InputDecoration(border: InputBorder.none),
                    items: _alertTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                    onChanged: (value) => setState(() => _selectedType = value!),
                  ),
                ),
                const SizedBox(height: 20),

                const Text('Title *', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(hintText: 'e.g., Road Blocked Due to Accident', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter a title' : null,
                ),
                const SizedBox(height: 20),

                const Text('Short Description *', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: InputDecoration(hintText: 'Brief description (1-2 lines)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter a description' : null,
                ),
                const SizedBox(height: 20),

                const Text('Location *', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(hintText: 'e.g., Main Street & 5th Avenue', prefixIcon: const Icon(Icons.location_on), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50]),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter a location' : null,
                ),
                const SizedBox(height: 20),

                const Text('Full Description (Optional)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                TextFormField(controller: _fullDescriptionController, maxLines: 4, decoration: InputDecoration(hintText: 'Detailed description of the alert...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50])),
                const SizedBox(height: 20),

                const Text('Safety Instructions (Optional)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                TextFormField(controller: _safetyInstructionsController, maxLines: 3, decoration: InputDecoration(hintText: 'e.g., • Avoid the area\n• Follow detour signs', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey[50])),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitAlert,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF9AA2), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: const Text('Add Alert', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
