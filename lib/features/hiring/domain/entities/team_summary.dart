import 'hiring_team.dart';

/// The "Team Summary" of Build Your Team, from the offers being made.
class TeamSummary {
  const TeamSummary({
    this.talents = 0,
    this.managed = 0,
    this.oneTime = 0,
    this.interviews = 0,
    this.managedSalaries = 0,
    this.managementFee = 0,
    this.oneTimeSalaries = 0,
    this.hiringFee = 0,
  });

  /// Talents without a contract type count in [talents] only; salaries not
  /// typed yet count as zero. Each talent adds their contract's fixed fee.
  factory TeamSummary.of(HiringTeam team, List<HiringTerms> terms) {
    var managed = 0, oneTime = 0, interviews = 0;
    num managedSalaries = 0, managementFee = 0;
    num oneTimeSalaries = 0, hiringFee = 0;
    for (final offer in terms) {
      if (offer.interview) interviews++;
      final type = team.contractType(offer.contractType);
      if (type == null) continue;
      final salary = offer.monthlyOffer ?? 0;
      if (type.managed) {
        managed++;
        managedSalaries += salary;
        managementFee += type.fee ?? 0;
      } else {
        oneTime++;
        oneTimeSalaries += salary;
        hiringFee += type.fee ?? 0;
      }
    }
    return TeamSummary(
      talents: terms.length,
      managed: managed,
      oneTime: oneTime,
      interviews: interviews,
      managedSalaries: managedSalaries,
      managementFee: managementFee,
      oneTimeSalaries: oneTimeSalaries,
      hiringFee: hiringFee,
    );
  }

  final int talents;
  final int managed;
  final int oneTime;
  final int interviews;
  final num managedSalaries;
  final num managementFee;
  final num oneTimeSalaries;
  final num hiringFee;

  num get managedTotal => managedSalaries + managementFee;
}
