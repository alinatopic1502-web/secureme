import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';


class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  int _selectedIndex = 1; // default selected = home
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const List<Map<String, dynamic>> contacts = [
    {
      "name": "Police",
      "number": "100",
      "icon": Icons.local_police,
      "color": Colors.blue,
    },
    {
      "name": "Ambulance",
      "number": "102",
      "icon": Icons.local_hospital,
      "color": Colors.red,
    },
    {
      "name": "Fire Brigade",
      "number": "101",
      "icon": Icons.fire_extinguisher,
      "color": Colors.orange,
    },
    {
      "name": "Disaster Management",
      "number": "108",
      "icon": Icons.warning,
      "color": Colors.green,
    },
    {
      "name": "Rescue Services",
      "number": "109",
      "icon": Icons.support_agent,
      "color": Colors.purple,
    },
  ];

  Future<void> _triggerSOS() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to use SOS feature'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Show loading message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SOS Triggered! Sending emergency message...'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );

      // Fetch emergency contact from Firestore
      final doc = await _firestore
          .collection('healthInfo')
          .doc(user.uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please add emergency contact in Health Info first'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final data = doc.data()!;
      final emergencyContactNumber = data['emergencyContactNumber'] as String?;
      final emergencyContactName = data['emergencyContactName'] as String? ?? 'Emergency Contact';
      final userName = data['fullName'] as String? ?? user.displayName ?? 'User';

      if (emergencyContactNumber == null || emergencyContactNumber.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Emergency contact number not found. Please update Health Info.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Create SMS message
      final message = '🚨 EMERGENCY ALERT 🚨\n\n'
          'This is an emergency alert from $userName.\n'
          'They have triggered the SOS button and may need immediate assistance.\n\n'
          'Please contact them immediately.\n\n'
          'Sent via SecureMe App';

      // Clean phone number (remove spaces, dashes, etc.)
      final cleanNumber = emergencyContactNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      // Create SMS URL
      final smsUrl = Uri.parse('sms:$cleanNumber?body=${Uri.encodeComponent(message)}');

      // Launch SMS app
      if (await canLaunchUrl(smsUrl)) {
        await launchUrl(smsUrl);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Emergency message sent to $emergencyContactName'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        throw Exception('Could not launch SMS app');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error sending SOS: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No new notifications")),
      );
    } else if (index == 1) {
      Navigator.pushReplacementNamed(context, '/home');
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 🌊 WAVE HEADER
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.25,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF9AA2), Color(0xFFFFB6B9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Center(
                child: Text(
                  "Emergency Contacts",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ),

          // 🌸 LIST OF CONTACTS
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: contact["color"],
                      child: Icon(contact["icon"], color: Colors.white),
                    ),
                    title: Text(
                      contact["name"],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(contact["number"]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _triggerSOS,
        backgroundColor: Colors.red,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        label: const Text(
          'SOS',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ---------------- WAVE CLIPPER ----------------
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
        size.width / 4, size.height, size.width / 2, size.height - 40);
    path.quadraticBezierTo(
        3 / 4 * size.width, size.height - 80, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
