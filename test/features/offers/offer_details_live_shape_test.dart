import 'package:flutter_test/flutter_test.dart';
import 'package:qader/features/offers/domain/entities/hiring_offer_details.dart';

/// `GET /talent/hiring-offers/21` from the test server (2026-12-21), trimmed
/// to the fields the app reads. `status`, `offer.status` and
/// `offer.start_date` are parameters so the same shape covers an accepted
/// item.
Map<String, dynamic> _item({
  String status = 'cancelled',
  String offerStatus = 'expired',
  String? startDate,
  Object? startTime = '09:00:00',
}) {
  Map<String, dynamic> offer(int id, String by, String salary, String state) =>
      {
        'id': id,
        'proposed_by': by,
        'salary_amount': salary,
        'currency': {
          'id': 1,
          'code': 'EGP',
          'symbol': 'E£',
          'name': 'الجنيه المصري',
        },
        'work_type': 'full_time',
        'work_mode': 'hybrid',
        'work_start_day': 'sunday',
        'work_end_day': 'thursday',
        'work_start_time': startTime,
        'work_end_time': '17:00:00',
        'hybrid_work_days': ['thursday'],
        'work_hours': '8',
        'notice_period_days': 30,
        'work_location': 'Cairo, Egypt',
        'status': state,
        'status_label': 'منتهي',
        'sent_at': id == 38
            ? '2026-12-06T14:07:21.000000Z'
            : '2026-12-03T12:45:42.000000Z',
        'start_date': id == 38 ? startDate : null,
        'is_overdue': false,
      };
  return {
    'id': 21,
    'reference': 'RI-2026-BPGANT3M',
    'status': status,
    'status_label': 'ملغى',
    'contract_type': 'managed',
    'interview_required': true,
    'company': {
      'id': 2,
      'name': 'Qader Technology 2',
      'logo_url': null,
      'industries': [
        {'id': 1, 'name': 'التكنولوجيا والبرمجيات'},
      ],
      'location': 'القاهرة, مصر',
      'website_url': 'https://qader.example.com',
    },
    'talent': {
      'id': 1,
      'talent_code': 'QDR-I29ZFD0M',
      'job_title': {'id': 2, 'name': 'Frontend Developer'},
    },
    'offer': offer(38, 'client', '25000.0000', offerStatus),
    'offers': [
      offer(38, 'client', '25000.0000', offerStatus),
      offer(37, 'talent', '27000.0000', 'countered'),
    ],
    'available_actions': ['view'],
  };
}

void main() {
  test('reads the company industries, location and website', () {
    final company = HiringOfferDetails.fromJson(_item())!.company;
    expect(company.name, 'Qader Technology 2');
    expect(company.industry, 'التكنولوجيا والبرمجيات');
    expect(company.location, 'القاهرة, مصر');
    expect(company.website, 'https://qader.example.com');
  });

  test('reads work_start_time and work_end_time on every version', () {
    final terms = HiringOfferDetails.fromJson(_item())!.terms;
    for (final version in terms) {
      expect(version.workStart, const Duration(hours: 9));
      expect(version.workEnd, const Duration(hours: 17));
    }
  });

  test('a bad work time is ignored, not a crash', () {
    final terms = HiringOfferDetails.fromJson(_item(startTime: '25:99'))!.terms;
    expect(terms.first.workStart, isNull);
    expect(terms.first.workEnd, const Duration(hours: 17));
  });

  test('no contract before the item is accepted', () {
    final details = HiringOfferDetails.fromJson(_item())!;
    expect(details.startDate, isNull);
    expect(details.contract, isNull);
  });

  test('an accepted item builds the contract with its start date', () {
    final details = HiringOfferDetails.fromJson(
      _item(
        status: 'accepted',
        offerStatus: 'accepted',
        startDate: '2027-01-03',
      ),
    )!;
    final contract = details.contract!;
    expect(contract.salary, 25000);
    expect(contract.startDate, DateTime(2027, 1, 3));
    expect(contract.workStart, const Duration(hours: 9));
    expect(contract.workEnd, const Duration(hours: 17));
    expect(contract.waitingToStart, isFalse);
  });

  test('an accepted item without start_date hides the start date', () {
    final details = HiringOfferDetails.fromJson(
      _item(status: 'accepted', offerStatus: 'accepted'),
    )!;
    expect(details.contract!.startDate, isNull);
  });
}
