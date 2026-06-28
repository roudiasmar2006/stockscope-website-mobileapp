import 'package:flutter/material.dart';
import '../services/auth_store.dart';
import '../services/watchlist_store.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthStore _auth = AuthStore.instance;
  String _email = '';
  String _name = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final email = await _auth.getLoggedInEmail() ?? '';
    final name = email.isNotEmpty ? await _auth.getName(email) : 'Guest';
    setState(() {
      _email = email;
      _name = name;
    });
  }

  Future<void> _signOut() async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _confirmSignOut() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF142238),
        title: const Text('Sign Out',
            style: TextStyle(color: Color(0xFFF8FAFC))),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(color: Color(0xFFAAB6C8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFFAAB6C8))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _signOut();
            },
            child: const Text('Sign Out',
                style: TextStyle(color: Color(0xFFFF5C5C))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final watchCount = WatchlistStore.instance.symbols.length;
    return Scaffold(
      backgroundColor: const Color(0xFF08111F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF08111F),
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF4CC9F0).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text('S',
                    style: TextStyle(
                        color: Color(0xFF4CC9F0),
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ),
            ),
            const SizedBox(width: 8),
            const Text('Profile',
                style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // Avatar + name
            Center(
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CC9F0).withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: const Color(0xFF4CC9F0).withOpacity(0.4),
                          width: 2),
                    ),
                    child: Center(
                      child: Text(
                        _name.isNotEmpty ? _name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                            color: Color(0xFF4CC9F0),
                            fontSize: 40,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(_name,
                      style: const TextStyle(
                          color: Color(0xFFF8FAFC),
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(_email,
                      style: const TextStyle(
                          color: Color(0xFFAAB6C8), fontSize: 14)),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Account info card
            const Text('Account Information',
                style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF142238),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Column(
                children: [
                  _infoRow(Icons.person, 'Name', _name),
                  const Divider(color: Colors.white12, height: 1),
                  _infoRow(Icons.email, 'Email', _email),
                  const Divider(color: Colors.white12, height: 1),
                  _infoRow(Icons.star, 'Plan', 'Free'),
                  const Divider(color: Colors.white12, height: 1),
                  _infoRow(Icons.bookmark, 'Watchlist',
                      '$watchCount stocks tracked'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Settings card
            const Text('Settings',
                style: TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF142238),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Column(
                children: [
                  _tappableRow(Icons.notifications, 'Notifications', () {
                    _comingSoon('Notifications');
                  }),
                  const Divider(color: Colors.white12, height: 1),
                  _tappableRow(Icons.lock, 'Privacy & Security', () {
                    _comingSoon('Privacy & Security');
                  }),
                  const Divider(color: Colors.white12, height: 1),
                  _tappableRow(Icons.help, 'Help & Support', () {
                    _comingSoon('Help & Support');
                  }),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Sign out button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _confirmSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF5C5C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _comingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: const Color(0xFF4CC9F0),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4CC9F0), size: 20),
          const SizedBox(width: 14),
          Text(label,
              style: const TextStyle(
                  color: Color(0xFFAAB6C8), fontSize: 14)),
          const Spacer(),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _tappableRow(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF4CC9F0), size: 20),
            const SizedBox(width: 14),
            Text(label,
                style: const TextStyle(
                    color: Color(0xFFF8FAFC), fontSize: 14)),
            const Spacer(),
            const Icon(Icons.chevron_right,
                color: Color(0xFFAAB6C8), size: 20),
          ],
        ),
      ),
    );
  }
}
