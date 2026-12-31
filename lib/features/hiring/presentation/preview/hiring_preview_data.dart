import '../../domain/entities/hiring_follow_up.dart';
import '../../domain/entities/hiring_item.dart';
import '../../domain/entities/hiring_team.dart';

/// The squad of the "Build Your Team" frame: two managed talents with an
/// interview and one placement without.
const previewTeam = HiringTeam(
  candidates: [
    HiringCandidate(
      talentId: '9102',
      code: 'QDR-9102',
      seniority: 'Senior',
      jobTitle: 'Full Stack Developer',
      yearsOfExperience: 7,
      salaryMinimum: 5500,
      salaryMaximum: 7000,
      salaryCurrency: r'$',
      salaryCurrencyName: 'USD (United States Dollars)',
      noticePeriod: '1 week',
      terms: HiringTerms(contractType: 'managed', monthlyOffer: 6500),
    ),
    HiringCandidate(
      talentId: '9103',
      code: 'QDR-9103',
      seniority: 'Senior',
      jobTitle: 'Backend Developer',
      yearsOfExperience: 6,
      salaryMinimum: 6000,
      salaryMaximum: 7500,
      salaryCurrency: r'$',
      salaryCurrencyName: 'USD (United States Dollars)',
      noticePeriod: '2 weeks',
      terms: HiringTerms(contractType: 'managed', monthlyOffer: 7000),
    ),
    HiringCandidate(
      talentId: '9104',
      code: 'QDR-9104',
      seniority: 'Mid-Level',
      jobTitle: 'UI/UX Designer',
      yearsOfExperience: 4,
      salaryMinimum: 3500,
      salaryMaximum: 4500,
      salaryCurrency: r'$',
      salaryCurrencyName: 'USD (United States Dollars)',
      noticePeriod: '1 month',
      terms: HiringTerms(
        contractType: 'one_time',
        monthlyOffer: 4200,
        interview: false,
      ),
    ),
  ],
  contractTypes: [
    ContractTypeOption(
      value: 'managed',
      label: 'Managed',
      managed: true,
      fee: 1350,
      feeCurrency: r'$',
      defaults: _defaults,
    ),
    ContractTypeOption(
      value: 'one_time',
      label: 'One-Time Placement',
      managed: false,
      fee: 2520,
      feeCurrency: r'$',
      defaults: _defaults,
    ),
  ],
);

const _defaults = ContractDefaults(
  workMode: 'remote',
  workType: 'full_time',
  startDay: 'sunday',
  endDay: 'thursday',
  startTime: '09:00:00',
  endTime: '17:00:00',
  hours: 8,
);

/// The talent of the hiring frames, at [status].
HiringItem previewItem(HiringItemStatus status) {
  final interview = HiringInterview(
    startsAt: DateTime(2025, 6, 23, 14),
    endsAt: DateTime(2025, 6, 23, 15),
    timeZone: 'GMT+3',
    meetingType: 'Online Video Call',
    meetingLink: 'https://meet.example.com/qdr-9102',
    cancelReason: 'Scheduling conflict with another commitment',
    cancelledBy: HiringParty.talent,
  );
  return HiringItem(
    id: status.name,
    talentId: '9102',
    talentCode: 'QDR-9102',
    seniority: 'Senior',
    jobTitle: 'Full Stack Developer',
    initials: 'AM',
    experience: '8 years',
    gender: 'Male',
    noticePeriod: '2 weeks',
    relocate: 'Yes',
    workType: 'Full Time',
    workMode: 'Hybrid',
    location: 'Amman, Jordan',
    salaryRange: r'$6,500 – $8,500 /mo',
    contractType: 'Managed Contract',
    interviewRequired: true,
    status: status,
    offer: HiringOffer(
      salary: 6500,
      currency: r'$',
      workMode: 'Remote',
      noticePeriod: '15 days',
      sentAt: DateTime(2025, 1, 10, 14, 30),
      workingDays: 'Sunday – Thursday',
      workingHours: '9:00 AM – 6:00 PM',
    ),
    closedAt: DateTime(2025, 6, 15),
    rejectionReason: status == HiringItemStatus.clientRejected
        ? 'Looking for more backend experience'
        : '',
    interview: switch (status) {
      HiringItemStatus.interviewScheduled ||
      HiringItemStatus.interviewCancelled ||
      HiringItemStatus.interviewCompleted ||
      HiringItemStatus.clientRejected => interview,
      _ => null,
    },
    cancellation: status == HiringItemStatus.cancelled
        ? HiringCancellation(
            by: 'Mostafa Ali',
            at: DateTime(2025, 6, 12),
            reason: 'Position filled internally (Budget realignment)',
          )
        : null,
    contact: status == HiringItemStatus.accepted
        ? const HiringContact(
            fullName: 'Ahmed Mahmoud',
            email: 'ahmed.mahmoud@email.com',
            phone: '+962 79 123 4567',
            location: 'Jordan, Amman',
            linkedIn: 'linkedin.com/in/ahmed-mahmoud',
          )
        : null,
    contract: status == HiringItemStatus.accepted
        ? HiringContract(
            statusLabel: 'Waiting to Start',
            salary: 8500,
            currency: r'$',
            workMode: 'Hybrid',
            workType: 'On Site',
            workingDays: 'Sunday – Thursday',
            workingHours: '9:00 AM – 6:00 PM',
            startDate: DateTime(2026, 9, 25),
          )
        : null,
  );
}

/// Replacements suggested for the rejected sample talent.
const previewSuggestions = [
  ReplacementSuggestion(
    talentId: '2847',
    code: 'QDR-2847',
    jobTitle: 'Senior Full Stack Developer',
    noticeDays: 15,
    salaryMin: 4500,
    salaryMax: 6000,
    currency: r'$',
  ),
  ReplacementSuggestion(
    talentId: '3120',
    code: 'QDR-3120',
    jobTitle: 'Full Stack Developer',
    noticeDays: 30,
    salaryMin: 4000,
    salaryMax: 5500,
    currency: r'$',
  ),
];
