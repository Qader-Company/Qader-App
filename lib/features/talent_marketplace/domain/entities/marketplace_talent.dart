String _text(Object? value) => value is String ? value.trim() : '';

String _named(Object? json, [String key = 'name']) =>
    json is Map ? _text(json[key]) : '';

List<String> _names(Object? json, [String key = 'name']) => json is List
    ? json.map((item) => _named(item, key)).where((v) => v.isNotEmpty).toList()
    : const [];

/// The API sends some numbers as text ("5").
int? _int(Object? value) => switch (value) {
  final num n => n.toInt(),
  final String s => num.tryParse(s)?.toInt(),
  _ => null,
};

/// The salary range a talent shows before any offer.
class IndicativeSalary {
  const IndicativeSalary({
    required this.minimum,
    required this.maximum,
    required this.currency,
  });

  static IndicativeSalary? fromJson(Object? json) {
    if (json is! Map) return null;
    final minimum = _int(json['minimum']);
    final maximum = _int(json['maximum']);
    if (minimum == null && maximum == null) return null;
    final symbol = _named(json['currency'], 'symbol');
    return IndicativeSalary(
      minimum: minimum,
      maximum: maximum,
      currency: symbol.isEmpty ? _named(json['currency'], 'code') : symbol,
    );
  }

  final int? minimum;
  final int? maximum;
  final String currency;
}

/// A talent as the marketplace shows them: no name, only a code.
class MarketplaceTalent {
  const MarketplaceTalent({
    required this.id,
    required this.code,
    this.imageUrl,
    this.jobTitle = '',
    this.professionalField = '',
    this.seniority = '',
    this.yearsOfExperience,
    this.city = '',
    this.country = '',
    this.workTypes = const [],
    this.workModes = const [],
    this.salary,
    this.topSkills = const [],
    this.actions = const {},
  });

  /// Null when the item has no usable id.
  static MarketplaceTalent? fromJson(Object? json) {
    if (json is! Map || json['id'] is! int) return null;
    final location = json['location'];
    final actions = json['available_actions'];
    final image = _text(json['image']);
    return MarketplaceTalent(
      id: '${json['id']}',
      code: _text(json['talent_code']),
      imageUrl: image.isEmpty ? null : image,
      jobTitle: _named(json['job_title']),
      professionalField: _named(json['professional_field']),
      seniority: _named(json['seniority_level'], 'label'),
      yearsOfExperience: _int(json['years_of_experience']),
      city: location is Map ? _named(location['city']) : '',
      country: location is Map ? _named(location['country']) : '',
      workTypes: _names(json['work_types'], 'label'),
      workModes: _names(json['work_modes'], 'label'),
      salary: IndicativeSalary.fromJson(json['indicative_salary']),
      topSkills: _names(json['top_skills']),
      actions: actions is List ? actions.whereType<String>().toSet() : const {},
    );
  }

  final String id;
  final String code;
  final String? imageUrl;
  final String jobTitle;
  final String professionalField;
  final String seniority;
  final int? yearsOfExperience;
  final String city;
  final String country;
  final List<String> workTypes;
  final List<String> workModes;
  final IndicativeSalary? salary;
  final List<String> topSkills;

  /// What the backend allows (`available_actions`).
  final Set<String> actions;

  bool get canView => actions.contains('view_profile');
  bool get canAdd => actions.contains('add_to_squad');
  bool get canRemove => actions.contains('remove_from_squad');

  String get location =>
      [city, country].where((part) => part.isNotEmpty).join(', ');
}

/// One page of the list.
class MarketplacePage {
  const MarketplacePage({
    required this.talents,
    this.page = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  /// Null when [json] is not a page.
  static MarketplacePage? fromJson(Object? json) {
    if (json is! Map || json['data'] is! List) return null;
    final meta = json['meta'];
    int number(String key, int fallback) =>
        meta is Map ? _int(meta[key]) ?? fallback : fallback;
    final talents = (json['data'] as List)
        .map(MarketplaceTalent.fromJson)
        .whereType<MarketplaceTalent>()
        .toList();
    return MarketplacePage(
      talents: talents,
      page: number('current_page', 1),
      lastPage: number('last_page', 1),
      total: number('total', talents.length),
    );
  }

  final List<MarketplaceTalent> talents;
  final int page;
  final int lastPage;
  final int total;
}

class TalentExperience {
  const TalentExperience({
    required this.jobTitle,
    this.company = '',
    this.startedAt,
    this.endedAt,
    this.current = false,
    this.responsibilities = '',
  });

  static TalentExperience? fromJson(Object? json) {
    if (json is! Map) return null;
    final title = _text(json['job_title']);
    final company = _text(json['company_name']);
    if (title.isEmpty && company.isEmpty) return null;
    return TalentExperience(
      jobTitle: title,
      company: company,
      startedAt: DateTime.tryParse(_text(json['started_at'])),
      endedAt: DateTime.tryParse(_text(json['ended_at'])),
      current: json['currently_working'] == true,
      responsibilities: _text(json['responsibilities']),
    );
  }

  final String jobTitle;
  final String company;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final bool current;
  final String responsibilities;
}

class TalentProject {
  const TalentProject({
    required this.name,
    this.description = '',
    this.url = '',
  });

  static TalentProject? fromJson(Object? json) {
    final name = _named(json);
    if (json is! Map || name.isEmpty) return null;
    return TalentProject(
      name: name,
      description: _text(json['description']),
      url: _text(json['url']),
    );
  }

  final String name;
  final String description;
  final String url;
}

class TalentLanguage {
  const TalentLanguage({required this.name, this.level = ''});

  static TalentLanguage? fromJson(Object? json) {
    final name = _named(json);
    if (json is! Map || name.isEmpty) return null;
    return TalentLanguage(
      name: name,
      level: _named(json['proficiency_level'], 'label'),
    );
  }

  final String name;
  final String level;
}

/// `GET …/talent-marketplace/{talent_id}`.
class MarketplaceProfile {
  const MarketplaceProfile({
    required this.talent,
    this.summary = '',
    this.gender = '',
    this.noticePeriodDays,
    this.willingToRelocate,
    this.industries = const [],
    this.skills = const [],
    this.tools = const [],
    this.languages = const [],
    this.experiences = const [],
    this.projects = const [],
    this.expertOpinionAvailable = false,
  });

  static MarketplaceProfile? fromJson(Object? json) {
    final talent = MarketplaceTalent.fromJson(json);
    if (talent == null || json is! Map) return null;
    List<T> list<T extends Object>(String key, T? Function(Object?) parse) {
      final value = json[key];
      return value is List
          ? value.map(parse).whereType<T>().toList()
          : const [];
    }

    final relocate = json['willing_to_relocate'];
    return MarketplaceProfile(
      talent: talent,
      summary: _text(json['professional_summary']),
      gender: _text(json['gender']),
      noticePeriodDays: _int(json['notice_period_days']),
      willingToRelocate: relocate is bool ? relocate : null,
      industries: _names(json['industry_experience']),
      skills: _names(json['skills']),
      tools: _names(json['tools']),
      languages: list('languages', TalentLanguage.fromJson),
      experiences: list('work_experience', TalentExperience.fromJson),
      projects: list('projects', TalentProject.fromJson),
      expertOpinionAvailable: json['expert_opinion_is_available'] == true,
    );
  }

  final MarketplaceTalent talent;
  final String summary;

  /// The API's code ("male"); other codes are not shown.
  final String gender;
  final int? noticePeriodDays;
  final bool? willingToRelocate;
  final List<String> industries;
  final List<String> skills;
  final List<String> tools;
  final List<TalentLanguage> languages;
  final List<TalentExperience> experiences;
  final List<TalentProject> projects;

  /// The expert opinion can be bought or read for this talent.
  final bool expertOpinionAvailable;
}
