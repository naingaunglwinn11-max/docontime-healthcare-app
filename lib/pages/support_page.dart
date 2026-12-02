import 'package:flutter/material.dart';

/// A page displaying support/help information for the user.
class SupportPage extends StatelessWidget {
  const SupportPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A90E2), // Light blue theme for the app bar
        elevation: 0, // Remove shadow under the app bar
        title: const Text(
          'Support/Help',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Navigate back to the previous screen
          },
        ),
      ),
      backgroundColor: Colors.white, // Set the background color for the entire page
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search bar for finding specific help topics
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Material(
                elevation: 8, // Add shadow for a raised effect
                borderRadius: BorderRadius.circular(12), // Rounded corners for the search bar
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for help...', // Placeholder text
                    hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]), // Search icon
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none, // Remove the default border
                    ),
                  ),
                ),
              ),
            ),
            // List of support options
            Expanded(
              child: ListView(
                children: [
                  // FAQ section
                  _buildSupportOption(
                    title: 'FAQ',
                    icon: Icons.question_answer,
                    content: 'Q1: How do I reset my password?\nA: Go to Settings > Account > Reset Password.\n\n'
                        'Q2: How do I update my billing information?\nA: Go to Billing Info > Edit Billing Details.\n\n'
                        'Q3: How can I contact support?\nA: Use the "Contact Support" option below.',
                  ),
                  // Getting Started section
                  _buildSupportOption(
                    title: 'Getting Started',
                    icon: Icons.school,
                    content: 'Step 1: Create an account.\nStep 2: Verify your email.\nStep 3: Log in and start exploring the app.',
                  ),
                  // Troubleshooting section
                  _buildSupportOption(
                    title: 'Troubleshooting',
                    icon: Icons.error_outline,
                    content: '1. If the app is not responding, try restarting it.\n'
                        '2. Ensure your internet connection is stable.\n'
                        '3. Clear cache by going to Settings > Storage > Clear Cache.\n'
                        '4. Update the app to the latest version via the app store.',
                  ),
                  // System Requirements section
                  _buildSupportOption(
                    title: 'System Requirements',
                    icon: Icons.info,
                    content: 'Minimum System Requirements:\n'
                        '1. Android 5.0 or higher.\n'
                        '2. iOS 12.0 or higher.\n'
                        '3. At least 2GB RAM.\n\n'
                        'Recommended:\n'
                        '1. Latest OS version.\n'
                        '2. 4GB+ RAM for smooth performance.',
                  ),
                  // User Guides section
                  _buildSupportOption(
                    title: 'User Guides',
                    icon: Icons.book,
                    content: '1. App Features: Learn how to use the core features of the app.\n'
                        '2. Customization: Personalize your profile and app settings.\n'
                        '3. Notifications: Manage your alerts and notifications.',
                  ),
                  // Contact Support section
                  _buildSupportOption(
                    title: 'Contact Support',
                    icon: Icons.contact_mail,
                    content: 'Email: support@example.invalid\nPhone: 202-555-0100\nLive Chat: Available Mon-Fri, 9 AM - 6 PM.',
                  ),
                  // Live Chat Support section
                  _buildSupportOption(
                    title: 'Live Chat Support',
                    icon: Icons.chat,
                    content: 'Start a live chat with a support agent.\n'
                        'Available Mon-Fri, 9 AM - 6 PM.\n\n'
                        'To start, click on the "Start Live Chat" button below.',
                  ),
                  // Submit a Ticket section
                  _buildSupportOption(
                    title: 'Submit a Ticket',
                    icon: Icons.mail_outline,
                    content: 'To submit a ticket, provide a detailed issue report. Include any error messages or screenshots to help us assist you faster.\n\n'
                        'Ticket Submission Process:\n'
                        '1. Go to Settings > Support > Submit Ticket.\n'
                        '2. Fill in the details.\n'
                        '3. Submit the ticket and wait for a response.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper method to build each support option using an [ExpansionTile].
  Widget _buildSupportOption({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0), // Space between cards
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0), // Rounded corners for the card
      ),
      elevation: 4, // Add shadow for a raised effect
      child: ExpansionTile(
        leading: Icon(icon, color: const Color(0xFF4A90E2), size: 28), // Icon for the section
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              content, // Display the content of the section
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
                height: 1.5, // Adjust line spacing for readability
              ),
            ),
          ),
        ],
      ),
    );
  }
}
