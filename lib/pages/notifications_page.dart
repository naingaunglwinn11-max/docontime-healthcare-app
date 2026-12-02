import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'notification_provider.dart'; // Import the NotificationProvider
import 'appointment_creation_page.dart'; // Import your AppointmentCreationPage
import 'dash_board_page.dart'; // Import your DashboardPage
import 'profile_page.dart'; // Import your ProfilePage
import 'package:firebase_auth/firebase_auth.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context), // AppBar section
      body: _buildBody(context), // Body content
      bottomNavigationBar: _buildBottomNavigationBar(context), // Bottom navigation
    );
  }

  /// Builds the app bar for the notifications page.
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      centerTitle: true,
      backgroundColor: Colors.blue[800],
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(4.0),
        child: CircleAvatar(
          backgroundColor: Colors.white,
          radius: 24,
          child: ClipOval(
            child: Icon(Icons.local_hospital_outlined, size: 48),
          ),
        ),
      ),
      title: const Text(
        'Notifications',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.account_circle,
            color: Colors.white,
            size: 32,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                const ProfilePage(previousPage: 'notifications'),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Builds the main body of the notifications page.
  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Appointment Alerts',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Consumer<NotificationProvider>(
              builder: (context, notificationProvider, child) {
                final notifications = notificationProvider.notifications;

                // Check if there are notifications
                if (notifications.isEmpty) {
                  return Center(
                    child: Text(
                      'No notifications yet.',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600],),
                    ),
                  );
                }

                // Render the list of notifications
                return ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return _buildNotificationCard(
                      title: notification.title,
                      message: notification.message,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the bottom navigation bar for navigation between pages.
  BottomNavigationBar _buildBottomNavigationBar(BuildContext context) {
    return BottomNavigationBar(
      backgroundColor: Colors.blue[800],
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.add_circle_outline),
          label: 'Add Appointment',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications),
          label: 'Notifications',
        ),
      ],
      onTap: (index) {
        if (index == 0) {
          // Navigate to the DashboardPage
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DashboardPage(
                uid: FirebaseAuth.instance.currentUser!.uid,
              ),
            ),
          );
        } else if (index == 1) {
          // Navigate to the AppointmentCreationPage
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AppointmentCreationPage()),
          );
        }
      },
    );
  }

  /// Builds an individual notification card.
  Widget _buildNotificationCard({
    required String title,
    required String message,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      elevation: 4,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification title
            Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue[900],),),
            const SizedBox(height: 8.0),
            // Notification message
            Text(message, style: const TextStyle(fontSize: 14, color: Colors.black87,),),
          ],
        ),
      ),
    );
  }
}
