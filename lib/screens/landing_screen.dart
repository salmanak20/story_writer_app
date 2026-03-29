import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/animated_icons.dart';
import '../widgets/fade_in_wrapper.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _promptController = TextEditingController();

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/'),
      appBar: AppBar(
        title: const Text('StoryAI'),
        actions: [
          IconButton(
            icon: const SpinIcon(icon: Icons.auto_awesome, size: 24),
            onPressed: () => Navigator.pushNamed(context, '/create'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Floating particles background
          const Positioned.fill(
            child: RepaintBoundary(child: _ParticleBackground()),
          ),
          // Content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildHeroSection(context),
                const SizedBox(height: 32),
                _buildGenreSection(context),
                const SizedBox(height: 32),
                _buildFeaturesSection(context),
                const SizedBox(height: 32),
                _buildCtaSection(context),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        children: [
          // Badge
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accentPrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.accentPrimary.withValues(alpha: 0.25)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TwinkleIcon(icon: Icons.auto_awesome, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'AI-Powered Creative Writing',
                    style: TextStyle(
                      color: AppColors.accentPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Title
          FadeSlideIn(
            delay: const Duration(milliseconds: 250),
            child: Text(
              'Turn Your Ideas into',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 4),
          FadeSlideIn(
            delay: const Duration(milliseconds: 400),
            child: ShaderMask(
              shaderCallback: (bounds) =>
                  AppColors.accentGradient.createShader(bounds),
              child: Text(
                'Complete Stories',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 550),
            child: Text(
              'AI Story Writer transforms simple ideas into fully developed short stories, novels, and ebooks with rich characters and professional-quality prose.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 28),
          // Chat Input prompt
          FadeSlideIn(
            delay: const Duration(milliseconds: 700),
            offset: const Offset(0, 0.3),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgGlass,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: AppColors.accentPrimary.withValues(alpha: 0.3)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentPrimary.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _promptController,
                textInputAction: TextInputAction.send,
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    Navigator.pushNamed(context, '/chat', arguments: {
                      'prompt': value.trim(),
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Enter a prompt to generate a story...',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Builder(
                      builder: (bContext) => IconButton(
                        icon: const Icon(Icons.send_rounded,
                            color: AppColors.accentPrimary),
                        onPressed: () {
                          final value = _promptController.text;
                          if (value.trim().isNotEmpty) {
                            Navigator.pushNamed(context, '/chat', arguments: {
                              'prompt': value.trim(),
                            });
                          } else {
                            primaryFocus?.unfocus();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Links
          FadeSlideIn(
            delay: const Duration(milliseconds: 750),
            child: ScaleTap(
              onTap: () => Navigator.pushNamed(context, '/dashboard'),
              child: const Text('Or view your drafts and past stories →',
                  style: TextStyle(
                      color: AppColors.accentPrimary,
                      fontSize: 13,
                      decoration: TextDecoration.underline)),
            ),
          ),
          const SizedBox(height: 28),
          // Stats with count-up
          FadeSlideIn(
            delay: const Duration(milliseconds: 900),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: AppColors.glassDecoration(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _statItem('10+', 'Genres'),
                  Container(width: 1, height: 30, color: AppColors.borderColor),
                  _statItem('∞', 'Stories'),
                  Container(width: 1, height: 30, color: AppColors.borderColor),
                  _statItem('3', 'Export Formats'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.accentPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildGenreSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const BounceIcon(icon: Icons.color_lens_outlined, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Choose Your Genre',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontSize: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: Text(
              'Select from a wide variety of genres',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(genres.length, (i) {
              return FadeSlideIn(
                delay: Duration(milliseconds: 400 + i * 60),
                child: _genreChip(context, genres[i]),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _genreChip(BuildContext context, GenreData genre) {
    return ScaleTap(
      onTap: () =>
          Navigator.pushNamed(context, '/create', arguments: genre.name),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: genre.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: genre.color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(genre.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(
              genre.name,
              style: TextStyle(
                color: genre.color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesSection(BuildContext context) {
    final features = [
      _FeatureItem(Icons.auto_awesome, 'AI Story Generation',
          'Generate complete stories with characters, plot arcs, and dialogue.'),
      _FeatureItem(Icons.book, 'Chapter Continuation',
          'Continue stories chapter by chapter with full context memory.'),
      _FeatureItem(Icons.edit_note, 'Smart Editing Tools',
          'Rewrite, expand, summarize, and change tone with AI assistance.'),
      _FeatureItem(Icons.download, 'Export Anywhere',
          'Share your stories as TXT or PDF — ready for publishing.'),
      _FeatureItem(Icons.bolt, 'Instant Results',
          'Get professionally structured narratives in seconds.'),
      _FeatureItem(Icons.refresh, 'Iterative Writing',
          'Regenerate, edit, and refine until every sentence is perfect.'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const BounceIcon(icon: Icons.bolt, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Powerful Features',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontSize: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: Text(
              'Everything you need to write, edit, and publish',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(features.length, (i) {
            return FadeSlideIn(
              delay: Duration(milliseconds: 300 + i * 100),
              offset: const Offset(0.1, 0.05),
              child: _featureCard(features[i]),
            );
          }),
        ],
      ),
    );
  }

  Widget _featureCard(_FeatureItem feature) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppColors.glassDecoration(borderRadius: 14),
      child: Row(
        children: [
          GlowIconBox(
            icon: feature.icon,
            size: 22,
            boxSize: 44,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  feature.desc,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCtaSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: FadeSlideIn(
        delay: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.accentPrimary.withValues(alpha: 0.08),
                AppColors.bgGlass,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: AppColors.accentPrimary.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              const Text(
                'Ready to Write Your Story?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Start creating amazing stories in seconds with the power of AI.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ScaleTap(
                onTap: () => Navigator.pushNamed(context, '/create'),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/create'),
                  icon: const PulseIcon(icon: Icons.auto_awesome, size: 18),
                  label: const Text('Create Your First Story'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem {
  final IconData icon;
  final String title;
  final String desc;
  const _FeatureItem(this.icon, this.title, this.desc);
}

// ─────────────────────────────────────────
//  Floating Particle Background
// ─────────────────────────────────────────

class _ParticleBackground extends StatefulWidget {
  const _ParticleBackground();

  @override
  State<_ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<_ParticleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _particles = List.generate(18, (_) => _Particle(rng));
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _ParticlePainter(_particles, _ctrl.value),
      ),
    );
  }
}

class _Particle {
  final double x, y, radius, speed, phase;
  final Color color;

  _Particle(Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        radius = 1.5 + rng.nextDouble() * 2.5,
        speed = 0.3 + rng.nextDouble() * 0.7,
        phase = rng.nextDouble() * 2 * pi,
        color = [
          AppColors.accentPrimary,
          const Color(0xFF8B5CF6),
          const Color(0xFFEF4444),
          const Color(0xFF06B6D4),
        ][rng.nextInt(4)];
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;

  _ParticlePainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final dx = p.x * size.width + sin(t * 2 * pi * p.speed + p.phase) * 20;
      final dy =
          p.y * size.height + cos(t * 2 * pi * p.speed + p.phase * 1.3) * 15;
      final opacity = 0.08 + 0.12 * sin(t * 2 * pi * 0.5 + p.phase);
      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity.clamp(0.04, 0.2));
      canvas.drawCircle(Offset(dx, dy), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}
