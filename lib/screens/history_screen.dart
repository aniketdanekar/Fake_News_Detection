import 'package:fake_true_news/screens/result_screen.dart';
import 'package:fake_true_news/theme/app_theme.dart';
import 'package:fake_true_news/widgets/newsroom_backdrop.dart';
import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> history;

  const HistoryScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: NewsroomBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: history.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final item = history[index];
                        final String text = (item['text'] ?? '').toString();
                        final String prediction =
                            (item['prediction'] ?? 'Unverified').toString();
                        final style = VerdictStyle.fromPrediction(prediction);
                        final double? confidence = item['confidence'] is num
                            ? (item['confidence'] as num).toDouble()
                            : null;
                        final String explanation =
                            (item['explanation'] ?? '').toString();
                        final String method = (item['method'] ?? '').toString();
                        final List<Map<String, dynamic>> sources =
                            item['sources'] is List
                                ? (item['sources'] as List)
                                    .whereType<Map>()
                                    .map((e) => Map<String, dynamic>.from(e))
                                    .toList()
                                : [];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ResultScreen(
                                    prediction: prediction,
                                    confidence: confidence,
                                    explanation: explanation,
                                    method: method,
                                    sources: sources,
                                    submittedText: text,
                                  ),
                                ),
                              );
                            },
                            child: GlassCard(
                              padding: const EdgeInsets.all(16),
                              borderRadius: 16,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color:
                                          style.color.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      style.icon,
                                      color: style.color,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              prediction,
                                              style: AppTheme.bodyStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: style.color,
                                              ),
                                            ),
                                            if (confidence != null)
                                              Text(
                                                '${(confidence * 100).toStringAsFixed(0)}%',
                                                style: AppTheme.bodyStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.mutedInk,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          text,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTheme.bodyStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w600,
                                            height: 1.4,
                                          ),
                                        ),
                                        if (explanation.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            explanation,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.bodyStyle(
                                              fontSize: 12.5,
                                              color: AppTheme.mutedInk,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppTheme.mutedInk,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GlassCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 46,
              color: AppTheme.accentGold,
            ),
            const SizedBox(height: 14),
            Text(
              'No history available yet!',
              style: AppTheme.mastheadStyle(fontSize: 22),
            ),
            const SizedBox(height: 8),
            Text(
              'News articles and claims you verify will show up here.',
              textAlign: TextAlign.center,
              style: AppTheme.bodyStyle(fontSize: 14, color: AppTheme.mutedInk),
            ),
          ],
        ),
      ),
    );
  }
}
