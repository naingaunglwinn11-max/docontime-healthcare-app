import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'patient_info_page.dart';
import 'billing_info_page.dart';
import 'support_page.dart';

class ProfilePage extends StatefulWidget {
  final String previousPage;

  const ProfilePage({Key? key, this.previousPage = ''}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserStream() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User is not logged in!");
    }

    return FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: _buildUserProfileStream(),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.blue,
      elevation: 4,
      title: const Text(
        "Profile",
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildUserProfileStream() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: getUserStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(fontSize: 16, color: Colors.redAccent),
            ),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(
            child: Text(
              'User data not found.',
              style: TextStyle(fontSize: 18, color: Colors.black54),
            ),
          );
        }

        final userData = snapshot.data!.data()!;
        return _buildUserProfile(userData);
      },
    );
  }

  Widget _buildUserProfile(Map<String, dynamic> userData) {
    final firstName = userData['firstName'] ?? 'N/A';
    final lastName = userData['lastName'] ?? 'N/A';
    final specialty = userData['specialty'] ?? 'Specialty';
    final phone = userData['phone'] ?? 'N/A';
    final email = userData['email'] ?? 'N/A';

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildProfilePicture(),
          const SizedBox(height: 16),
          _buildUserDetails(firstName, lastName, specialty, phone, email),
          const SizedBox(height: 30),
          _buildProfileOptions(),
        ],
      ),
    );
  }

  Widget _buildProfilePicture() {
    return Hero(
      tag: 'profile-picture',
      child: CircleAvatar(
        radius: 60,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.person, size: 70, color: Colors.white),
      ),
    );
  }

  Widget _buildUserDetails(
      String firstName,
      String lastName,
      String specialty,
      String phone,
      String email,
      ) {
    return Column(
      children: [
        Text(
          '$firstName $lastName',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          specialty,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(height: 8),
        Text(phone, style: const TextStyle(fontSize: 16, color: Colors.black54)),
        const SizedBox(height: 8),
        Text(email, style: const TextStyle(fontSize: 16, color: Colors.black54)),
      ],
    );
  }

  Widget _buildProfileOptions() {
    return Column(
      children: [
        _buildProfileOption(
          icon: Icons.person,
          label: 'Patients Information',
          iconColor: Colors.blue,
          onTap: () => _navigateToPatientInfo(context),
        ),
        _buildProfileOption(
          icon: Icons.receipt_long,
          label: 'Billing Information',
          iconColor: Colors.blue,
          onTap: () => _navigateToPage(context, const BillingInfoPage()),
        ),
        _buildProfileOption(
          icon: Icons.help_outline,
          label: 'Support/Help',
          iconColor: Colors.blue,
          onTap: () => _navigateToPage(context, const SupportPage()),
        ),
        _buildProfileOption(
          icon: Icons.logout,
          label: 'Sign Out',
          iconColor: Colors.red,
          onTap: _signOut,
        ),
      ],
    );
  }

  void _navigateToPatientInfo(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final uid = user.uid;

      FirebaseFirestore.instance
          .collection('appointments')
          .where('uid', isEqualTo: uid)
          .limit(1)
          .get()
          .then((querySnapshot) {
        if (querySnapshot.docs.isNotEmpty) {
          final patientId = querySnapshot.docs.first['patientID'];
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PatientInfoPage(patientId: patientId, uid: uid),
            ),
          );
        } else {
          _showSnackBar('No patient data found!');
        }
      }).catchError((error) {
        _showSnackBar('Error fetching patient data: $error');
      });
    } else {
      _showSnackBar('User not logged in!');
    }
  }

  void _navigateToPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } catch (e) {
      _showSnackBar('Error signing out: $e');
    }
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String label,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}
