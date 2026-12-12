import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/scrum_guide_section.dart';
import '../../utils/app_colors.dart';

class ScrumGuideDetailScreen extends StatefulWidget {
  final ScrumGuideSection section;

  const ScrumGuideDetailScreen({super.key, required this.section});

  @override
  State<ScrumGuideDetailScreen> createState() => _ScrumGuideDetailScreenState();
}

class _ScrumGuideDetailScreenState extends State<ScrumGuideDetailScreen> {
  double _fontSize = 15.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final section = widget.section;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          section.titleEn,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Adjust text size',
            icon: const Icon(Icons.format_size_rounded),
            onPressed: _showFontSizeDialog,
          ),
          IconButton(
            tooltip: 'Copy section',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              final textToCopy = '=== ${section.titleEn} ===\n\n${section.contentEn}';
              Clipboard.setData(ClipboardData(text: textToCopy));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Section content copied to clipboard!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category & Title Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryBlue.withValues(alpha: isDark ? 0.25 : 0.12),
                    AppColors.primaryBlue.withValues(alpha: isDark ? 0.10 : 0.04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      section.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    section.titleEn,
                    style: TextStyle(
                      fontSize: _fontSize + 4,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),

            // PSM I Exam Tips & Traps Alert Box
            if (section.examTips.isNotEmpty) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: isDark ? 0.15 : 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.shade700, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 22),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Key Takeaways & PSM I Exam Traps',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...section.examTips.map(
                      (tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('🎯 ', style: TextStyle(fontSize: 13)),
                            Expanded(
                              child: Text(
                                tip,
                                style: TextStyle(
                                  fontSize: _fontSize - 1,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 22),
            const Divider(),
            const SizedBox(height: 14),

            // Official English Content
            Text(
              section.contentEn,
              style: TextStyle(fontSize: _fontSize, height: 1.65),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Text Size',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('A', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: _fontSize,
                        min: 13.0,
                        max: 22.0,
                        divisions: 9,
                        label: '${_fontSize.toInt()} px',
                        onChanged: (val) {
                          setModalState(() => _fontSize = val);
                          setState(() => _fontSize = val);
                        },
                      ),
                    ),
                    const Text('A', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
