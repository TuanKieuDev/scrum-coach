import '../models/ai_analysis_result.dart';
import '../models/question.dart';

class AiTutorService {
  AiTutorService._();
  static final AiTutorService instance = AiTutorService._();

  /// Analyzes a question against Scrum Guide 2020 rules and common PSM I exam traps.
  AiAnalysisResult analyzeQuestion(Question question) {
    final text = '${question.question} ${question.explanation}'.toLowerCase();

    // 1. Identify the most relevant Scrum Guide 2020 section
    String sectionId = 'definition';
    String sectionTitle = 'Scrum Definition';

    if (text.contains('daily scrum') || text.contains('daily meeting') || text.contains('15 minute')) {
      sectionId = 'daily_scrum';
      sectionTitle = 'Daily Scrum (15-min event for Developers)';
    } else if (text.contains('sprint planning') || text.contains('topic 1') || text.contains('topic 2') || text.contains('topic 3')) {
      sectionId = 'sprint_planning';
      sectionTitle = 'Sprint Planning';
    } else if (text.contains('sprint review') || text.contains('working session') || text.contains('demo')) {
      sectionId = 'sprint_review';
      sectionTitle = 'Sprint Review';
    } else if (text.contains('retrospective') || text.contains('retro')) {
      sectionId = 'sprint_retrospective';
      sectionTitle = 'Sprint Retrospective';
    } else if (text.contains('product owner') || text.contains('maximizing value') || text.contains('single person')) {
      sectionId = 'product_owner';
      sectionTitle = 'Product Owner Accountabilities';
    } else if (text.contains('scrum master') || text.contains('true leader') || text.contains('servant') || text.contains('impediment')) {
      sectionId = 'scrum_master';
      sectionTitle = 'Scrum Master Accountabilities';
    } else if (text.contains('definition of done') || text.contains('increment') || text.contains('dod') || text.contains('usable')) {
      sectionId = 'increment';
      sectionTitle = 'Increment & Definition of Done';
    } else if (text.contains('product backlog') || text.contains('product goal') || text.contains('refinement') || text.contains('sizing')) {
      sectionId = 'product_backlog';
      sectionTitle = 'Product Backlog & Product Goal';
    } else if (text.contains('sprint backlog') || text.contains('sprint goal')) {
      sectionId = 'sprint_backlog';
      sectionTitle = 'Sprint Backlog & Sprint Goal';
    } else if (text.contains('sprint') || text.contains('cancel') || text.contains('timebox')) {
      sectionId = 'sprint';
      sectionTitle = 'The Sprint';
    } else if (text.contains('self-managing') || text.contains('cross-functional') || text.contains('team size') || text.contains('hierarchy')) {
      sectionId = 'scrum_team';
      sectionTitle = 'The Scrum Team';
    } else if (text.contains('value') || text.contains('commitment') || text.contains('courage') || text.contains('focus') || text.contains('openness') || text.contains('respect')) {
      sectionId = 'values';
      sectionTitle = 'Scrum Values';
    } else if (text.contains('pillar') || text.contains('transparency') || text.contains('inspection') || text.contains('adaptation') || text.contains('empiric') || text.contains('lean')) {
      sectionId = 'theory';
      sectionTitle = 'Scrum Theory & 3 Pillars';
    }

    // 2. Build core summary
    final correctOptionsText = question.correctAnswers
        .where((i) => i >= 0 && i < question.options.length)
        .map((i) => question.options[i])
        .join('; ');

    final coreSummary = question.isMultiSelect
        ? 'This is a multi-select question. The correct answers are: "$correctOptionsText".'
        : 'The correct answer is: "$correctOptionsText".';

    // 3. Why it's correct
    final whyCorrect = question.explanation.trim().isNotEmpty
        ? question.explanation.trim()
        : 'According to the 2020 Scrum Guide, this ensures empiricism, transparency, and clear accountabilities within the Scrum Team.';

    // 4. Common exam trap analysis
    final isTrueFalse = question.options.length == 2 &&
        question.options.any((o) => o.toLowerCase() == 'true' || o.toLowerCase() == 'false');
    String trapExplanation;
    if (question.isMultiSelect) {
      trapExplanation =
          'TRAP ALERT: Scrum.org multi-select questions often include distractors that sound reasonable in traditional project management (e.g., management sign-offs, assigning tasks, or extra handoffs). Remember that Scrum Teams are self-managing and focused on delivering usable Increments.';
    } else if (isTrueFalse || text.contains('true') || text.contains('false')) {
      trapExplanation =
          'COMMON TRAP: True/False questions in PSM I frequently flip a single key word (such as changing "may" to "must", "recommended" to "mandatory", or testing outdated 2017 Scrum Guide rules). Remember the 2020 Scrum Guide is purposefully incomplete and lightweight.';
    } else {
      trapExplanation =
          'WATCH OUT FOR DISTRACTORS: Wrong options usually reflect traditional command-and-control habits (a Project Manager assigning work, status reporting to managers, or formal sign-off gates). In Scrum, only the 3 accountabilities (PO, SM, Developers) collaborate empirically.';
    }

    // 5. Golden exam rule
    String examTakeaway;
    if (sectionId == 'daily_scrum') {
      examTakeaway =
          'Golden Rule: The Daily Scrum is a 15-minute event exclusively for the Developers to inspect progress toward the Sprint Goal. The Scrum Master does not run it or require status reports.';
    } else if (sectionId == 'product_owner') {
      examTakeaway =
          'Golden Rule: The Product Owner is one person (not a committee) accountable for maximizing product value. Anyone wanting to change the Product Backlog must convince the PO.';
    } else if (sectionId == 'scrum_master') {
      examTakeaway =
          'Golden Rule: The Scrum Master is a true leader who serves, does not assign tasks, and focuses on removing impediments and coaching Scrum effectiveness.';
    } else if (sectionId == 'increment') {
      examTakeaway =
          'Golden Rule: An Increment may be delivered to stakeholders at any time during the Sprint as soon as it meets the Definition of Done—never wait for the Sprint Review as a release gate.';
    } else if (sectionId == 'sprint') {
      examTakeaway =
          'Golden Rule: Sprints are fixed-length events of one month or less, starting immediately after the previous Sprint. Only the Product Owner can cancel a Sprint if the Sprint Goal becomes obsolete.';
    } else if (sectionId == 'sprint_planning') {
      examTakeaway =
          'Golden Rule: Sprint Planning addresses 3 topics (Why -> What -> How). Only the Developers decide how the chosen work gets done.';
    } else {
      examTakeaway =
          'Golden Rule: Stick closely to the exact wording of the 2020 Scrum Guide, honoring empiricism (Transparency, Inspection, Adaptation) and a self-managing Scrum Team.';
    }

    return AiAnalysisResult(
      coreSummary: coreSummary,
      whyCorrect: whyCorrect,
      trapExplanation: trapExplanation,
      examTakeaway: examTakeaway,
      relatedSectionId: sectionId,
      relatedSectionTitle: sectionTitle,
    );
  }
}
