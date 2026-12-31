import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/helpers/validators.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_dropdown.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/help_request_options.dart';
import '../../domain/repositories/help_requests_repository.dart';
import '../cubit/help_request_cubit.dart';
import '../widgets/help_phone.dart';
import '../widgets/help_request_parts.dart';

/// "Request Qader Assistance": the client tells Qader what they need and how
/// to reach them, and the request goes to the Qader team.
class HelpRequestView extends StatelessWidget {
  const HelpRequestView({
    super.key,
    required this.repository,
    required this.workspaceId,
    this.preview = false,
  });
  final HelpRequestsRepository repository;
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HelpRequestCubit(repository, workspaceId)..load(),
    child: ClientPage(
      drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
      child: Builder(
        builder: (context) => LocaleChangeListener(
          onChanged: context.read<HelpRequestCubit>().load,
          child: Column(
            children: [
              const SizedBox(height: 4),
              AppHomeHeader(workspaceId: workspaceId),
              Expanded(
                child: BlocConsumer<HelpRequestCubit, HelpRequestState>(
                  listenWhen: (before, now) =>
                      now.sent || now.sendFailure != null,
                  listener: _onSent,
                  buildWhen: (before, now) =>
                      before.options != now.options ||
                      before.failure != now.failure ||
                      before.sending != now.sending,
                  builder: (context, state) {
                    if (state.options case final options?) {
                      return _Form(
                        options: options,
                        sending: state.sending,
                        onCancel: () => _leave(context),
                      );
                    }
                    if (state.failure case final failure?) {
                      return HelpRequestFailure(
                        message: failure.message,
                        onRetry: context.read<HelpRequestCubit>().load,
                      );
                    }
                    return const HelpRequestSkeleton();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> _onSent(BuildContext context, HelpRequestState state) async {
    if (state.sendFailure case final failure?) {
      final message = failure.message;
      showAppToast(
        context,
        message == 'service_pending' || message.startsWith('help_request_')
            ? message.tr(context: context)
            : message,
        type: ToastType.error,
      );
      return;
    }
    await showHelpRequestSent(context);
    // The request is with Qader now.
    if (context.mounted) _leave(context);
  }

  /// Back to where the client came from; a link can open this page alone.
  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRouter.dashboardOf(workspaceId, preview: preview));
    }
  }
}

class _Form extends StatefulWidget {
  const _Form({
    required this.options,
    required this.sending,
    required this.onCancel,
  });
  final HelpRequestOptions options;
  final bool sending;
  final VoidCallback onCancel;
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _form = GlobalKey<FormState>();
  final _details = TextEditingController();
  late final _contact = TextEditingController(
    text: widget.options.contact == HelpContact.email
        ? widget.options.email
        : null,
  );
  HelpType? _type;
  late var _via = widget.options.contact;

  /// Errors show after the first try, then follow each change.
  var _validate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _details.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) {
      setState(() => _validate = AutovalidateMode.onUserInteraction);
      return;
    }
    final email = _via == HelpContact.email;
    final phone = email ? null : splitPhone(_contact.text);
    await context.read<HelpRequestCubit>().send(
      HelpRequestDraft(
        type: _type!.value,
        contact: _via,
        details: _type!.needsDetails ? _details.text : '',
        email: email ? _contact.text : '',
        phoneCode: phone?.$1 ?? '',
        phoneNumber: phone?.$2 ?? '',
      ),
    );
  }

  /// A WhatsApp number needs its country code, which the API takes apart.
  String? _whatsapp(String? value) {
    final text = value?.replaceAll(RegExp(r'[\s-]'), '');
    return Validators.phone(text) ??
        (splitPhone(text!) == null
            ? 'help_request_whatsapp_code'.tr(context: context)
            : null);
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => key.tr(context: context);
    final email = _via == HelpContact.email;
    return Form(
      key: _form,
      autovalidateMode: _validate,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 32),
            sliver: SliverList.list(
              children: [
                Text(
                  t('help_request_title'),
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t('help_request_hint'),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.neutral600,
                  ),
                ),
                const SizedBox(height: 16),
                HelpRequestLabel(t('help_request_type')),
                const SizedBox(height: 8),
                DefaultDropdown<HelpType>(
                  initialValue: _type,
                  items: widget.options.types,
                  compact: true,
                  textStyle: helpFieldText,
                  hintStyle: helpFieldHint,
                  contentPadding: helpFieldPadding,
                  icon: ClientField.chevron,
                  hint: t('help_request_type_hint'),
                  itemLabel: (type) => type.label,
                  onChanged: (type) => setState(() => _type = type),
                  validator: (type) =>
                      type == null ? t('field_required') : null,
                ),
                if (_type?.needsDetails ?? false) ...[
                  const SizedBox(height: 16),
                  HelpRequestLabel(t('help_request_details')),
                  const SizedBox(height: 8),
                  DefaultFormField(
                    compact: true,
                    controller: _details,
                    textStyle: helpFieldText,
                    hintStyle: helpFieldHint,
                    contentPadding: helpFieldPadding,
                    hint: t('help_request_details_hint'),
                    maxLines: 6,
                    inputFormatters: [LengthLimitingTextInputFormatter(2000)],
                    validator: Validators.required,
                  ),
                ],
                const SizedBox(height: 16),
                HelpRequestLabel(t('help_request_contact')),
                const SizedBox(height: 8),
                HelpContactChoice(
                  value: _via,
                  onChanged: (via) => setState(() {
                    _via = via;
                    _contact.text = via == HelpContact.email
                        ? widget.options.email
                        : '';
                  }),
                ),
                const SizedBox(height: 8),
                // Addresses and numbers read left to right in Arabic too.
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: DefaultFormField(
                    // A new field for the other way, with its own keyboard.
                    key: ValueKey(_via),
                    compact: true,
                    controller: _contact,
                    textStyle: helpFieldText,
                    hintStyle: helpFieldHint,
                    contentPadding: helpFieldPadding,
                    hint: t(
                      email
                          ? 'help_request_email_hint'
                          : 'help_request_whatsapp_hint',
                    ),
                    keyboardType: email
                        ? TextInputType.emailAddress
                        : TextInputType.phone,
                    validator: email ? Validators.email : _whatsapp,
                  ),
                ),
              ],
            ),
          ),
          // At the bottom of the page, or after the fields when they fill it.
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DefaultButton.compact(
                    height: 44,
                    text: t('help_request_submit'),
                    isLoading: widget.sending,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 16),
                  DefaultButton.compact(
                    height: 44,
                    isOutlined: true,
                    color: AppColors.neutral300,
                    textColor: QaderDesign.ink,
                    text: t('cancel'),
                    onPressed: widget.sending ? null : widget.onCancel,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t('help_request_note'),
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.5,
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
