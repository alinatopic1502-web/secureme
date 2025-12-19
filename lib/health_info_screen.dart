import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main.dart';

class HealthInfoScreen extends StatefulWidget {
  const HealthInfoScreen({super.key});

  @override
  State<HealthInfoScreen> createState() => _HealthInfoScreenState();
}

class _HealthInfoScreenState extends State<HealthInfoScreen> {
  // Controllers for user input
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _selectedBloodGroup = "A+";
  bool _shareWithSOS = false;
  int _selectedIndex = 2; // Profile tab active
  bool _isEditing = false;
  bool _isLoading = true;
  bool _hasData = false;
  String? _userName;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadHealthInfo();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactNameController.dispose();
    _contactNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadHealthInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _isEditing = true; // Show form for new users
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _userName = user.displayName ?? user.email?.split('@')[0] ?? 'User';
    });

    try {
      final doc = await _firestore
          .collection('healthInfo')
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        setState(() {
          _nameController.text = data['fullName'] ?? '';
          _selectedBloodGroup = data['bloodGroup'] ?? 'A+';
          _contactNameController.text = data['emergencyContactName'] ?? '';
          _contactNumberController.text = data['emergencyContactNumber'] ?? '';
          _notesController.text = data['medicalNotes'] ?? '';
          _shareWithSOS = data['shareWithSOS'] ?? false;
          _hasData = true;
          _isEditing = false; // Show saved data, not editing
          _isLoading = false;
        });
      } else {
        setState(() {
          _hasData = false;
          _isEditing = true; // Show form for new data entry
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isEditing = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading health info: $e')),
        );
      }
    }
  }

  Future<void> _saveInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to save health information')),
      );
      return;
    }

    // Validate required fields
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name')),
      );
      return;
    }

    try {
      await _firestore.collection('healthInfo').doc(user.uid).set({
        'fullName': _nameController.text.trim(),
        'bloodGroup': _selectedBloodGroup,
        'emergencyContactName': _contactNameController.text.trim(),
        'emergencyContactNumber': _contactNumberController.text.trim(),
        'medicalNotes': _notesController.text.trim(),
        'shareWithSOS': _shareWithSOS,
        'updatedAt': FieldValue.serverTimestamp(),
        'userId': user.uid,
        'userEmail': user.email,
      }, SetOptions(merge: true));

      setState(() {
        _hasData = true;
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Information saved successfully! 💾"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving information: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  // Bottom navigation bar
  void _onNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No new notifications")),
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? 
                       (user?.email != null ? user!.email!.split('@')[0] : 'User');

    return Scaffold(
      // 🌊 WAVE HEADER
      body: Column(
        children: [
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
              child: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "$displayName Health Info",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 🌸 CONTENT AREA
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.pinkAccent,
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Edit Button (if data exists and not editing)
                          if (_hasData && !_isEditing)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: _toggleEdit,
                                icon: const Icon(Icons.edit, color: Colors.pinkAccent),
                                label: const Text(
                                  'Edit',
                                  style: TextStyle(color: Colors.pinkAccent),
                                ),
                              ),
                            ),

                          // Display Mode (when data exists and not editing)
                          if (_hasData && !_isEditing) ...[
                            _buildInfoCard('Full Name', _nameController.text),
                            const SizedBox(height: 10),
                            _buildInfoCard('Blood Group', _selectedBloodGroup),
                            const SizedBox(height: 10),
                            _buildInfoCard(
                                'Emergency Contact Name', _contactNameController.text),
                            const SizedBox(height: 10),
                            _buildInfoCard('Emergency Contact Number',
                                _contactNumberController.text),
                            const SizedBox(height: 10),
                            if (_notesController.text.isNotEmpty) ...[
                              _buildInfoCard('Medical Notes', _notesController.text),
                              const SizedBox(height: 10),
                            ],
                            _buildInfoCard('Share with SOS',
                                _shareWithSOS ? 'Yes' : 'No'),
                          ],

                          // Edit Mode (form)
                          if (_isEditing) ...[
                            _buildTextField("Full Name", _nameController),
                            const SizedBox(height: 10),

                            // Blood Group Dropdown
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withValues(alpha: 0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _selectedBloodGroup,
                                decoration: const InputDecoration(
                                  labelText: "Blood Group",
                                  border: InputBorder.none,
                                ),
                                items: [
                                  'A+',
                                  'A-',
                                  'B+',
                                  'B-',
                                  'AB+',
                                  'AB-',
                                  'O+',
                                  'O-'
                                ]
                                    .map((bg) => DropdownMenuItem(
                                        value: bg, child: Text(bg)))
                                    .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedBloodGroup = value!;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: 10),

                            _buildTextField(
                                "Emergency Contact Name", _contactNameController),
                            const SizedBox(height: 10),
                            _buildTextField("Emergency Contact Number",
                                _contactNumberController,
                                keyboard: TextInputType.phone),
                            const SizedBox(height: 10),
                            _buildTextField("Medical Notes", _notesController,
                                maxLines: 3),
                            const SizedBox(height: 15),

                            // Share Info Switch
                            SwitchListTile(
                              title: const Text(
                                "Share Info with SOS",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              activeThumbColor: Colors.pinkAccent,
                              value: _shareWithSOS,
                              onChanged: (value) {
                                setState(() {
                                  _shareWithSOS = value;
                                });
                              },
                            ),
                            const SizedBox(height: 20),

                            // Save Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _saveInfo,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.pinkAccent,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Text(
                                  "Save Info",
                                  style: TextStyle(fontSize: 18, color: Colors.white),
                                ),
                              ),
                            ),

                            // Cancel Button (if editing existing data)
                            if (_hasData) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () {
                                    _loadHealthInfo(); // Reload to cancel changes
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.pinkAccent),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Text(
                                    "Cancel",
                                    style:
                                        TextStyle(fontSize: 18, color: Colors.pinkAccent),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),

      // 🌷 Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTapped,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.notifications), label: "Notifications"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  // TextField builder widget
  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
        ),
      ),
    );
  }

  // Info Card builder for display mode
  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: TextStyle(
                    fontSize: 16,
                    color: value.isEmpty ? Colors.grey[400] : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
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
