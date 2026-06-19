import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/sync_controller.dart';
import '../../routes/app_pages.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final AuthController _authController = Get.find<AuthController>();
  final SyncController _syncController = Get.find<SyncController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131324),
      appBar: AppBar(
        title: const Text(
          'STRELEMA PORTAL',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF1E1E2F),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Sign Out',
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // User Welcome Banner
                _buildWelcomeCard(),
                const SizedBox(height: 20),

                // Simulated Network Toggle Card
                _buildNetworkStatusCard(),
                const SizedBox(height: 20),

                // Stat Cards
                _buildStatsGrid(),
                const SizedBox(height: 24),

                // Quick Navigation Items
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Action Buttons
                _buildActionButton(
                  title: 'Start Questionnaire',
                  subtitle: 'Fill out response inputs and capture coordinates.',
                  icon: Icons.assignment_rounded,
                  color: const Color(0xFF6C63FF),
                  onTap: () => Get.toNamed(AppRoutes.questionnaire),
                ),
                const SizedBox(height: 14),
                _buildActionButton(
                  title: 'View History',
                  subtitle: 'Review logged responses and synchronizations.',
                  icon: Icons.history_rounded,
                  color: const Color(0xFF00C9A7),
                  onTap: () => Get.toNamed(AppRoutes.history),
                ),
                const SizedBox(height: 24),

                // Sync Bar
                _buildSyncActionCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final username = _authController.currentUser?.username ?? 'User';
    final email = _authController.currentUser?.email ?? 'user@strelema.com';
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3F3D56), Color(0xFF252538)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.face_retouching_natural,
              size: 40,
              color: Color(0xFF6C63FF),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $username!',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNetworkStatusCard() {
    return Obx(() {
      final isOnline = _syncController.isOnline;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2F),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isOnline 
                ? const Color(0xFF00C9A7).withValues(alpha: 0.3) 
                : Colors.orangeAccent.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // Pulsing light indicator
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isOnline ? const Color(0xFF00C9A7) : Colors.orangeAccent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: isOnline 
                            ? const Color(0xFF00C9A7).withValues(alpha: 0.5) 
                            : Colors.orangeAccent.withValues(alpha: 0.5),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOnline ? 'Simulated Connection: ONLINE' : 'Simulated Connection: OFFLINE',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isOnline ? 'Submissions sync automatically' : 'Submissions will queue locally',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Switch.adaptive(
              value: isOnline,
              activeColor: const Color(0xFF00C9A7),
              activeTrackColor: const Color(0xFF00C9A7).withValues(alpha: 0.3),
              inactiveThumbColor: Colors.orangeAccent,
              inactiveTrackColor: Colors.orangeAccent.withValues(alpha: 0.3),
              onChanged: (_) => _syncController.toggleOnlineStatus(),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatsGrid() {
    return Obx(() {
      final total = _syncController.submissions.length;
      final pending = _syncController.pendingSyncCount;
      final synced = total - pending;

      return Row(
        children: [
          Expanded(
            child: _buildStatTile(
              label: 'Total Saved',
              value: '$total',
              icon: Icons.folder_shared_outlined,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _buildStatTile(
              label: 'Pending Sync',
              value: '$pending',
              icon: Icons.cloud_upload_outlined,
              color: pending > 0 ? Colors.orangeAccent : Colors.grey,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2F),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 26),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Local',
                  style: TextStyle(color: Colors.white60, fontSize: 10),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2F),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withValues(alpha: 0.15),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white30,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncActionCard() {
    return Obx(() {
      final pendingCount = _syncController.pendingSyncCount;
      final isSyncing = _syncController.isSyncing;
      
      if (pendingCount == 0) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF2C1A2F),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.purpleAccent.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.sync_problem_rounded, color: Colors.purpleAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You have $pendingCount unsynced response(s).',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: isSyncing 
                  ? null 
                  : () => _syncController.syncPendingSubmissions(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purpleAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: isSyncing 
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_sync_rounded, size: 18),
              label: Text(isSyncing ? 'Syncing...' : 'Sync Pending Data Now'),
            ),
          ],
        ),
      );
    });
  }

  void _showLogoutDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E1E2F),
        title: const Text(
          'Confirm Sign Out',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to end your session?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            onPressed: () => Get.back(),
          ),
          TextButton(
            child: const Text('Sign Out', style: TextStyle(color: Colors.redAccent)),
            onPressed: () {
              Get.back();
              _authController.logout();
            },
          ),
        ],
      ),
    );
  }
}
