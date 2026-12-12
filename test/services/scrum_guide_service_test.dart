import 'package:flutter_test/flutter_test.dart';
import 'package:scrum_exam_prep/services/scrum_guide_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ScrumGuideService tests', () {
    test('loads scrum_guide_2020.json and searches content, tips, and category', () async {
      final service = ScrumGuideService.instance;
      final sections = await service.loadScrumGuide();

      expect(sections, isNotEmpty);
      expect(service.isLoaded, isTrue);

      final daily = service.getSectionById('daily_scrum');
      expect(daily, isNotNull);
      expect(daily!.titleEn, 'Daily Scrum');

      // Search in content
      final enMatches = service.search('Sprint Goal');
      expect(enMatches, isNotEmpty);

      // Search in exam tips / Definition of Done
      final dodMatches = service.search('Definition of Done');
      expect(dodMatches.any((s) => s.id == 'increment'), isTrue);

      // Filter by category
      final eventSections = service.search('', category: 'Events');
      expect(eventSections, isNotEmpty);
      expect(eventSections.every((s) => s.category == 'Events'), isTrue);
    });
  });
}
