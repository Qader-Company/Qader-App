import '../../../../core/router/route_args.dart';
import '../../domain/entities/expert_report.dart';

/// Sample report for the preview routes.
const previewExpertReport = ExpertReport(
  criteria: [
    ExpertCriterion(name: 'Technical Skills', score: 4, weight: 35),
    ExpertCriterion(name: 'Communication Skills', score: 3, weight: 35),
    ExpertCriterion(name: 'Problem Solving', score: 4),
    ExpertCriterion(name: 'Soft Skills', score: 3),
  ],
  hrReport:
      'Demonstrates strong leadership, fostering a collaborative environment '
      'through effective communication. Consistently delivers high-quality '
      'performance while promoting a positive team culture.',
  technicalReport:
      'Exhibits advanced technical proficiency, with a strong ability to '
      'analyze complex problems and deliver high-quality, innovative '
      'solutions. Effectively executes projects while maintaining seamless '
      'technical communication with the team.',
  psychologyReport:
      'Displays exceptional workplace behavior, demonstrating adaptability '
      'and composure under pressure. Maintains effective communication and '
      'consistently contributes to a positive, collaborative team '
      'environment.',
  finalFeedback:
      'The candidate demonstrated strong communication skills and a solid '
      'understanding of the role requirements. They provided clear, '
      'well-structured answers and showed genuine enthusiasm for the '
      'position. Overall, I recommend moving forward with this candidate to '
      'the next stage.',
);

/// The rejected item and its last offer, prefilled in "Replacement Offer".
const previewReplacementTarget = ReplacementTarget(
  itemId: '1',
  salary: 6500,
  currency: 'USD',
  contractType: 'managed',
  interviewRequired: true,
);
