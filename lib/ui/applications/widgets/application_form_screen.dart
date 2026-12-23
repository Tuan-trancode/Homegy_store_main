import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/ui/applications/view_models/application_form_view_model.dart';
import 'package:flutter_test_api/ui/applications/widgets/search_sheet.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/app_text_field.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/form_screen.dart';
import 'package:flutter_test_api/ui/core/widgets/org_type_label.dart';
import 'package:flutter_test_api/ui/core/widgets/phone_field.dart';
import 'package:flutter_test_api/ui/core/widgets/submit_button.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:flutter_test_api/utils/validators.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ApplicationFormScreen extends StatelessWidget {
  const ApplicationFormScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        ApplicationFormViewModel(context.read(), context.read())
          ..provinces.execute(),
    child: const _ApplicationForm(),
  );
}

class _ApplicationForm extends StatefulWidget {
  const _ApplicationForm();

  @override
  State<_ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends State<_ApplicationForm> {
  final _formKey = GlobalKey<FormState>();
  late final _account = context.read<SessionViewModel>().profile!.account;
  late final _contactName = TextEditingController(text: _account.fullName);
  late final _contactPhone = TextEditingController(
    text: Formatters.phone(_account.phone),
  );
  final _name = TextEditingController();
  final _streetLine = TextEditingController();
  final _parentOrgCode = TextEditingController();
  OrgType _orgType = .dealer;

  @override
  void dispose() {
    _contactName.dispose();
    _contactPhone.dispose();
    _name.dispose();
    _streetLine.dispose();
    _parentOrgCode.dispose();
    super.dispose();
  }

  Future<void> _pickProvince() async {
    final viewModel = context.read<ApplicationFormViewModel>();
    final province = await showSearchSheet(
      context,
      title: 'Chọn tỉnh/thành phố',
      command: viewModel.provinces,
      labelOf: (province) => province.name,
      selected: viewModel.province,
    );
    if (province != null && mounted) viewModel.selectProvince(province);
  }

  Future<void> _pickWard() async {
    final viewModel = context.read<ApplicationFormViewModel>();
    final ward = await showSearchSheet(
      context,
      title: 'Chọn xã/phường',
      command: viewModel.wards!,
      labelOf: (ward) => ward.name,
      selected: viewModel.ward,
    );
    if (ward != null && mounted) viewModel.selectWard(ward);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final viewModel = context.read<ApplicationFormViewModel>();
    final parentOrgCode = _parentOrgCode.text.trim();
    await viewModel.submit.execute(
      PartnerApplicationDraft(
        orgType: _orgType,
        name: _name.text.trim(),
        contactName: _contactName.text.trim(),
        contactPhone: _contactPhone.text.trim(),
        provinceCode: viewModel.province!.code,
        wardCode: viewModel.ward!.code,
        streetLine: _streetLine.text.trim(),
        parentOrgCode: _orgType == .dealer && parentOrgCode.isNotEmpty
            ? parentOrgCode
            : null,
      ),
    );
    if (!mounted || !viewModel.submit.completed) return;
    showMessage(context, 'Đã nộp hồ sơ.');
    if (ModalRoute.of(context)!.isCurrent) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ApplicationFormViewModel>();
    return FormScreen(
      title: 'Nộp hồ sơ',
      formKey: _formKey,
      children: [
        RadioGroup<OrgType>(
          groupValue: _orgType,
          onChanged: (type) => setState(() => _orgType = type!),
          child: CardGroup(
            children: [
              for (final type in const <OrgType>[.dealer, .distributor])
                RadioListTile(
                  value: type,
                  title: Text(type.label),
                  contentPadding: const .symmetric(horizontal: 16),
                  minTileHeight: 64,
                ),
            ],
          ),
        ),
        AppTextField(
          controller: _name,
          label: 'Tên cửa hàng hoặc công ty',
          validator: Validators.text('tên cửa hàng hoặc công ty'),
          textCapitalization: .words,
        ),
        AppTextField(
          controller: _contactName,
          label: 'Người liên hệ',
          validator: Validators.text('người liên hệ'),
          textCapitalization: .words,
        ),
        PhoneField(controller: _contactPhone, label: 'Số điện thoại liên hệ'),
        _PickerField(
          submit: viewModel.submit,
          label: 'Tỉnh/thành phố',
          value: viewModel.province?.name,
          missingMessage: 'Chọn tỉnh/thành phố',
          onTap: _pickProvince,
        ),
        _PickerField(
          submit: viewModel.submit,
          label: 'Xã/phường',
          value: viewModel.ward?.name,
          missingMessage: 'Chọn xã/phường',
          onTap: viewModel.wards == null ? null : _pickWard,
        ),
        AppTextField(
          controller: _streetLine,
          label: 'Số nhà, đường',
          validator: Validators.text('số nhà, đường', max: 300),
          textCapitalization: .sentences,
        ),
        if (_orgType == .dealer)
          AppTextField(
            controller: _parentOrgCode,
            label: 'Mã nhà phân phối cấp trên',
            helperText: 'Không bắt buộc',
            validator: Validators.optionalOrgCode,
            textCapitalization: .characters,
            textInputAction: .done,
            inputFormatters: [
              TextInputFormatter.withFunction(
                (_, value) => value.copyWith(text: value.text.toUpperCase()),
              ),
            ],
          ),
        SubmitButton(
          command: viewModel.submit,
          label: 'Nộp hồ sơ',
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.submit,
    required this.label,
    required this.value,
    required this.missingMessage,
    required this.onTap,
  });

  final Command<void> submit;
  final String label;
  final String? value;
  final String missingMessage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => FormField<String>(
    validator: (_) => value == null ? missingMessage : null,
    builder: (field) => ListenableBuilder(
      listenable: submit,
      builder: (_, _) {
        final enabled = onTap != null && !submit.running;
        return Semantics(
          button: true,
          enabled: enabled,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: InputDecorator(
              isEmpty: value == null,
              decoration: InputDecoration(
                labelText: label,
                errorText: value == null ? field.errorText : null,
                enabled: enabled,
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
              child: Text(value ?? ''),
            ),
          ),
        );
      },
    ),
  );
}
