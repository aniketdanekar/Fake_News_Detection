import 'package:fake_true_news/screens/apiservice_screen.dart';
import 'package:fake_true_news/screens/news_screen.dart';
import 'package:fake_true_news/theme/app_theme.dart';
import 'package:fake_true_news/widgets/newsroom_backdrop.dart';
import 'package:flutter/material.dart';
import 'about_screen.dart';
import 'history_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController newsController = TextEditingController();
  bool isLoading = false;
  final List<Map<String, dynamic>> searchHistory = [];

  static const List<Map<String, String>> _sampleClaims = [
    {
      'label': 'Real 2026 News',
      'text':
          'NASA taps Northrop Grumman to get Artemis Orion closer to the moon',
    },
    {
      'label': 'Viral Hoax',
      'text':
          'Aliens officially landed in Times Square yesterday and took over New York City Hall.',
    },
    {
      'label': 'Classic Wire',
      'text':
          'WASHINGTON (Reuters) - The U.S. Senate passed an annual defense policy bill with bipartisan support on Wednesday.',
    },
  ];

  @override
  void dispose() {
    newsController.dispose();
    super.dispose();
  }

  Future<void> checkNews() async {
    final String newsText = newsController.text.trim();
    if (newsText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some news text!')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final data = await ApiService.predictNews(newsText);
      if (!mounted) return;

      final String prediction = (data['prediction'] ?? 'Unverified').toString();
      final double? confidence = (data['confidence'] is num)
          ? (data['confidence'] as num).toDouble()
          : null;
      final String explanation = (data['explanation'] ?? '').toString();
      final String method = (data['method'] ?? '').toString();
      final List<Map<String, dynamic>> sources = (data['sources'] is List)
          ? (data['sources'] as List)
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
          : [];

      final entry = {
        'text': newsText,
        'prediction': prediction,
        'confidence': confidence,
        'explanation': explanation,
        'method': method,
        'sources': sources,
        'timestamp': DateTime.now(),
      };

      setState(() {
        searchHistory.insert(0, entry);
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            prediction: prediction,
            confidence: confidence,
            explanation: explanation,
            method: method,
            sources: sources,
            submittedText: newsText,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  Future<void> _openArchives() async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const NewsScreen()),
    );
    if (!mounted || selected == null || selected.trim().isEmpty) return;
    setState(() {
      newsController.text = selected.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int charCount = newsController.text.trim().length;
    final int wordCount = newsController.text.trim().isEmpty
        ? 0
        : newsController.text.trim().split(RegExp(r'\s+')).length;

    return Scaffold(
      body: NewsroomBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 18),
                    _buildInputCard(charCount, wordCount),
                    const SizedBox(height: 18),
                    _buildNavigationDock(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Image.asset('assets/images/img2.png', fit: BoxFit.contain),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Fake News Detector',
                        style: AppTheme.mastheadStyle(fontSize: 26),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.realEmerald.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.realEmerald.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppTheme.realEmerald,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Live AI',
                            style: AppTheme.bodyStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.realEmerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Verify breaking headlines, social posts, and articles with live news sources & Gemini AI.',
                  style: AppTheme.bodyStyle(
                    fontSize: 13.5,
                    color: AppTheme.mutedInk,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(int charCount, int wordCount) {
    return GlassCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Paste News Article or Headline',
                style: AppTheme.bodyStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (charCount > 0)
                TextButton.icon(
                  onPressed: isLoading
                      ? null
                      : () {
                          setState(() {
                            newsController.clear();
                          });
                        },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppTheme.mutedInk,
                  ),
                  label: Text(
                    'Clear',
                    style: AppTheme.bodyStyle(
                      fontSize: 12.5,
                      color: AppTheme.mutedInk,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: TextField(
              controller: newsController,
              maxLines: 5,
              minLines: 4,
              onChanged: (_) => setState(() {}),
              style: AppTheme.bodyStyle(
                fontSize: 15,
                color: Colors.white,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'Paste the news article or claim here...',
                hintStyle: AppTheme.bodyStyle(
                  fontSize: 14.5,
                  color: Colors.white.withValues(alpha: 0.65),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$wordCount words • $charCount chars',
                style: AppTheme.bodyStyle(
                  fontSize: 12,
                  color: AppTheme.mutedInk,
                ),
              ),
              Text(
                'Quick samples:',
                style: AppTheme.bodyStyle(
                  fontSize: 12,
                  color: AppTheme.mutedInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sampleClaims.map((sample) {
              return ActionChip(
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
                avatar: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: AppTheme.accentGold,
                ),
                label: Text(
                  sample['label']!,
                  style: AppTheme.bodyStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                onPressed: isLoading
                    ? null
                    : () {
                        setState(() {
                          newsController.text = sample['text']!;
                        });
                      },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: isLoading ? null : AppTheme.brandGradient,
                color: isLoading ? Colors.white.withValues(alpha: 0.2) : null,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.crimsonRose.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : checkNews,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.fact_check_rounded, size: 22),
                label: Text(
                  isLoading ? 'Checking Live News...' : 'Check News',
                  style: AppTheme.bodyStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationDock() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool wide = constraints.maxWidth > 620;
        final cards = [
          _buildDockCard(
            title: 'View History',
            subtitle: searchHistory.isEmpty
                ? 'No checks yet'
                : '${searchHistory.length} checked',
            icon: Icons.history_rounded,
            accent: AppTheme.accentGold,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoryScreen(history: searchHistory),
                ),
              );
            },
          ),
          _buildDockCard(
            title: 'View News',
            subtitle: 'Browse Fake & True CSV',
            icon: Icons.article_rounded,
            accent: AppTheme.wireBlue,
            onTap: _openArchives,
          ),
          _buildDockCard(
            title: 'About App',
            subtitle: 'How AI + RSS works',
            icon: Icons.info_outline_rounded,
            accent: AppTheme.realEmerald,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
        ];

        if (wide) {
          return Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 12),
              Expanded(child: cards[1]),
              const SizedBox(width: 12),
              Expanded(child: cards[2]),
            ],
          );
        }
        return Column(
          children: [
            cards[0],
            const SizedBox(height: 10),
            cards[1],
            const SizedBox(height: 10),
            cards[2],
          ],
        );
      },
    );
  }

  Widget _buildDockCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 16,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.bodyStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppTheme.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppTheme.mutedInk,
            ),
          ],
        ),
      ),
    );
  }
}
