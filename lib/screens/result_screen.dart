import 'package:fake_true_news/theme/app_theme.dart';
import 'package:fake_true_news/widgets/newsroom_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ResultScreen extends StatelessWidget {
  final String prediction;
  final double? confidence;
  final String explanation;
  final String method;
  final List<Map<String, dynamic>> sources;
  final String submittedText;

  const ResultScreen({
    super.key,
    required this.prediction,
    this.confidence,
    this.explanation = '',
    this.method = '',
    this.sources = const [],
    this.submittedText = '',
  });

  String _formatMethod(String raw) {
    switch (raw) {
      case 'gemini + newsapi':
        return 'Verified with Gemini + NewsAPI';
      case 'gemini + live_news':
        return 'Verified with Gemini + Live News';
      case 'gemini':
        return 'Verified with Gemini AI';
      case 'gemini_search + newsapi':
        return 'Verified with Gemini + Search & NewsAPI';
      case 'gemini_search':
        return 'Verified with Gemini + Google Search';
      case 'newsapi':
        return 'Checked against Live NewsAPI';
      case 'live_news':
        return 'Checked against Live News RSS';
      case 'local_ml':
        return 'Offline Dataset Model';
      default:
        return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = VerdictStyle.fromPrediction(prediction);
    final String summary =
        explanation.isNotEmpty ? explanation : style.defaultSummary;
    final double clampedConfidence =
        (confidence ?? 0.0).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Result'),
      ),
      body: NewsroomBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildVerdictHero(style, clampedConfidence),
                    const SizedBox(height: 16),
                    _buildBriefCard(style, summary),
                    if (submittedText.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildSubmittedClaimCard(),
                    ],
                    if (sources.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildSourcesSection(context),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text(
                          'Go Back',
                          style: AppTheme.bodyStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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

  Widget _buildVerdictHero(VerdictStyle style, double clampedConfidence) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderColor: style.color.withValues(alpha: 0.65),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: style.color.withValues(alpha: 0.6)),
                ),
                child: Text(
                  style.stamp,
                  style: AppTheme.bodyStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: style.color,
                  ),
                ),
              ),
              if (method.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.24)),
                  ),
                  child: Text(
                    _formatMethod(method),
                    style: AppTheme.bodyStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.mutedInk,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: style.color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(color: style.color.withValues(alpha: 0.55)),
            ),
            child: Icon(style.icon, size: 50, color: style.color),
          ),
          const SizedBox(height: 16),
          Text(
            style.headline,
            textAlign: TextAlign.center,
            style: AppTheme.mastheadStyle(fontSize: 28),
          ),
          if (confidence != null) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Confidence',
                  style: AppTheme.bodyStyle(
                    fontSize: 13,
                    color: AppTheme.mutedInk,
                  ),
                ),
                Text(
                  '${(clampedConfidence * 100).toStringAsFixed(0)}%',
                  style: AppTheme.bodyStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: style.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: clampedConfidence,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.14),
                valueColor: AlwaysStoppedAnimation<Color>(style.color),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBriefCard(VerdictStyle style, String summary) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fact-Check Summary',
            style: AppTheme.bodyStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.accentGold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: style.color, width: 3),
              ),
            ),
            child: Text(
              summary,
              style: AppTheme.bodyStyle(
                fontSize: 15,
                color: Colors.white,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmittedClaimCard() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      fillColor: AppTheme.glassFillLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Checked Excerpt',
            style: AppTheme.bodyStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.mutedInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            submittedText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.bodyStyle(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.85),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourcesSection(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Real-World Sources',
                style: AppTheme.bodyStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.wireBlue,
                ),
              ),
              Text(
                '${sources.length} found',
                style: AppTheme.bodyStyle(
                  fontSize: 12,
                  color: AppTheme.mutedInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(sources.length, (index) {
            final src = sources[index];
            final title = (src['title'] ?? 'Source').toString();
            final sourceName = (src['source'] ?? 'Web').toString();
            final publishedAt = (src['published_at'] ?? '').toString();
            final url = (src['url'] ?? '').toString();

            return Container(
              margin: EdgeInsets.only(
                bottom: index == sources.length - 1 ? 0 : 10,
              ),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.wireBlue.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                sourceName,
                                style: AppTheme.bodyStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.wireBlue,
                                ),
                              ),
                            ),
                            if (publishedAt.isNotEmpty)
                              Text(
                                publishedAt,
                                style: AppTheme.bodyStyle(
                                  fontSize: 11,
                                  color: AppTheme.mutedInk,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          title,
                          style: AppTheme.bodyStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                        if (url.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          SelectableText(
                            url,
                            style: AppTheme.bodyStyle(
                              fontSize: 11.5,
                              color: Colors.lightBlueAccent,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (url.isNotEmpty)
                    IconButton(
                      tooltip: 'Copy source URL',
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: url));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Source URL copied to clipboard!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
