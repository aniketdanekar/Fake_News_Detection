import 'package:csv/csv.dart';
import 'package:fake_true_news/theme/app_theme.dart';
import 'package:fake_true_news/widgets/newsroom_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, rootBundle;

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<List<dynamic>> _fakeNews = [];
  List<List<dynamic>> _trueNews = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCSV();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadCSV() async {
    final fakeData = await rootBundle.loadString('assets/datasets/Fake.csv');
    final trueData = await rootBundle.loadString('assets/datasets/True.csv');

    const converter = CsvToListConverter(
      eol: '\n',
      shouldParseNumbers: false,
    );

    final fakeList = converter.convert(fakeData.replaceAll('\r\n', '\n'));
    final trueList = converter.convert(trueData.replaceAll('\r\n', '\n'));

    // Remove headers
    if (fakeList.isNotEmpty) fakeList.removeAt(0);
    if (trueList.isNotEmpty) trueList.removeAt(0);

    if (!mounted) return;
    setState(() {
      _fakeNews = fakeList;
      _trueNews = trueList;
      _isLoading = false;
    });
  }

  List<List<dynamic>> _filterRows(List<List<dynamic>> rows) {
    if (_searchQuery.isEmpty) return rows;
    final q = _searchQuery.toLowerCase();
    return rows.where((row) {
      final title = row.isNotEmpty ? row[0].toString().toLowerCase() : '';
      final body = row.length > 1 ? row[1].toString().toLowerCase() : '';
      return title.contains(q) || body.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: AppTheme.inkDark.withValues(alpha: 0.72),
          title: const Text('News Datasets'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(104),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) =>
                              setState(() => _searchQuery = val.trim()),
                          style: AppTheme.bodyStyle(fontSize: 13.5),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: AppTheme.mutedInk,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: AppTheme.mutedInk,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            hintText: 'Search archived headlines or text...',
                            hintStyle: AppTheme.bodyStyle(
                              fontSize: 13,
                              color: AppTheme.mutedInk,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                TabBar(
                  indicatorColor: AppTheme.accentGold,
                  indicatorWeight: 3,
                  labelStyle: AppTheme.bodyStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentGold,
                  ),
                  unselectedLabelStyle: AppTheme.bodyStyle(
                    fontSize: 13,
                    color: AppTheme.mutedInk,
                  ),
                  labelColor: AppTheme.accentGold,
                  unselectedLabelColor: AppTheme.mutedInk,
                  tabs: [
                    Tab(text: 'Fake News (${_fakeNews.length})'),
                    Tab(text: 'True News (${_trueNews.length})'),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: NewsroomBackdrop(
          child: SafeArea(
            child: _isLoading
                ? Center(
                    child: GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(
                            color: AppTheme.accentGold,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Loading news datasets...',
                            style: AppTheme.bodyStyle(color: AppTheme.mutedInk),
                          ),
                        ],
                      ),
                    ),
                  )
                : TabBarView(
                    children: [
                      _newsList(_filterRows(_fakeNews), isFake: true),
                      _newsList(_filterRows(_trueNews), isFake: false),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _newsList(List<List<dynamic>> newsData, {required bool isFake}) {
    final Color accent =
        isFake ? AppTheme.fakeCrimson : AppTheme.realEmerald;
    final String tag = isFake ? 'Fake Dataset' : 'True Dataset';

    if (newsData.isEmpty) {
      return Center(
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No news available',
            style: AppTheme.bodyStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: newsData.length,
          itemBuilder: (context, index) {
            final news = newsData[index];
            final String title = news.isNotEmpty ? news[0].toString() : '';
            final String body = news.length > 1 ? news[1].toString() : '';
            final String subject = news.length > 2 ? news[2].toString() : '';
            final String date = news.length > 3 ? news[3].toString() : '';
            final String payload = body.isNotEmpty ? body : title;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                borderRadius: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            style: AppTheme.bodyStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                        if (subject.isNotEmpty)
                          Text(
                            subject,
                            style: AppTheme.bodyStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.accentGold,
                            ),
                          ),
                        if (date.isNotEmpty)
                          Text(
                            date,
                            style: AppTheme.bodyStyle(
                              fontSize: 11.5,
                              color: AppTheme.mutedInk,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: AppTheme.bodyStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodyStyle(
                        fontSize: 13.5,
                        color: AppTheme.mutedInk,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => copyToClipboard(payload),
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          label: Text(
                            'Copy',
                            style: AppTheme.bodyStyle(fontSize: 12.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context, payload),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.18),
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.fact_check_rounded, size: 16),
                          label: Text(
                            'Check This',
                            style: AppTheme.bodyStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('News copied to clipboard!'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
