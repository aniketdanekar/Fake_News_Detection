import 'package:fake_true_news/theme/app_theme.dart';
import 'package:fake_true_news/widgets/newsroom_backdrop.dart';
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('About App'),
      ),
      body: NewsroomBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.newspaper_rounded,
                              size: 56,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Fake News Detector',
                            textAlign: TextAlign.center,
                            style: AppTheme.mastheadStyle(fontSize: 32),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your trusted tool to verify news articles, breaking headlines, and viral claims.',
                            style: AppTheme.bodyStyle(
                              fontSize: 15.5,
                              color: AppTheme.mutedInk,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Developed by Aniket Danekar',
                            style: AppTheme.bodyStyle(
                              fontSize: 13.5,
                              color: AppTheme.accentGold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'How It Works',
                      style: AppTheme.mastheadStyle(fontSize: 24),
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final steps = [
                          _buildStep(
                            icon: Icons.public_rounded,
                            accent: AppTheme.wireBlue,
                            title: 'Live News Search',
                            description:
                                'Queries live Google News RSS & NewsAPI for current real-world reporting on your topic.',
                          ),
                          _buildStep(
                            icon: Icons.analytics_rounded,
                            accent: AppTheme.accentGold,
                            title: 'Gemini Verification',
                            description:
                                'Cross-checks the claim against retrieved news coverage to explain why it is real or fake.',
                          ),
                          _buildStep(
                            icon: Icons.verified_rounded,
                            accent: AppTheme.realEmerald,
                            title: 'Instant Results',
                            description:
                                'Delivers a clear verdict, confidence score, summary, and clickable source links.',
                          ),
                        ];

                        if (constraints.maxWidth > 700) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: steps[0]),
                              const SizedBox(width: 14),
                              Expanded(child: steps[1]),
                              const SizedBox(width: 14),
                              Expanded(child: steps[2]),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            steps[0],
                            const SizedBox(height: 12),
                            steps[1],
                            const SizedBox(height: 12),
                            steps[2],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    GlassCard(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          Text(
                            'Why Use This App?',
                            style: AppTheme.mastheadStyle(fontSize: 22),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'In today’s world, misinformation spreads quickly. Combining live news retrieval with AI verification helps you verify authenticity and inspect real sources before sharing.',
                            style: AppTheme.bodyStyle(
                              fontSize: 14.5,
                              color: AppTheme.mutedInk,
                              height: 1.55,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep({
    required IconData icon,
    required Color accent,
    required String title,
    required String description,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 32, color: accent),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTheme.bodyStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppTheme.bodyStyle(
              fontSize: 13.5,
              color: AppTheme.mutedInk,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
