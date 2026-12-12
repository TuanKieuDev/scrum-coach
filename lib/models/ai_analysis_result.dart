class AiAnalysisResult {
  final String coreSummary;
  final String whyCorrect;
  final String trapExplanation;
  final String examTakeaway;
  final String relatedSectionId;
  final String relatedSectionTitle;

  const AiAnalysisResult({
    required this.coreSummary,
    required this.whyCorrect,
    required this.trapExplanation,
    required this.examTakeaway,
    required this.relatedSectionId,
    required this.relatedSectionTitle,
  });
}

