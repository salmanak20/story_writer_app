import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _makeAdmin(String userId, String currentRole) async {
    if (currentRole == 'admin') return;
    await _firestore.collection('users').doc(userId).update({'role': 'admin'});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User promoted to Admin successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _changePlan(String userId, String newPlan) async {
    await _firestore.collection('users').doc(userId).update({'plan': newPlan});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User plan changed to $newPlan successfully.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showAddAdminDialog() {
    final TextEditingController emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.bgSecondary,
          title: const Text('Add Admin by Email',
              style: TextStyle(color: AppColors.textPrimary)),
          content: TextField(
            controller: emailController,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'user@example.com',
              hintStyle: const TextStyle(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.bgTertiary,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentPrimary),
              onPressed: () async {
                final email = emailController.text.trim();
                Navigator.pop(context);
                if (email.isEmpty) return;

                final queryInfo = await _firestore
                    .collection('users')
                    .where('email', isEqualTo: email)
                    .limit(1)
                    .get();
                if (queryInfo.docs.isEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('User not found.'),
                          backgroundColor: AppColors.error),
                    );
                  }
                  return;
                }

                final doc = queryInfo.docs.first;
                await _makeAdmin(doc.id, doc['role']);
              },
              child:
                  const Text('Promote', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
            child: Text('You do not have permission to view this page.')),
      );
    }

    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/admin'),
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: 'Add Admin',
            onPressed: _showAddAdminDialog,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('users')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child:
                    CircularProgressIndicator(color: AppColors.accentPrimary));
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Error computing users list.',
                    style: TextStyle(color: AppColors.error)));
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
                child: Text('No users found.',
                    style: TextStyle(color: AppColors.textMuted)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final userDoc = docs[index];
              final data = userDoc.data() as Map<String, dynamic>;
              final email = data['email'] ?? 'No email';
              final name = data['name'] ?? 'No name';
              final role = data['role'] ?? 'user';
              final plan = data['plan'] ?? 'free';

              return Card(
                color: AppColors.bgTertiary,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: Text(name,
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(email,
                          style: const TextStyle(color: AppColors.textMuted)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: role == 'admin'
                                  ? AppColors.accentSecondary
                                      .withValues(alpha: 0.2)
                                  : AppColors.textMuted.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(role.toUpperCase(),
                                style: TextStyle(
                                    fontSize: 10,
                                    color: role == 'admin'
                                        ? AppColors.accentSecondary
                                        : AppColors.textMuted)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accentPrimary
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(plan.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.accentPrimary)),
                          ),
                        ],
                      )
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    icon:
                        const Icon(Icons.more_vert, color: AppColors.textMuted),
                    color: AppColors.bgSecondary,
                    onSelected: (value) {
                      if (value == 'admin') {
                        _makeAdmin(userDoc.id, role);
                      } else {
                        _changePlan(userDoc.id, value);
                      }
                    },
                    itemBuilder: (context) => [
                      if (role != 'admin')
                        const PopupMenuItem(
                            value: 'admin',
                            child: Text('Make Admin',
                                style:
                                    TextStyle(color: AppColors.textPrimary))),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                          value: 'free',
                          child: Text('Set Free Plan',
                              style: TextStyle(color: AppColors.textPrimary))),
                      const PopupMenuItem(
                          value: 'pro',
                          child: Text('Set Pro Plan',
                              style: TextStyle(color: AppColors.textPrimary))),
                      const PopupMenuItem(
                          value: 'premium',
                          child: Text('Set Premium Plan',
                              style: TextStyle(color: AppColors.textPrimary))),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
