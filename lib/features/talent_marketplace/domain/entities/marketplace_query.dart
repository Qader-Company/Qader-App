/// A choice of a marketplace filter; [value] is what the API takes.
class MarketplaceOption {
  const MarketplaceOption({
    required this.value,
    required this.label,
    this.parent,
  });

  /// `{value, label}` (codes) or `{id, name}` (records); currencies show
  /// their code. Null when neither is usable.
  static MarketplaceOption? fromJson(Object? json) {
    if (json is! Map) return null;
    final value = json['value'] ?? json['id'];
    final label = json['label'] ?? json['name'];
    if (value is! String && value is! int) return null;
    if (label is! String || label.isEmpty) return null;
    final parent = json['country_id'];
    return MarketplaceOption(
      value: '$value',
      label: json['symbol'] != null && json['code'] is String
          ? json['code'] as String
          : label,
      parent: parent == null ? null : '$parent',
    );
  }

  final String value;
  final String label;

  /// The country of a city.
  final String? parent;
}

/// Every choice of the filters (`GET …/talent-marketplace/filters`), by the
/// key the API lists it under.
class MarketplaceFilters {
  const MarketplaceFilters(this._options);

  factory MarketplaceFilters.fromJson(Map<String, dynamic> json) =>
      MarketplaceFilters({
        for (final MapEntry(:key, :value) in json.entries)
          if (value is List)
            key: value
                .map(MarketplaceOption.fromJson)
                .whereType<MarketplaceOption>()
                .toList(),
      });

  final Map<String, List<MarketplaceOption>> _options;

  List<MarketplaceOption> operator [](String key) => _options[key] ?? const [];
}

/// What the list is searched, filtered and sorted by, under the API's own
/// parameter names.
class MarketplaceQuery {
  const MarketplaceQuery({
    this.search = '',
    this.single = const {},
    this.multi = const {},
  });

  final String search;

  /// One value each, e.g. `country_id`, `salary_min`, `sort`.
  final Map<String, String> single;

  /// Several values each, e.g. `skill_ids`, `work_modes`.
  final Map<String, Set<String>> multi;

  bool get isFiltered => single.isNotEmpty || multi.isNotEmpty;

  MarketplaceQuery withSearch(String value) =>
      MarketplaceQuery(search: value.trim(), single: single, multi: multi);

  /// Sets [key], or clears it with null or an empty value.
  MarketplaceQuery withValue(String key, String? value) {
    final next = {...single}..remove(key);
    if (value != null && value.trim().isNotEmpty) next[key] = value.trim();
    return MarketplaceQuery(search: search, single: next, multi: multi);
  }

  MarketplaceQuery toggled(String key, String value) {
    final values = {...?multi[key]};
    if (!values.remove(value)) values.add(value);
    final next = {...multi}..remove(key);
    if (values.isNotEmpty) next[key] = values;
    return MarketplaceQuery(search: search, single: single, multi: next);
  }

  /// Filtering or sorting by salary needs a currency (the API refuses it
  /// otherwise).
  bool get needsCurrency =>
      !single.containsKey('currency_id') &&
      (single.containsKey('salary_min') ||
          single.containsKey('salary_max') ||
          (single['sort']?.startsWith('salary_') ?? false));

  /// A language and its level go together.
  bool get needsLanguagePair =>
      single.containsKey('language_id') !=
      single.containsKey('language_proficiency_level');

  /// The list parameters; arrays use Laravel's `key[]`.
  Map<String, dynamic> toParameters({required int page}) => {
    'page': page,
    if (search.isNotEmpty) 'search': search,
    ...single,
    for (final MapEntry(:key, :value) in multi.entries)
      '$key[]': value.toList(),
  };
}
