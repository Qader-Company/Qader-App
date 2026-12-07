import '../../domain/entities/hiring_item.dart';
import '../../domain/entities/hiring_request.dart';

/// The cards of the "Hiring Requests" frame.
final previewRequests = HiringRequestList(
  workspaceName: 'Q3 Hiring Sprint',
  requests: [
    for (var i = 1; i <= 5; i++)
      HiringRequestSummary(
        id: 'HR-2024-00$i',
        code: 'HR-2024-00$i',
        statusLabel: 'Active',
        talents: 5,
        progress: .5,
        createdAt: DateTime(2025, 1, 4),
      ),
  ],
);

/// The request page frame. A talent's id is the [HiringItemStatus] whose
/// sample page "View Details" opens.
HiringRequest previewRequest(String id) => HiringRequest(
  id: id,
  code: id,
  statusLabel: 'Active',
  workspaceName: 'Q3 Hiring Sprint',
  managed: 3,
  oneTime: 2,
  createdAt: DateTime(2025, 1, 4),
  items: [
    _item(
      HiringItemStatus.accepted,
      'Senior Full Stack Developer',
      HiringRequestStage.completed,
    ),
    _item(
      HiringItemStatus.interviewCompleted,
      'Mid-level QA',
      HiringRequestStage.readyForContract,
    ),
    _item(
      HiringItemStatus.interviewScheduled,
      'Lead Product Designer',
      HiringRequestStage.interviewScheduling,
      contractType: 'One-Time Placement',
    ),
    _item(
      HiringItemStatus.awaitingResponse,
      'DevOps Engineer',
      HiringRequestStage.waitingForResponse,
    ),
    _item(
      HiringItemStatus.cancelled,
      'Backend Developer',
      HiringRequestStage.cancelled,
    ),
  ],
);

HiringRequestItem _item(
  HiringItemStatus status,
  String jobTitle,
  HiringRequestStage stage, {
  String contractType = 'Managed Contract',
}) => HiringRequestItem(
  id: status.name,
  talentCode: 'QDR-9102',
  jobTitle: jobTitle,
  stage: stage,
  salary: 6500,
  currency: r'$',
  contractType: contractType,
  interviewRequired: true,
  updatedAt: DateTime(2025, 1, 10),
);
