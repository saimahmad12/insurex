import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_action_button.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../auth/application/validators/seller_auth_validator.dart';
import '../../../auth/domain/entities/seller_registration.dart';
import '../../../auth/presentation/widgets/seller_auth_form_fields.dart';
import '../../../seller_shared/presentation/widgets/seller_page.dart';
import '../../../seller_shared/presentation/widgets/seller_page_header.dart';
import '../../../seller_shared/presentation/widgets/seller_state_view.dart';
import '../../../seller_shared/presentation/widgets/seller_text_field.dart';
import '../../application/controllers/seller_profile_edit_controller.dart';
import '../../domain/entities/seller_company_profile.dart';

class SellerProfileEditPage extends StatefulWidget {
  const SellerProfileEditPage({
    required this.controller,
    required this.onBack,
    required this.onSaved,
    super.key,
  });

  final SellerProfileEditController controller;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<SellerProfileEditPage> createState() => _SellerProfileEditPageState();
}

class _SellerProfileEditPageState extends State<SellerProfileEditPage> {
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _representative;

  @override
  void initState() {
    super.initState();
    final SellerContactDetails contact = widget.controller.profile.contact;
    _phone = TextEditingController(text: contact.businessPhoneNumber);
    _address = TextEditingController(text: contact.officeAddress);
    _representative = TextEditingController(text: contact.representativeName);
  }

  @override
  void dispose() {
    _phone.dispose();
    _address.dispose();
    _representative.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SellerProfileEditController controller = widget.controller;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, Widget? child) {
          return SellerPage(
            children: <Widget>[
              SellerPageHeader(
                title: 'Edit Contact Details',
                subtitle: 'Name, registration and license cannot be changed',
                onBack: widget.onBack,
              ),
              const SizedBox(height: 18),
              GlassContainer(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: <Widget>[
                    _field(
                      SellerRegistrationField.businessPhoneNumber,
                      _phone,
                      'Business phone',
                      '+92 51 0000000',
                      keyboardType: TextInputType.phone,
                    ),
                    _field(
                      SellerRegistrationField.officeAddress,
                      _address,
                      'Office address',
                      'Street, city',
                      maxLines: 4,
                    ),
                    _field(
                      SellerRegistrationField.authorizedRepresentativeName,
                      _representative,
                      'Representative name',
                      'Full name',
                    ),
                    SellerDropdownField<RepresentativeDesignation>(
                      key: const Key('seller_profile_field_designation'),
                      label: 'Designation',
                      hintText: 'Select a designation',
                      value: controller.designation,
                      items: RepresentativeDesignation.values,
                      itemLabel: (RepresentativeDesignation item) => item.label,
                      onChanged: controller.isSaving
                          ? null
                          : controller.selectDesignation,
                    ),
                  ],
                ),
              ),
              if (controller.errorMessage != null) ...<Widget>[
                const SizedBox(height: 14),
                SellerInlineError(message: controller.errorMessage!),
              ],
              const SizedBox(height: 18),
              GlassActionButton(
                key: const Key('seller_profile_save'),
                label: 'Save Changes',
                isLoading: controller.isSaving,
                onPressed: _save,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _field(
    SellerRegistrationField field,
    TextEditingController textController,
    String label,
    String hintText, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: SellerTextField(
        key: Key('seller_profile_field_${field.name}'),
        controller: textController,
        label: label,
        hintText: hintText,
        errorText: widget.controller.errorFor(field),
        keyboardType: keyboardType,
        maxLines: maxLines,
        enabled: !widget.controller.isSaving,
        onChanged: (_) => widget.controller.clearError(field),
      ),
    );
  }

  Future<void> _save() async {
    final bool saved = await widget.controller.save(
      businessPhoneNumber: _phone.text,
      officeAddress: _address.text,
      representativeName: _representative.text,
    );
    if (saved && mounted) {
      widget.onSaved();
    }
  }
}
