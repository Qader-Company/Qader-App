import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/helpers/validators.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/workspace_draft.dart';
import '../../domain/entities/workspace_lookup.dart';
import '../../domain/repositories/workspaces_repository.dart';
import '../cubit/create_workspace_cubit.dart';
import '../widgets/workspace_failure.dart';
import '../widgets/workspace_form_fields.dart';
import '../widgets/workspace_form_skeleton.dart';
import '../widgets/workspace_form_widgets.dart';
import '../widgets/workspace_page.dart';
import '../widgets/workspace_social_links.dart';
import 'workspaces_view.dart';

/// "Create Your Workspace": one form, then back to the reloaded list.
class CreateWorkspaceView extends StatelessWidget {
  const CreateWorkspaceView({
    super.key,
    required this.repository,
    this.preview = false,
  });
  final WorkspacesRepository repository;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CreateWorkspaceCubit(repository)..loadLookups(),
    child: WorkspacePage(child: _CreateWorkspaceForm(preview: preview)),
  );
}

class _CreateWorkspaceForm extends StatefulWidget {
  const _CreateWorkspaceForm({required this.preview});
  final bool preview;
  @override
  State<_CreateWorkspaceForm> createState() => _CreateWorkspaceFormState();
}

class _CreateWorkspaceFormState extends State<_CreateWorkspaceForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _crNumber = TextEditingController();
  final _website = TextEditingController();
  final _links = [SocialLinkInput()];
  WorkspaceFile? _logo;
  WorkspaceFile? _taxCard;
  WorkspaceLookup? _industry;
  WorkspaceLookup? _professionalField;
  WorkspaceLookup? _country;
  WorkspaceLookup? _city;
  String? _sizeBand;
  bool _isCompany = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _crNumber.dispose();
    _website.dispose();
    for (final link in _links) {
      link.dispose();
    }
    super.dispose();
  }

  void _submit(CreateWorkspaceCubit cubit) {
    FocusScope.of(context).unfocus();
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      // The form is longer than the screen: show the first problem.
      final first = invalid.reduce((a, b) => _top(a) <= _top(b) ? a : b);
      Scrollable.ensureVisible(
        first.context,
        duration: const Duration(milliseconds: 200),
        alignment: 0.2,
      );
      return;
    }
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    cubit.submit(
      WorkspaceDraft(
        name: _name.text.trim(),
        industryIds: [_industry!.id],
        professionalFieldIds: [_professionalField!.id],
        description: _description.text.trim(),
        isCompany: _isCompany,
        crNumber: _isCompany ? text(_crNumber) : null,
        taxCard: _isCompany ? _taxCard : null,
        countryId: _country!.id,
        cityId: _city?.id,
        sizeBand: _sizeBand!,
        websiteUrl: text(_website),
        logo: _logo,
        socialLinks: [
          for (final link in _links)
            if (link.url.text.trim().isNotEmpty)
              WorkspaceSocialLink(
                platform: link.platform,
                url: link.url.text.trim(),
              ),
        ],
      ),
    );
  }

  double _top(FormFieldState<Object?> field) =>
      (field.context.findRenderObject()! as RenderBox)
          .localToGlobal(Offset.zero)
          .dy;

  void _onState(BuildContext context, CreateWorkspaceState state) {
    if (state.created) {
      // A preview creates nothing, so it does not claim it did.
      if (!widget.preview) {
        showAppToast(
          context,
          'workspace_created'.tr(context: context),
          type: ToastType.success,
        );
      }
      // `true` tells the list under this screen to load again.
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go(withPreview(AppRouter.workspaces, widget.preview));
      }
    } else if (state.failure case final failure? when state.options != null) {
      showAppToast(
        context,
        failure.message.startsWith('workspace_')
            ? failure.message.tr(context: context)
            : failure.message,
        type: ToastType.error,
      );
    }
  }

  String? _url(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    return uri != null &&
            const ['http', 'https'].contains(uri.scheme) &&
            uri.host.contains('.')
        ? null
        : 'workspace_invalid_url'.tr(context: context);
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<CreateWorkspaceCubit, CreateWorkspaceState>(
    listenWhen: (a, b) =>
        a.created != b.created || (b.failure != null && a.failure != b.failure),
    listener: _onState,
    builder: (context, state) {
      if (state.loadingLookups) {
        return const SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: WorkspaceFormSkeleton(),
        );
      }
      final cubit = context.read<CreateWorkspaceCubit>();
      final options = state.options;
      if (options == null) {
        return WorkspaceFailure(
          message: state.failure?.message ?? 'workspace_invalid_response',
          onRetry: cubit.loadLookups,
        );
      }
      final enabled = !state.submitting;
      return Form(
        key: _form,
        // Not a lazy list: every field must stay built to be validated.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: QaderLogo()),
              const SizedBox(height: 24),
              Text(
                'workspace_create_title'.tr(context: context),
                style: const TextStyle(
                  fontSize: 18,
                  height: 28 / 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'workspace_create_hint'.tr(context: context),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: QaderDesign.muted,
                ),
              ),
              const SizedBox(height: 16),
              const WorkspaceFormSection('workspace_identity', strong: true),
              const SizedBox(height: 16),
              WorkspaceUploadField(
                labelKey: 'workspace_logo',
                enabled: enabled,
                onChanged: (file) => _logo = file,
              ),
              const SizedBox(height: 12),
              DefaultFormField(
                compact: true,
                textStyle: WorkspaceField.text,
                hintStyle: WorkspaceField.hint,
                contentPadding: WorkspaceField.padding,
                enabled: enabled,
                controller: _name,
                requiredIndicator: true,
                label: 'workspace_name'.tr(context: context),
                hint: 'workspace_name_hint'.tr(context: context),
                inputFormatters: [LengthLimitingTextInputFormatter(255)],
                validator: Validators.required,
              ),
              const SizedBox(height: 16),
              const WorkspaceFormSection('workspace_business_identity'),
              const SizedBox(height: 16),
              WorkspaceLookupDropdown(
                labelKey: 'workspace_industry',
                hintKey: 'workspace_industry_hint',
                required: true,
                items: state.industries,
                value: _industry,
                onChanged: enabled
                    ? (value) => setState(() => _industry = value)
                    : null,
              ),
              const SizedBox(height: 8),
              // Not in Figma, but the API requires it.
              WorkspaceLookupDropdown(
                labelKey: 'workspace_professional_field',
                hintKey: 'workspace_professional_field_hint',
                required: true,
                items: state.professionalFields,
                value: _professionalField,
                onChanged: enabled
                    ? (value) => setState(() => _professionalField = value)
                    : null,
              ),
              const SizedBox(height: 8),
              DefaultFormField(
                compact: true,
                textStyle: WorkspaceField.text,
                hintStyle: WorkspaceField.hint,
                contentPadding: WorkspaceField.areaPadding,
                enabled: enabled,
                controller: _description,
                requiredIndicator: true,
                label: 'workspace_description'.tr(context: context),
                hint: 'workspace_description_hint'.tr(context: context),
                maxLines: 4,
                inputFormatters: [LengthLimitingTextInputFormatter(5000)],
                validator: Validators.required,
              ),
              const SizedBox(height: 8),
              const WorkspaceFormLabel('workspace_is_company', required: true),
              const SizedBox(height: 6),
              WorkspaceYesNo(
                value: _isCompany,
                onChanged: enabled
                    ? (value) => setState(() {
                        _isCompany = value;
                        // The upload box starts empty when it comes back.
                        _taxCard = null;
                      })
                    : null,
              ),
              if (_isCompany) ...[
                const SizedBox(height: 16),
                WorkspaceCompanyFields(
                  crNumber: _crNumber,
                  enabled: enabled,
                  onTaxCard: (file) => _taxCard = file,
                ),
              ],
              const SizedBox(height: 16),
              const WorkspaceFormSection('workspace_location'),
              const SizedBox(height: 16),
              WorkspaceLookupDropdown(
                labelKey: 'workspace_country',
                hintKey: 'workspace_country_hint',
                required: true,
                items: state.countries,
                value: _country,
                onChanged: enabled
                    ? (value) {
                        if (value == null || value == _country) return;
                        setState(() {
                          _country = value;
                          _city = null;
                        });
                        cubit.selectCountry(value.id);
                      }
                    : null,
              ),
              const SizedBox(height: 8),
              WorkspaceLookupDropdown(
                optional: true,
                labelKey: 'workspace_city',
                hintKey: 'workspace_city_hint',
                items: state.cities,
                value: _city,
                onChanged: enabled
                    ? (value) => setState(() => _city = value)
                    : null,
              ),
              const SizedBox(height: 16),
              const WorkspaceFormSection('workspace_team_size'),
              const SizedBox(height: 16),
              Text(
                'workspace_size'.tr(context: context),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 8),
              WorkspaceSizeBands(
                bands: options.sizeBands,
                enabled: enabled,
                onChanged: (band) => _sizeBand = band,
              ),
              const SizedBox(height: 16),
              const WorkspaceFormSection('workspace_online_presence'),
              const SizedBox(height: 16),
              const WorkspaceFormLabel('workspace_website', optional: true),
              const SizedBox(height: 6),
              DefaultFormField(
                compact: true,
                textStyle: WorkspaceField.text,
                hintStyle: WorkspaceField.hint,
                contentPadding: WorkspaceField.padding,
                enabled: enabled,
                controller: _website,
                hint: 'workspace_website_hint'.tr(context: context),
                keyboardType: TextInputType.url,
                validator: _url,
              ),
              const SizedBox(height: 8),
              const WorkspaceFormLabel(
                'workspace_social_links',
                optional: true,
              ),
              const SizedBox(height: 6),
              WorkspaceSocialLinks(
                platforms: options.socialPlatforms,
                links: _links,
                enabled: enabled,
                onAdd: () => setState(() => _links.add(SocialLinkInput())),
                onRemove: (link) => setState(() {
                  _links.remove(link);
                  link.dispose();
                }),
                onPlatform: (link, platform) =>
                    setState(() => link.platform = platform),
              ),
              const SizedBox(height: 32),
              DefaultButton.compact(
                text: 'workspace_create'.tr(context: context),
                height: 52,
                textStyle: workspaceButtonText,
                isLoading: state.submitting,
                onPressed: () => _submit(cubit),
              ),
            ],
          ),
        ),
      );
    },
  );
}
