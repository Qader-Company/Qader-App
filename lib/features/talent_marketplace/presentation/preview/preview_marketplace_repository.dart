import '../../../../core/network/either.dart';
import '../../../../core/network/failure.dart';
import '../../domain/entities/expert_checkout.dart';
import '../../domain/entities/expert_report.dart';
import '../../domain/entities/marketplace_query.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/repositories/marketplace_repository.dart';

/// Sample talents from the Figma frames, for preview routes only: never real
/// account data. Squad changes do nothing. With [empty] nothing is found.
class PreviewMarketplaceRepository implements MarketplaceRepository {
  const PreviewMarketplaceRepository({this.empty = false});
  final bool empty;

  static const _talent = MarketplaceTalent(
    id: '2847',
    code: 'QDR-2847',
    jobTitle: 'Full Stack Developer',
    professionalField: 'Full Stack Web Development',
    seniority: 'Senior',
    yearsOfExperience: 7,
    city: 'Cairo',
    country: 'Egypt',
    workTypes: ['Full Time'],
    workModes: ['Remote'],
    salary: IndicativeSalary(minimum: 4500, maximum: 6000, currency: r'$'),
    topSkills: ['React', 'Node.js', 'TypeScript'],
    actions: {'view_profile', 'add_to_squad'},
  );

  static const _options = [
    MarketplaceOption(value: '1', label: 'Option 1'),
    MarketplaceOption(value: '2', label: 'Option 2'),
  ];

  @override
  Future<Either<Failure, MarketplaceFilters>> filters(
    String workspaceId,
  ) async => const Right(
    MarketplaceFilters({
      'job_titles': _options,
      'seniority_levels': [
        MarketplaceOption(value: 'junior', label: 'Junior'),
        MarketplaceOption(value: 'mid_level', label: 'Mid-Level'),
        MarketplaceOption(value: 'senior', label: 'Senior'),
      ],
      'work_types': [
        MarketplaceOption(value: 'full_time', label: 'Full Time'),
        MarketplaceOption(value: 'part_time', label: 'Part Time'),
      ],
      'work_modes': [
        MarketplaceOption(value: 'remote', label: 'Remote'),
        MarketplaceOption(value: 'onsite', label: 'On Site'),
        MarketplaceOption(value: 'hybrid', label: 'Hybrid'),
      ],
      'skills': [
        MarketplaceOption(value: '4', label: 'React'),
        MarketplaceOption(value: '2', label: 'Laravel'),
      ],
      'tools': [MarketplaceOption(value: '3', label: 'Jira')],
      'currencies': [MarketplaceOption(value: '1', label: 'EGP')],
      'countries': [MarketplaceOption(value: '1', label: 'Egypt')],
      'cities': [MarketplaceOption(value: '1', label: 'Cairo', parent: '1')],
      'languages': [MarketplaceOption(value: '1', label: 'Arabic')],
      'language_proficiency_levels': [
        MarketplaceOption(value: 'native', label: 'Native'),
      ],
      'sort_options': [MarketplaceOption(value: 'newest', label: 'Newest')],
    }),
  );

  @override
  Future<Either<Failure, MarketplacePage>> talents(
    String workspaceId,
    MarketplaceQuery query, {
    int page = 1,
  }) async => Right(
    empty
        ? const MarketplacePage(talents: [])
        : const MarketplacePage(talents: [_talent, _talent, _talent], total: 3),
  );

  @override
  Future<Either<Failure, MarketplaceProfile>> profile(
    String workspaceId,
    String talentId,
  ) async => Right(
    MarketplaceProfile(
      talent: _talent,
      summary:
          'Highly experienced Full Stack Developer with 8 years of proven '
          'expertise in crafting modern, high-performance web applications.',
      gender: 'male',
      noticePeriodDays: 14,
      willingToRelocate: true,
      industries: const ['FinTech', 'E-Commerce', 'SaaS', 'Healthcare'],
      skills: const ['AWS', 'Docker', 'Jira', 'Kubernetes', 'PostgreSQL'],
      tools: const ['AWS', 'Docker', 'Kubernetes', 'Git'],
      languages: const [
        TalentLanguage(name: 'Arabic', level: 'Native'),
        TalentLanguage(name: 'English', level: 'Fluent'),
      ],
      experiences: [
        TalentExperience(
          jobTitle: 'Senior Full Stack Developer',
          company: 'TechVision Solutions',
          startedAt: DateTime(2021),
          current: true,
          responsibilities:
              'Lead architect and engineer for the core FinTech '
              'microservices cluster.',
        ),
        TalentExperience(
          jobTitle: 'Junior Full Stack Developer',
          company: 'WebCraft Agency',
          startedAt: DateTime(2016, 6),
          endedAt: DateTime(2018, 2),
          responsibilities: 'Collaborated on multi-tenant client portfolios.',
        ),
      ],
      projects: const [
        TalentProject(
          name: 'FinanceHub Dashboard',
          description:
              'A modular real-time financial tracking interface enabling '
              'instant compliance checks and analytics visualizations.',
        ),
      ],
      expertOpinionAvailable: true,
    ),
  );

  @override
  Future<Either<Failure, void>> addToSquad(
    String workspaceId,
    String talentId,
  ) async => const Right(null);

  @override
  Future<Either<Failure, void>> removeFromSquad(
    String workspaceId,
    String talentId,
  ) async => const Right(null);

  // The preview opens the sample report instead of buying.
  static const _pending = Left<Failure, Never>(
    ServerFailure(message: 'service_pending'),
  );

  @override
  Future<Either<Failure, ExpertReport?>> expertOpinion(
    String workspaceId,
    String talentId,
  ) async => const Right(null);

  @override
  Future<Either<Failure, ExpertCheckout>> buyExpertOpinion(
    String workspaceId,
    String talentId,
  ) async => _pending;

  @override
  Future<Either<Failure, PaymentState>> payment(
    String workspaceId,
    String reference,
  ) async => _pending;
}
