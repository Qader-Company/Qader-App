part of '../application_status_view.dart';

// Rejected / blacklisted sections.

extension _RejectionSection on _ApplicationStatusViewState {
  /// Backend says the reapplication period is over (`can_reapply`).
  bool get _canReapply => live && app!.canReapply;

  bool get _blacklisted => live && app!.isBlacklisted;

  List<Widget> _rejection() => _blacklisted
      ? [
          _card([
            _heading('status_we_appreciate_your_effort'.tr(context: context)),
            Text(
              'status_unfortunately_your_application_wasn_t_successful_and'.tr(
                context: context,
              ),
              style: const TextStyle(fontSize: 14, height: 20 / 14),
            ),
          ]),
        ]
      : _rejectionOptions();

  List<Widget> _rejectionOptions() => [
    _card([
      _heading('status_we_appreciate_your_effort'.tr(context: context)),
      Text(
        'status_unfortunately_your_application_wasn_t_successful_this'.tr(
          context: context,
        ),
        style: const TextStyle(fontSize: 14, height: 20 / 14),
      ),
      Text(
        _canReapply
            ? 'status_the_reapplication_period_has_ended_you_can'.tr(
                context: context,
              )
            : 'status_we_encourage_you_to_continue_developing_your'.tr(
                context: context,
              ),
        style: const TextStyle(fontSize: 14, height: 20 / 14),
      ),
      if (!_canReapply && deadline != null && deadline!.isAfter(DateTime.now()))
        ProfileReevaluationCountdown(deadline: deadline!),
      DefaultButton.compact(
        text: 'status_update_profile'.tr(context: context),
        isOutlined: true,
        color: _grey,
        textColor: _body,
        onPressed: () => context.push('/talent-profile?status=rejected'),
      ),
      if (_canReapply)
        DefaultButton.compact(
          text: 'status_apply_again'.tr(context: context),
          onPressed: () => context.push(AppRouter.profileSetup),
        )
      else
        _disabledButton('status_apply_again'.tr(context: context)),
    ]),
  ];
}
