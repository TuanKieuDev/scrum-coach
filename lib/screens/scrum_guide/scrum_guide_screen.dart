import 'package:flutter/material.dart';
import '../../models/scrum_guide_section.dart';
import '../../services/scrum_guide_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/ad_banner_widget.dart';
import 'scrum_guide_detail_screen.dart';

class ScrumGuideScreen extends StatefulWidget {
  final String? initialSectionId;

  const ScrumGuideScreen({super.key, this.initialSectionId});

  @override
  State<ScrumGuideScreen> createState() => _ScrumGuideScreenState();
}

class _ScrumGuideScreenState extends State<ScrumGuideScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrumGuideService _guideService = ScrumGuideService.instance;

  String _selectedCategory = 'All';
  List<ScrumGuideSection> _filteredSections = [];
  bool _isLoading = true;

  final List<Map<String, String>> _categories = const [
    {'id': 'All', 'label': 'All'},
    {'id': 'Overview', 'label': 'Overview'},
    {'id': 'Team', 'label': 'Scrum Team'},
    {'id': 'Events', 'label': 'Events'},
    {'id': 'Artifacts', 'label': 'Artifacts'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _guideService.loadScrumGuide();
    if (mounted) {
      setState(() {
        _isLoading = false;
        _applyFilter();
      });

      // Nếu có yêu cầu mở thẳng 1 section cụ thể (từ quiz hoặc bookmark)
      if (widget.initialSectionId != null) {
        final target = _guideService.getSectionById(widget.initialSectionId!);
        if (target != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ScrumGuideDetailScreen(section: target),
                ),
              );
            }
          });
        }
      }
    }
  }

  void _applyFilter() {
    _filteredSections = _guideService.search(
      _searchController.text,
      category: _selectedCategory,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scrum Guide 2020',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            Text(
              '2020 Scrum Guide Summary & Exam Traps',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading Scrum Guide 2020...'),
                ],
              ),
            )
          : Column(
              children: [
                // Search Input Card
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _applyFilter();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search: Sprint Goal, Daily Scrum, DoD, PO...',
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        color: isDark ? Colors.white38 : Colors.black38,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, size: 22),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _applyFilter();
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat['id'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            cat['label']!,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primaryBlue,
                          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.grey.shade200,
                          showCheckmark: false,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide.none,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedCategory = cat['id']!;
                                _applyFilter();
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 6),

                // Sections List
                Expanded(
                  child: _filteredSections.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.menu_book_rounded,
                                size: 56,
                                color: isDark ? Colors.white24 : Colors.black26,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No sections match "${_searchController.text}"',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                          itemCount: _filteredSections.length,
                          itemBuilder: (context, index) {
                            final section = _filteredSections[index];
                            return _buildSectionCard(context, section, isDark);
                          },
                        ),
                ),
              ],
            ),
      bottomNavigationBar: const AdBannerWidget(),
    );
  }

  Widget _buildSectionCard(BuildContext context, ScrumGuideSection section, bool isDark) {
    Color badgeColor;
    switch (section.category) {
      case 'Team':
        badgeColor = const Color(0xFF0284C7);
        break;
      case 'Events':
        badgeColor = const Color(0xFF7C3AED);
        break;
      case 'Artifacts':
        badgeColor = const Color(0xFF059669);
        break;
      default:
        badgeColor = const Color(0xFFEA580C);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ScrumGuideDetailScreen(section: section),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          section.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: badgeColor,
                          ),
                        ),
                      ),
                    ),
                    if (section.examTips.isNotEmpty) const SizedBox(width: 8),
                    if (section.examTips.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.stars_rounded, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              '${section.examTips.length} exam tips',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  section.titleEn,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  section.contentEn.replaceAll('\n', ' '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

