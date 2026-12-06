import '../../domain/entities/hiring_item.dart';
import '../../domain/entities/hiring_team.dart';
import '../../domain/entities/payment_review.dart';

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
      noticePeriod: '1 week',
      terms: _managed,
    ),
    HiringCandidate(
      talentId: '9103',
      code: 'QDR-9103',
      seniority: 'Senior',
      jobTitle: 'Backend Developer',
      yearsOfExperience: 6,
      salaryMinimum: 6000,
      salaryMaximum: 7500,
      noticePeriod: '2 weeks',
      terms: HiringTerms(
        contractType: 'managed',
        workMode: 'remote',
        workType: 'full_time',
        firstDay: 'sunday',
        lastDay: 'thursday',
        hours: '8',
        monthlyOffer: 7000,
      ),
    ),
    HiringCandidate(
      talentId: '9104',
      code: 'QDR-9104',
      seniority: 'Mid-Level',
      jobTitle: 'UI/UX Designer',
      yearsOfExperience: 4,
      salaryMinimum: 3500,
      salaryMaximum: 4500,
      noticePeriod: '1 month',
      terms: HiringTerms(
        contractType: 'one_time',
        workMode: 'hybrid',
        workType: 'full_time',
        firstDay: 'sunday',
        lastDay: 'thursday',
        hours: '8',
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
      feeRate: .2,
    ),
    ContractTypeOption(
      value: 'one_time',
      label: 'One-Time Placement',
      managed: false,
      feeRate: .6,
    ),
  ],
  workModes: [
    HiringOption(value: 'remote', label: 'Remote'),
    HiringOption(value: 'onsite', label: 'On Site'),
    HiringOption(value: 'hybrid', label: 'Hybrid'),
  ],
  workTypes: [
    HiringOption(value: 'full_time', label: 'Full time'),
    HiringOption(value: 'part_time', label: 'Part time'),
  ],
  weekdays: [
    HiringOption(value: 'saturday', label: 'Sat'),
    HiringOption(value: 'sunday', label: 'Sun'),
    HiringOption(value: 'monday', label: 'Mon'),
    HiringOption(value: 'tuesday', label: 'Tue'),
    HiringOption(value: 'wednesday', label: 'Wed'),
    HiringOption(value: 'thursday', label: 'Thu'),
    HiringOption(value: 'friday', label: 'Fri'),
  ],
  currencies: [
    HiringOption(value: r'$', label: 'USD'),
    HiringOption(value: 'E£', label: 'EGP'),
  ],
);

const _managed = HiringTerms(
  contractType: 'managed',
  workMode: 'remote',
  workType: 'full_time',
  firstDay: 'sunday',
  lastDay: 'thursday',
  hours: '8',
  monthlyOffer: 6500,
);

const _item = PaymentItem(
  title: 'Senior Full Stack Developer',
  talentCode: 'QDR-9102',
  contractType: 'Managed Contract',
  salary: 6500,
);

/// "Review and confirm payment": fees not set yet.
const previewPayment = PaymentReview(
  requestCode: 'HR-2024-001',
  requestName: 'Q3 Hiring Sprint',
  currency: r'$',
  items: [_item, _item, _item],
  amountToTransfer: 3600,
  bank: BankDetails(
    method: 'Bank Transfer',
    currencyCode: 'USD',
    iban: 'JO94 ARAB 1234 0000 0018 2456 7890 01',
    accountName: 'Qader Technologies LLC',
    accountNumber: '0182-456789-001',
  ),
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
    interview: switch (status) {
      HiringItemStatus.interviewScheduled ||
      HiringItemStatus.interviewCancelledByTalent ||
      HiringItemStatus.interviewCompleted => interview,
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
