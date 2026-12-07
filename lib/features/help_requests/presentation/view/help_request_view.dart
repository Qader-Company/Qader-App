import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/helpers/validators.dart';
import '../../../../core/widgets/app_home_header.dart';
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
import '../widgets/help_request_parts.dart';

/// "Request Qader Assistance". Built from Figma; only the preview route
/// opens it, and sending shows the success message without calling the API.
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
              const AppHomeHeader(),
              Expanded(
                child: BlocBuilder<HelpRequestCubit, HelpRequestState>(
                  builder: (context, state) {
                    if (state.options case final options?) {
                      return _Form(options: options);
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
}

class _Form extends StatefulWidget {
  const _Form({required this.options});
  final HelpRequestOptions options;
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _form = GlobalKey<FormState>();
  final _details = TextEditingController();
  final _contact = TextEditingController();
  HelpType? _type;
  var _via = HelpContact.email;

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
    await showHelpRequestSent(context);
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => key.tr(context: context);
    final email = _via == HelpContact.email;
    return Form(
      key: _form,
      autovalidateMode: _validate,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 16),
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
                    _contact.clear();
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
                    validator: email ? Validators.email : Validators.phone,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
            child: DefaultButton.compact(
              height: 44,
              text: t('help_request_submit'),
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}
