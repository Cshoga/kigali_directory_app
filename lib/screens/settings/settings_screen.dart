import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Notification preferences (local simulation)
  bool _locationNotifications = true;
  bool _newListingAlerts = false;
  bool _nearbyUpdates = true;
  String _selectedRadius = '5 km';

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final listings = context.watch<ListingsProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A86B),
        foregroundColor: Colors.white,
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [

          // ── Profile Card ────────────────────────────
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00A86B), Color(0xFF007A4D)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                // Avatar circle with first letter
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  child: Text(
                    (user?.email ?? 'U')
                        .substring(0, 1)
                        .toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.email ?? 'No email',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${listings.myListings.length} listings contributed',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Notifications Section ───────────────────
          _sectionHeader('Notification Preferences'),

          _settingsCard([
            SwitchListTile(
              title: const Text(
                'Location-Based Notifications',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Alerts for services near your location',
              ),
              value: _locationNotifications,
              onChanged: (value) {
                setState(() {
                  _locationNotifications = value;
                });
              },
              activeColor: const Color(0xFF00A86B),
              secondary: const Icon(
                Icons.notifications_outlined,
                color: Color(0xFF00A86B),
              ),
            ),
            const Divider(height: 1, indent: 56),
            SwitchListTile(
              title: const Text(
                'New Listing Alerts',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Get notified when new places are added',
              ),
              value: _newListingAlerts,
              onChanged: (value) {
                setState(() {
                  _newListingAlerts = value;
                });
              },
              activeColor: const Color(0xFF00A86B),
              secondary: const Icon(
                Icons.add_location_outlined,
                color: Color(0xFF00A86B),
              ),
            ),
            const Divider(height: 1, indent: 56),
            SwitchListTile(
              title: const Text(
                'Nearby Updates',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Updates for listings in your area',
              ),
              value: _nearbyUpdates,
              onChanged: (value) {
                setState(() {
                  _nearbyUpdates = value;
                });
              },
              activeColor: const Color(0xFF00A86B),
              secondary: const Icon(
                Icons.location_searching,
                color: Color(0xFF00A86B),
              ),
            ),
            // Radius picker — only shows when
            // location notifications are on
            if (_locationNotifications || _nearbyUpdates) ...[
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(
                  Icons.radar,
                  color: Color(0xFF00A86B),
                ),
                title: const Text(
                  'Notification Radius',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(_selectedRadius),
                trailing: DropdownButton<String>(
                  value: _selectedRadius,
                  underline: const SizedBox(),
                  items: ['1 km', '2 km', '5 km', '10 km']
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRadius = value!;
                    });
                  },
                ),
              ),
            ],
          ]),

          // ── Account Section ─────────────────────────
          _sectionHeader('Account'),

          _settingsCard([
            ListTile(
              leading: const Icon(
                Icons.email_outlined,
                color: Color(0xFF00A86B),
              ),
              title: const Text(
                'Email Address',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(user?.email ?? ''),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(
                Icons.verified_user_outlined,
                color: Color(0xFF00A86B),
              ),
              title: const Text(
                'Account Status',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF00A86B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Active',
                  style: TextStyle(
                    color: Color(0xFF00A86B),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ]),

          // ── App Info Section ────────────────────────
          _sectionHeader('About'),

          _settingsCard([
            ListTile(
              leading: const Icon(
                Icons.info_outline,
                color: Color(0xFF00A86B),
              ),
              title: const Text('App Version'),
              trailing: const Text(
                '1.0.0',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(
                Icons.location_city,
                color: Color(0xFF00A86B),
              ),
              title: const Text('Kigali City Services'),
              subtitle: const Text(
                'Connecting residents with city services',
              ),
            ),
          ]),

          const SizedBox(height: 8),

          // ── Sign Out Button ─────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => _confirmSignOut(context),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Sign Out',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

        ],
      ),
    );
  }

  // Grey label above each card group
  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // White rounded card wrapper
  Widget _settingsCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}