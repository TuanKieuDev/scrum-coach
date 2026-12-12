import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/scrum_guide_section.dart';

class ScrumGuideService {
  ScrumGuideService._();
  static final ScrumGuideService instance = ScrumGuideService._();

  List<ScrumGuideSection>? _cachedSections;
  bool _isLoading = false;

  List<ScrumGuideSection> get sections => _cachedSections ?? [];
  bool get isLoaded => _cachedSections != null && _cachedSections!.isNotEmpty;

  /// Tải toàn bộ nội dung Scrum Guide 2020 từ assets
  Future<List<ScrumGuideSection>> loadScrumGuide() async {
    if (isLoaded) return _cachedSections!;
    if (_isLoading) {
      while (_isLoading) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      return _cachedSections ?? [];
    }

    _isLoading = true;
    try {
      final jsonString = await rootBundle.loadString('assets/data/scrum_guide_2020.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      _cachedSections = jsonList.map((item) {
        return ScrumGuideSection.fromMap(Map<String, dynamic>.from(item));
      }).toList();

      debugPrint('[ScrumGuideService] Loaded ${_cachedSections!.length} Scrum Guide sections successfully.');
    } catch (e) {
      debugPrint('[ScrumGuideService] Error loading scrum_guide_2020.json: $e');
      _cachedSections = [];
    } finally {
      _isLoading = false;
    }

    return _cachedSections ?? [];
  }

  /// Tìm kiếm theo từ khóa và bộ lọc danh mục
  List<ScrumGuideSection> search(String query, {String? category}) {
    if (_cachedSections == null) return [];

    final q = query.trim().toLowerCase();
    return _cachedSections!.where((section) {
      final matchCategory = category == null ||
          category.isEmpty ||
          category == 'All' ||
          section.category.toLowerCase() == category.toLowerCase();

      if (!matchCategory) return false;
      if (q.isEmpty) return true;

      // Tìm kiếm trong cả tiếng Anh, tiếng Việt và mẹo thi
      final matchEn = section.titleEn.toLowerCase().contains(q) ||
          section.contentEn.toLowerCase().contains(q);
      final matchVi = section.titleVi.toLowerCase().contains(q) ||
          section.contentVi.toLowerCase().contains(q);
      final matchTips = section.examTips.any((tip) => tip.toLowerCase().contains(q));

      return matchEn || matchVi || matchTips;
    }).toList();
  }

  /// Tìm kiếm trực tiếp một phần theo id (hữu ích cho việc link từ câu hỏi sang guide)
  ScrumGuideSection? getSectionById(String id) {
    if (_cachedSections == null) return null;
    try {
      return _cachedSections!.firstWhere(
        (s) => s.id.toLowerCase() == id.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }
}

