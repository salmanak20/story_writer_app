import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/animated_icons.dart';
import '../widgets/fade_in_wrapper.dart';

class _PlanFeature {
  final String text;
  final bool included;
  const _PlanFeature(this.text, this.included);
}

class _PlanData {
  final String id;
  final String name;
  final String price;
  final String period;
  final String tagline;
  final Color color;
  final IconData icon;
  final bool popular;
  final List<_PlanFeature> features;

  const _PlanData({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.tagline,
    required this.color,
    required this.icon,
    this.popular = false,
    required this.features,
  });
}

const _plans = [
  _PlanData(
    id: 'free',
    name: 'Free',
    price: '\$0',
    period: 'forever',
    tagline: 'Get started with AI writing',
    color: AppColors.textMuted,
    icon: Icons.stars_outlined,
    features: [
      _PlanFeature('3 stories per month', true),
      _PlanFeature('Basic AI generation', true),
      _PlanFeature('TXT export', true),
      _PlanFeature('Community templates', true),
      _PlanFeature('Unlimited chapters', false),
      _PlanFeature('PDF export', false),
      _PlanFeature('Advanced AI tools', false),
      _PlanFeature('Priority generation', false),
    ],
  ),
  _PlanData(
    id: 'pro',
    name: 'Pro',
    price: '\$9.99',
    period: '/month',
    tagline: 'For serious writers',
    color: AppColors.accentPrimary,
    icon: Icons.bolt,
    popular: true,
    features: [
      _PlanFeature('Unlimited stories', true),
      _PlanFeature('Advanced AI generation', true),
      _PlanFeature('TXT & PDF export', true),
      _PlanFeature('All writing styles', true),
      _PlanFeature('Unlimited chapters', true),
      _PlanFeature('AI editing tools', true),
      _PlanFeature('Custom API key support', true),
      _PlanFeature('Priority generation', false),
    ],
  ),
  _PlanData(
    id: 'premium',
    name: 'Premium',
    price: '\$24.99',
    period: '/month',
    tagline: 'The ultimate creative suite',
    color: AppColors.accentSecondary,
    icon: Icons.workspace_premium,
    features: [
      _PlanFeature('Everything in Pro', true),
      _PlanFeature('Priority AI generation', true),
      _PlanFeature('Multiple AI models', true),
      _PlanFeature('Advanced analytics', true),
      _PlanFeature('Collaboration tools', true),
      _PlanFeature('Publishing integration', true),
      _PlanFeature('Dedicated support', true),
      _PlanFeature('Early access features', true),
    ],
  ),
];

class PricingScreen extends StatelessWidget {
  const PricingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final currentPlan = auth.userPlan;
        return Scaffold(
          drawer: const AppDrawer(currentRoute: '/pricing'),
          appBar: AppBar(
            title: const Text('Pricing'),
            actions: [
              if (!auth.isLoggedIn)
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: const Text('Sign In'),
                ),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header
                FadeSlideIn(
                  delay: const Duration(milliseconds: 100),
                  child: const BounceIcon(
                      icon: Icons.workspace_premium,
                      size: 36,
                      color: AppColors.accentSecondary),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 200),
                  child: ShaderMask(
                    shaderCallback: (bounds) =>
                        AppColors.accentGradient.createShader(bounds),
                    child: const Text(
                      'Choose Your Plan',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 300),
                  child: const Text(
                    'Unlock the full power of AI writing',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 28),

                // Plans with staggered entrance
                ...List.generate(_plans.length, (i) {
                  return FadeSlideIn(
                    delay: Duration(milliseconds: 400 + i * 150),
                    child:
                        _buildPlanCard(context, _plans[i], currentPlan, auth),
                  );
                }),

                const SizedBox(height: 20),

                // FAQ-like section
                FadeSlideIn(
                  delay: const Duration(milliseconds: 900),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: AppColors.glassDecoration(),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.shield_outlined,
                                color: AppColors.accentPrimary, size: 20),
                            SizedBox(width: 8),
                            Text('Money-Back Guarantee',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Try any plan risk-free for 7 days. Not satisfied? Get a full refund, no questions asked.',
                          style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          children: [
                            Icon(Icons.lock_outlined,
                                color: AppColors.accentPrimary, size: 20),
                            SizedBox(width: 8),
                            Text('Secure Payments',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Your payment information is encrypted and never stored on our servers.',
                          style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                              height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlanCard(BuildContext context, _PlanData plan,
      String currentPlan, AuthProvider auth) {
    final isCurrent = currentPlan == plan.id;
    final isPopular = plan.popular;

    return ScaleTap(
      scaleDown: 0.98,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.bgGlass,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isPopular
                ? AppColors.accentPrimary.withValues(alpha: 0.5)
                : isCurrent
                    ? AppColors.success.withValues(alpha: 0.4)
                    : AppColors.borderColor,
            width: isPopular || isCurrent ? 2 : 1,
          ),
          boxShadow: isPopular
              ? [
                  BoxShadow(
                      color: AppColors.accentPrimary.withValues(alpha: 0.1),
                      blurRadius: 20,
                      spreadRadius: 2)
                ]
              : null,
        ),
        child: Column(
          children: [
            // Popular badge
            if (isPopular)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: const Text(
                  '✨ MOST POPULAR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GlowIconBox(
                          icon: plan.icon,
                          color: plan.color,
                          size: 22,
                          boxSize: 42),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.name,
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary)),
                          Text(plan.tagline,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textMuted)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(plan.price,
                          style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: plan.color)),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(plan.period,
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.textMuted)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  ...plan.features.map((f) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Icon(
                              f.included
                                  ? Icons.check_circle
                                  : Icons.cancel_outlined,
                              color: f.included
                                  ? AppColors.success
                                  : AppColors.textMuted.withValues(alpha: 0.4),
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                f.text,
                                style: TextStyle(
                                  color: f.included
                                      ? AppColors.textSecondary
                                      : AppColors.textMuted
                                          .withValues(alpha: 0.5),
                                  fontSize: 13,
                                  decoration: f.included
                                      ? null
                                      : TextDecoration.lineThrough,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: isCurrent
                        ? OutlinedButton(
                            onPressed: null,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color:
                                      AppColors.success.withValues(alpha: 0.4)),
                            ),
                            child: const Text('Current Plan',
                                style: TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600)),
                          )
                        : ScaleTap(
                            onTap: () => _handleUpgrade(context, plan.id, auth),
                            child: ElevatedButton(
                              onPressed: () =>
                                  _handleUpgrade(context, plan.id, auth),
                              style: isPopular
                                  ? ElevatedButton.styleFrom()
                                  : ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.bgTertiary,
                                      foregroundColor: AppColors.textPrimary,
                                    ),
                              child: Text(
                                plan.price == '\$0'
                                    ? 'Get Started'
                                    : 'Upgrade to ${plan.name}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleUpgrade(BuildContext context, String planId, AuthProvider auth) {
    if (!auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to upgrade your plan'),
          backgroundColor: AppColors.info,
          showCloseIcon: true,
          closeIconColor: Colors.white,
          action: SnackBarAction(
            label: 'Sign In',
            textColor: Colors.white,
            onPressed: () => Navigator.pushNamed(context, '/login'),
          ),
        ),
      );
      return;
    }

    // Show mock payment dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(builder: (context, setState) {
          bool isProcessing = false;

          return AlertDialog(
            backgroundColor: AppColors.bgSecondary,
            title: Text('Upgrade to ${planId.toUpperCase()}',
                style: const TextStyle(color: AppColors.textPrimary)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Enter mock payment details to proceed.',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Card Number (e.g. 4242...)',
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.bgTertiary,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none),
                  ),
                  style: const TextStyle(color: AppColors.textPrimary),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                if (isProcessing)
                  const CircularProgressIndicator(
                      color: AppColors.accentPrimary),
              ],
            ),
            actions: [
              if (!isProcessing)
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppColors.textMuted)),
                ),
              if (!isProcessing)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentPrimary),
                  onPressed: () async {
                    setState(() {
                      isProcessing = true;
                    });

                    // Simulate network delay for payment
                    await Future.delayed(const Duration(seconds: 2));

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext); // close dialog
                      auth.upgradePlan(planId); // actually upgrade

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Payment Successful! Upgraded to ${planId.toUpperCase()} plan! 🎉'),
                          backgroundColor: AppColors.success,
                          showCloseIcon: true,
                          closeIconColor: Colors.white,
                        ),
                      );
                    }
                  },
                  child: const Text('Pay Now',
                      style: TextStyle(color: Colors.white)),
                ),
            ],
          );
        });
      },
    );
  }
}
