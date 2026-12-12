import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrum_exam_prep/models/exam_result.dart';
import '../../models/exam_set.dart';
import '../../models/topic.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/native_ad_widget.dart';
import '../../widgets/topic_progress_tile.dart';
import '../exam/quiz_screen.dart';
import '../scrum_guide/scrum_guide_screen.dart';

class PracticeExamScreen extends StatefulWidget {
  final int initialTabIndex;

  const PracticeExamScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<PracticeExamScreen> createState() => _PracticeExamScreenState();
}

class _PracticeExamScreenState extends State<PracticeExamScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedSetSize = 20;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- Modal Helpers ---
  void _showStartExamModal(
    BuildContext context, {
    required ExamProvider provider,
    required String title,
    required String description,
    required int questionCount,
    required int timeMinutes,
    required VoidCallback onStart,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: ctx.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.timer_outlined, color: AppColors.primaryBlue, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ctx.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: TextStyle(fontSize: 12.5, color: ctx.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ctx.chipBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ctx.borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildExamParam(ctx, Icons.quiz_outlined, '$questionCount Qs', 'Questions'),
                  _buildExamParam(ctx, Icons.timer_outlined, '$timeMinutes min', 'Duration'),
                  _buildExamParam(ctx, Icons.verified_outlined, '85%', 'Passing Score'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'The countdown starts immediately. When time expires, your answers will be automatically submitted and graded.',
                    style: TextStyle(fontSize: 12, color: ctx.textSecondary, height: 1.35),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  onStart();
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 22),
                label: const Text('Start Timed Exam'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExamParam(BuildContext context, IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.textPrimary),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: context.textSecondary),
        ),
      ],
    );
  }

  void _showExamTipsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: ctx.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ctx.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.tips_and_updates_rounded, color: AppColors.warning, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    'PSM I Exam Strategy (60 Min)',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: ctx.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Answering 80 questions in 60 minutes requires disciplined pacing:',
                style: TextStyle(fontSize: 13, color: ctx.textSecondary),
              ),
              const SizedBox(height: 16),
              _buildTipItem(
                context,
                icon: Icons.speed_rounded,
                color: AppColors.primaryBlue,
                title: '1. The 45-Second Rule',
                desc: 'You have an average of 45 seconds per question. Don\'t spend more than 1 minute on any item—pick your best choice, flag it, and move on.',
              ),
              _buildTipItem(
                context,
                icon: Icons.flag_outlined,
                color: AppColors.warning,
                title: '2. Flag Tough Questions',
                desc: 'Use the Flag icon in the top bar. Once you finish all 80 questions, use the Question Navigator to review flagged items.',
              ),
              _buildTipItem(
                context,
                icon: Icons.checklist_rounded,
                color: AppColors.accentTeal,
                title: '3. Watch Required Answer Counts',
                desc: 'Read carefully: "(Choose two)", "(Choose three)", or "(Select the best answer)". Missing an option earns zero points.',
              ),
              _buildTipItem(
                context,
                icon: Icons.menu_book_rounded,
                color: AppColors.accentPurple,
                title: '4. Stick to the 2020 Scrum Guide',
                desc: 'Scrum 2020 uses "Developers" (not Development Team) and "True Leader who serves" (not Servant Leader). Sprint Goal is the commitment for Sprint Backlog.',
              ),
              _buildTipItem(
                context,
                icon: Icons.done_all_rounded,
                color: AppColors.success,
                title: '5. Never Leave Any Question Blank',
                desc: 'Scrum.org does not penalize wrong answers. Make sure you answer all 80/80 questions before the 60 minutes expire!',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.chipBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Topic Practice Modal ---
  void _startTopicPractice(BuildContext context, ExamProvider provider, ScrumTopic topic) {
    final questions = provider.getQuestionsByTopic(topic.id);
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No questions available for ${topic.nameVi}')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: ctx.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(topic.icon, color: topic.color, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.nameVi,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: ctx.textPrimary,
                        ),
                      ),
                      Text(
                        'Bank: ${questions.length} questions',
                        style: TextStyle(
                          fontSize: 13,
                          color: ctx.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Mode 1: Practice Mode (Instant explanation)
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: ctx.borderColor),
              ),
              leading: const Icon(Icons.menu_book_rounded, color: AppColors.primaryBlue),
              title: Text('Practice Mode', style: TextStyle(fontWeight: FontWeight.w600, color: ctx.textPrimary)),
              subtitle: Text('Instant answer feedback & 2020 Scrum Guide explanations', style: TextStyle(color: ctx.textSecondary, fontSize: 12)),
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: ctx.textMuted),
              onTap: () {
                Navigator.pop(ctx);
                provider.startExamSession(
                  questions: questions,
                  title: topic.nameVi,
                  isPractice: true,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            // Mode 2: Timed Quiz
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: ctx.borderColor),
              ),
              leading: const Icon(Icons.timer_outlined, color: AppColors.accentTeal),
              title: Text('Timed Quiz Mode', style: TextStyle(fontWeight: FontWeight.w600, color: ctx.textPrimary)),
              subtitle: Text('45s per question countdown, graded pass/fail at the end', style: TextStyle(color: ctx.textSecondary, fontSize: 12)),
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: ctx.textMuted),
              onTap: () {
                Navigator.pop(ctx);
                provider.startExamSession(
                  questions: questions,
                  title: 'Quiz: ${topic.nameVi}',
                  isPractice: false,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final totalQuestions = provider.allQuestions.length;
    final hasFullBank = provider.hasFullBank;
    final examSets = provider.getExamSets(setSize: _selectedSetSize);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice & Mock Exams'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tips_and_updates_outlined, color: AppColors.primaryBlue),
            tooltip: '60-minute exam strategy',
            onPressed: () => _showExamTipsModal(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryBlue,
          unselectedLabelColor: context.textSecondary,
          indicatorColor: AppColors.primaryBlue,
          indicatorWeight: 3,
          tabs: const [
            Tab(
              icon: Icon(Icons.assignment_rounded, size: 20),
              text: 'Mock Exams',
            ),
            Tab(
              icon: Icon(Icons.menu_book_rounded, size: 20),
              text: 'By Topic',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ================= TAB 1: BỘ ĐỀ & THI THỬ =================
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Section 1: Full Simulation Banner
              Text(
                'Scrum.org PSM I Exam Simulator',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 10),

              _buildFullExamCard(
                context: context,
                title: 'PSM I Full Mock Exam (80 Qs • 60 Min)',
                subtitle: hasFullBank
                    ? '80 random questions from your bank of $totalQuestions items under official 60-minute timing.'
                    : 'Full 80-question / 60-minute simulation. 85% passing score (68/80).',
                questionCount: 80,
                timeMinutes: 60,
                bestResult: provider.getBestResultForTitle('PSM I Full Mock Exam'),
                attempts: provider.getAttemptsForTitle('PSM I Full Mock Exam'),
                onStart: () {
                  _showStartExamModal(
                    context,
                    provider: provider,
                    title: 'PSM I Full Mock Exam',
                    description: 'Full Scrum.org simulation: 80 questions / 60 minutes / 85% to pass',
                    questionCount: 80,
                    timeMinutes: 60,
                    onStart: () {
                      final examQuestions = provider.getFullMockExamQuestions(targetCount: 80);
                      provider.startExamSession(
                        questions: examQuestions,
                        title: 'PSM I Full Mock Exam',
                        isPractice: false,
                        timeLimitSeconds: 60 * 60,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const QuizScreen()),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 24),

              // Section 2: Partitioned Exam Sets
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Practice Exam Sets (${examSets.length} Sets)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$_selectedSetSize Qs/set',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Choose set size to split the question bank to fit your study schedule:',
                style: TextStyle(fontSize: 12, color: context.textSecondary),
              ),
              const SizedBox(height: 10),

              // Set Size Switcher Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [15, 20, 25, 30, 80].map((size) {
                    final isSelected = _selectedSetSize == size;
                    final setsCount = (totalQuestions / size).ceil();
                    final label = size == 80
                        ? '80 Qs (Full PSM I • $setsCount sets)'
                        : '$size Qs/set ($setsCount sets)';

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(label),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            _selectedSetSize = size;
                          });
                        },
                        selectedColor: AppColors.primaryBlue.withValues(alpha: 0.18),
                        checkmarkColor: AppColors.primaryBlue,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.primaryBlue : context.textSecondary,
                        ),
                        backgroundColor: context.surfaceColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? AppColors.primaryBlue : context.borderColor,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              if (examSets.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Center(
                    child: Text('Loading exam sets...', style: TextStyle(color: context.textSecondary)),
                  ),
                )
              else
                ...examSets.asMap().entries.expand((entry) {
                  final index = entry.key;
                  final set = entry.value;
                  final bestResult = provider.getBestResultForTitle(set.title);
                  final attempts = provider.getAttemptsForTitle(set.title);

                  final tile = _buildExamSetTile(
                    context: context,
                    set: set,
                    bestResult: bestResult,
                    attempts: attempts,
                    onStart: () {
                      _showStartExamModal(
                        context,
                        provider: provider,
                        title: set.title,
                        description: set.subtitle,
                        questionCount: set.questionCount,
                        timeMinutes: set.timeLimitMinutes,
                        onStart: () {
                          provider.startExamSession(
                            questions: set.questions,
                            title: set.title,
                            isPractice: false,
                            timeLimitSeconds: set.timeLimitSeconds,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const QuizScreen()),
                          );
                        },
                      );
                    },
                  );

                  if (index == 1) {
                    return [
                      tile,
                      const NativeAdWidget(margin: EdgeInsets.symmetric(vertical: 8)),
                    ];
                  }
                  return [tile];
                }),
            ],
          ),

          // ================= TAB 2: LUYỆN THEO CHỦ ĐỀ =================
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Domain Introduction Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: context.isDarkMode ? 0.15 : 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.school_rounded, color: AppColors.primaryBlue, size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'All $totalQuestions questions categorized across the 4 domains of the 2020 Scrum Guide. Master each domain to ace the real exam.',
                        style: TextStyle(
                          fontSize: 13,
                          color: context.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Shortcut to Scrum Guide 2020
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScrumGuideScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669).withValues(alpha: context.isDarkMode ? 0.15 : 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF059669).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.menu_book_rounded, color: Color(0xFF059669), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scrum Guide 2020 Reference',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: context.isDarkMode ? Colors.white : const Color(0xFF059669),
                              ),
                            ),
                            Text(
                              'All official sections & common PSM I exam traps',
                              style: TextStyle(
                                fontSize: 11,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF059669)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Quick 10 Practice Card
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick 10 Quiz',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '10 random questions for a quick knowledge check',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final quick10 = (List.of(provider.allQuestions)..shuffle()).take(10).toList();
                        provider.startExamSession(
                          questions: quick10,
                          title: 'Quick 10 Practice',
                          isPractice: true,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const QuizScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0D9488),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: const Text('Start', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Text(
                '4 Scrum PSM I Domains',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary),
              ),
              const SizedBox(height: 10),

              ...ScrumTopic.defaultTopics.map((topic) {
                final count = provider.getQuestionsByTopic(topic.id).length;
                return TopicProgressTile(
                  topic: topic,
                  totalQuestions: count,
                  onTap: () => _startTopicPractice(context, provider, topic),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFullExamCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required int questionCount,
    required int timeMinutes,
    required ExamResult? bestResult,
    required int attempts,
    required VoidCallback onStart,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Scrum.org PSM I Standard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (bestResult != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: bestResult.isPassed
                        ? AppColors.success
                        : AppColors.warning,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Best: ${bestResult.scorePercentage}% ${bestResult.isPassed ? '(Pass)' : ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.help_outline_rounded, size: 16, color: Colors.white70),
              const SizedBox(width: 4),
              Text('$questionCount Qs', style: const TextStyle(fontSize: 12, color: Colors.white)),
              const SizedBox(width: 14),
              const Icon(Icons.timer_outlined, size: 16, color: Colors.white70),
              const SizedBox(width: 4),
              Text('$timeMinutes min', style: const TextStyle(fontSize: 12, color: Colors.white)),
              const Spacer(),
              ElevatedButton(
                onPressed: onStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow_rounded, size: 20),
                    SizedBox(width: 4),
                    Text('Start Exam', style: TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExamSetTile({
    required BuildContext context,
    required ExamSet set,
    required dynamic bestResult,
    required int attempts,
    required VoidCallback onStart,
  }) {
    final bool isPassed = bestResult != null && bestResult.isPassed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPassed
              ? AppColors.success.withValues(alpha: 0.35)
              : context.borderColor,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onStart,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isPassed
                                ? context.successBgColor
                                : AppColors.primaryBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${set.index}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isPassed ? AppColors.success : AppColors.primaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              set.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              set.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (bestResult != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isPassed ? context.successBgColor : context.warningBgColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${bestResult.scorePercentage}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isPassed ? AppColors.success : AppColors.warning,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: context.chipBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Not started',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.quiz_outlined, size: 15, color: context.textSecondary),
                    const SizedBox(width: 4),
                    Text('${set.questionCount} Qs', style: TextStyle(fontSize: 12, color: context.textSecondary)),
                    const SizedBox(width: 14),
                    Icon(Icons.timer_outlined, size: 15, color: context.textSecondary),
                    const SizedBox(width: 4),
                    Text('${set.timeLimitMinutes} min', style: TextStyle(fontSize: 12, color: context.textSecondary)),
                    if (attempts > 0) ...[
                      const SizedBox(width: 14),
                      Icon(Icons.refresh_rounded, size: 15, color: context.textSecondary),
                      const SizedBox(width: 4),
                      Text('$attempts attempts', style: TextStyle(fontSize: 12, color: context.textSecondary)),
                    ],
                    const Spacer(),
                    ElevatedButton(
                      onPressed: onStart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: const Text('Start'),
                    ),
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

