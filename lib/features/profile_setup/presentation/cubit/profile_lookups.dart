part of 'profile_setup_cubit.dart';

/// Loading the master-data lists (countries, cities, languages, skills…)
/// that the steps need, with stale responses ignored.
extension ProfileLookups on ProfileSetupCubit {
  /// Loads the lists the visible fields need. With [step] (1–3), only that
  /// step's lists: loading every step's lists at once sent about 14 requests
  /// together, and the server answered some of them with 500.
  Future<void> loadRelevantLookups({int? step}) async {
    final visible = <ProfileLookup>{
      if (showsField('gender')) ProfileLookup.genders,
      if (showsField('religion')) ProfileLookup.religions,
      if (showsField('nationality_country_id') ||
          showsField('residence_country_id') ||
          showsField('residence_city_id'))
        ProfileLookup.countries,
      if (showsField('languages')) ProfileLookup.languages,
      if (showsField('languages')) ProfileLookup.languageProficiencies,
      if (showsField('expected_salary') || showsField('current_salary'))
        ProfileLookup.currencies,
      if (showsField('job_title_id')) ProfileLookup.jobTitles,
      if (showsField('skill_ids')) ProfileLookup.skills,
      if (showsField('tool_ids')) ProfileLookup.tools,
      if (showsField('industry_ids')) ProfileLookup.industries,
      if (showsField('seniority_level')) ProfileLookup.seniorityLevels,
      if (showsField('work_types')) ProfileLookup.workTypes,
      if (showsField('work_modes')) ProfileLookup.workModes,
    };
    final required = step == null
        ? visible
        : visible.where((lookup) => _lookupStep[lookup] == step);
    await Future.wait(required.map((lookup) => loadLookup(lookup)));
    // Cities need the country's id, so they wait for the countries list.
    if ((step == null || step == 1) && showsField('residence_city_id')) {
      await loadLookup(ProfileLookup.cities);
    }
  }

  Future<void> loadLookup(ProfileLookup lookup, {bool retry = false}) async {
    if (_lookupsRepository == null || isClosed) return;
    if (!retry &&
        (lookupLoading.contains(lookup) || lookupOptions.containsKey(lookup))) {
      return;
    }
    final countryId = lookupId(ProfileLookup.countries, value('country'));
    if (lookup == ProfileLookup.cities && countryId == null) return;
    if (lookup.isFieldScoped && _field?.id == null) return;
    final request = (_lookupRequests[lookup] ?? 0) + 1;
    _lookupRequests[lookup] = request;
    _setLookups(
      loading: {...lookupLoading, lookup},
      failures: {...lookupFailures}..remove(lookup),
    );
    try {
      final result = await _lookupsRepository.load(
        lookup,
        countryId: countryId,
        professionalFieldId: lookup.isFieldScoped ? _field?.id : null,
      );
      if (isClosed || _lookupRequests[lookup] != request) return;
      result.fold(
        (failure) =>
            _setLookups(failures: {...lookupFailures, lookup: failure}),
        (items) => _setLookups(options: {...lookupOptions, lookup: items}),
      );
    } on Object {
      if (!isClosed && _lookupRequests[lookup] == request) {
        _setLookups(
          failures: {
            ...lookupFailures,
            lookup: const ServerFailure(message: 'profile_lookup_invalid'),
          },
        );
      }
    } finally {
      if (!isClosed && _lookupRequests[lookup] == request) {
        _setLookups(loading: {...lookupLoading}..remove(lookup));
      }
    }
  }

  Future<void> selectResidenceCountry(String? key) async {
    if (key == value('country')) return;
    if (key != null && lookupId(ProfileLookup.countries, key) == null) return;
    _setSelections({...selections, 'country': key}..remove('city'));
    _lookupRequests[ProfileLookup.cities] =
        (_lookupRequests[ProfileLookup.cities] ?? 0) + 1;
    _setLookups(
      options: {...lookupOptions}..remove(ProfileLookup.cities),
      failures: {...lookupFailures}..remove(ProfileLookup.cities),
      loading: {...lookupLoading}..remove(ProfileLookup.cities),
    );
    if (showsField('residence_city_id')) await loadLookup(ProfileLookup.cities);
  }
}

/// The form step (1 personal, 2 skills, 3 work preferences) that shows each
/// list.
const _lookupStep = {
  ProfileLookup.genders: 1,
  ProfileLookup.religions: 1,
  ProfileLookup.countries: 1,
  ProfileLookup.cities: 1,
  ProfileLookup.languages: 1,
  ProfileLookup.languageProficiencies: 1,
  ProfileLookup.jobTitles: 2,
  ProfileLookup.skills: 2,
  ProfileLookup.tools: 2,
  ProfileLookup.industries: 2,
  ProfileLookup.seniorityLevels: 2,
  ProfileLookup.currencies: 3,
  ProfileLookup.workTypes: 3,
  ProfileLookup.workModes: 3,
};
