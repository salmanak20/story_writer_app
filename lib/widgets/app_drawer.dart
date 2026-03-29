import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/fade_in_wrapper.dart';

class AppDrawer extends StatefulWidget {
  final String currentRoute;
  const AppDrawer({super.key, required this.currentRoute});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Drawer(
      backgroundColor: AppColors.bgSecondary,
      child: SafeArea(
        child: Column(
          children: [
            // Brand header
            FadeSlideIn(
              delay: const Duration(milliseconds: 50),
              offset: const Offset(-0.2, 0),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: AppColors.accentGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.auto_awesome,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppColors.accentGradient.createShader(bounds),
                          child: const Text(
                            'StoryAI',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Text(
                          'AI Book Writer',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),
            // Navigation items with staggered animation
            _navItem(context, '/', Icons.home_outlined, Icons.home, 'Home', 0),
            _navItem(context, '/create', Icons.add_circle_outline,
                Icons.add_circle, 'New Story', 1),
            _navItem(context, '/dashboard', Icons.collections_bookmark_outlined,
                Icons.collections_bookmark, 'My Stories', 2),
            _navItem(context, '/editor', Icons.edit_outlined, Icons.edit,
                'Editor', 3),
            _navItem(context, '/chat', Icons.chat_bubble_outline,
                Icons.chat_bubble, 'AI Chat', 4),
            _navItem(context, '/pricing', Icons.workspace_premium_outlined,
                Icons.workspace_premium, 'Pricing', 5),
            if (auth.isAdmin)
              _navItem(context, '/admin', Icons.admin_panel_settings_outlined,
                  Icons.admin_panel_settings, 'Admin Dashboard', 6),
            const Divider(height: 24),
            const Spacer(),
            // Auth section
            FadeSlideIn(
              delay: const Duration(milliseconds: 450),
              offset: const Offset(0, 0.1),
              child: _authSection(context, auth),
            ),
            const SizedBox(height: 8),
            // Footer
            FadeSlideIn(
              delay: const Duration(milliseconds: 550),
              child: Container(
                padding: const EdgeInsets.all(16),
                child: ShaderMask(
                  shaderCallback: (bounds) =>
                      AppColors.accentGradient.createShader(bounds),
                  child: const Text(
                    '✨ Your AI Co-Author',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, String route, IconData icon,
      IconData activeIcon, String label, int index) {
    final isActive = widget.currentRoute == route;
    return FadeSlideIn(
      delay: Duration(milliseconds: 100 + index * 60),
      offset: const Offset(-0.15, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              Navigator.pop(context); // Close drawer
              if (widget.currentRoute != route) {
                Navigator.pushReplacementNamed(context, route);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.accentPrimary.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: isActive
                    ? Border.all(
                        color: AppColors.accentPrimary.withValues(alpha: 0.2))
                    : null,
              ),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isActive ? activeIcon : icon,
                      key: ValueKey(isActive),
                      size: 20,
                      color: isActive
                          ? AppColors.accentPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      color: isActive
                          ? AppColors.accentPrimary
                          : AppColors.textSecondary,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      fontSize: 14,
                    ),
                  ),
                  if (isActive) ...[
                    const Spacer(),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.accentPrimary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.accentPrimary.withValues(alpha: 0.5),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authSection(BuildContext context, AuthProvider auth) {
    if (auth.isLoggedIn) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppColors.glassDecoration(borderRadius: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.accentPrimary.withValues(alpha: 0.2),
                child: Text(
                  auth.currentUser!.name.isNotEmpty
                      ? auth.currentUser!.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: AppColors.accentPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.currentUser!.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: auth.userPlan == 'premium'
                            ? AppColors.accentSecondary.withValues(alpha: 0.2)
                            : auth.userPlan == 'pro'
                                ? AppColors.accentPrimary.withValues(alpha: 0.2)
                                : AppColors.textMuted.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        auth.userPlan.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: auth.userPlan == 'premium'
                              ? AppColors.accentSecondary
                              : auth.userPlan == 'pro'
                                  ? AppColors.accentPrimary
                                  : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout,
                    size: 18, color: AppColors.textMuted),
                tooltip: 'Sign out',
                onPressed: () {
                  auth.logout();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Signed out'),
                        backgroundColor: AppColors.info),
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
              icon: const Icon(Icons.login, size: 16),
              label: const Text('Sign In', style: TextStyle(fontSize: 13)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/signup');
              },
              icon: const Icon(Icons.person_add_outlined, size: 16),
              label: const Text('Sign Up', style: TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}
