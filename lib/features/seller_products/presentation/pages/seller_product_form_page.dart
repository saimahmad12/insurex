import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_action_button.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../auth/domain/entities/seller_registration.dart';
import '../../../auth/presentation/widgets/seller_auth_form_fields.dart';
import '../../../seller_shared/presentation/widgets/seller_page.dart';
import '../../../seller_shared/presentation/widgets/seller_page_header.dart';
import '../../../seller_shared/presentation/widgets/seller_state_view.dart';
import '../../../seller_shared/presentation/widgets/seller_text_field.dart';
import '../../application/controllers/seller_product_form_controller.dart';
import '../../application/validators/seller_product_validator.dart';
import '../../domain/entities/seller_product.dart';

class SellerProductFormPage extends StatefulWidget {
  const SellerProductFormPage({
    required this.controller,
    required this.onBack,
    required this.onSaved,
    super.key,
  });

  final SellerProductFormController controller;
  final VoidCallback onBack;
  final ValueChanged<SellerProduct> onSaved;

  @override
  State<SellerProductFormPage> createState() => _SellerProductFormPageState();
}

class _SellerProductFormPageState extends State<SellerProductFormPage> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _premium;
  late final TextEditingController _coverage;
  late final TextEditingController _duration;
  late final TextEditingController _coveredEvents;
  late final TextEditingController _exclusions;
  late final TextEditingController _terms;

  @override
  void initState() {
    super.initState();
    final SellerProduct? product = widget.controller.originalProduct;
    _name = TextEditingController(text: product?.name);
    _description = TextEditingController(text: product?.description);
    _premium = TextEditingController(text: _amount(product?.annualPremium));
    _coverage = TextEditingController(text: _amount(product?.coverageAmount));
    _duration = TextEditingController(
      text: (product?.durationMonths ?? 12).toString(),
    );
    _coveredEvents = TextEditingController(
      text: product?.coveredEvents.join('\n'),
    );
    _exclusions = TextEditingController(text: product?.exclusions.join('\n'));
    _terms = TextEditingController(text: product?.terms);
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _name,
      _description,
      _premium,
      _coverage,
      _duration,
      _coveredEvents,
      _exclusions,
      _terms,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SellerProductFormController controller = widget.controller;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, Widget? child) {
          return SellerPage(
            children: <Widget>[
              SellerPageHeader(
                title: controller.isEditing ? 'Edit Product' : 'Add Product',
                subtitle: 'Customers see this information before applying',
                onBack: widget.onBack,
              ),
              const SizedBox(height: 18),
              GlassContainer(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: <Widget>[
                    _field(
                      SellerProductField.name,
                      _name,
                      'Product name',
                      'Secure Health Plus',
                    ),
                    SellerDropdownField<InsuranceCategory>(
                      key: const Key('seller_product_field_category'),
                      label: 'Category',
                      hintText: 'Select a category',
                      value: controller.category,
                      items: InsuranceCategory.values,
                      itemLabel: (InsuranceCategory category) => category.label,
                      errorText: controller.errorFor(
                        SellerProductField.category,
                      ),
                      onChanged: controller.isSaving
                          ? null
                          : controller.selectCategory,
                    ),
                    const SizedBox(height: 15),
                    _field(
                      SellerProductField.description,
                      _description,
                      'Description',
                      'What does this product protect?',
                      maxLines: 5,
                    ),
                    _field(
                      SellerProductField.annualPremium,
                      _premium,
                      'Yearly premium (PKR)',
                      '48000',
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      SellerProductField.coverageAmount,
                      _coverage,
                      'Coverage amount (PKR)',
                      '1500000',
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      SellerProductField.durationMonths,
                      _duration,
                      'Duration (months)',
                      '12',
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      SellerProductField.coveredEvents,
                      _coveredEvents,
                      'Covered events',
                      'One event per line',
                      helperText: 'Write one covered event per line.',
                      maxLines: 6,
                    ),
                    SellerTextField(
                      key: const Key('seller_product_field_exclusions'),
                      controller: _exclusions,
                      label: 'Exclusions (optional)',
                      hintText: 'One exclusion per line',
                      helperText: 'Write one exclusion per line.',
                      maxLines: 6,
                      enabled: !controller.isSaving,
                    ),
                    const SizedBox(height: 15),
                    _field(
                      SellerProductField.terms,
                      _terms,
                      'Terms & conditions',
                      'Policy terms customers must accept',
                      maxLines: 8,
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
                key: const Key('seller_product_save'),
                label: controller.isEditing ? 'Save Changes' : 'Create Product',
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
    SellerProductField field,
    TextEditingController textController,
    String label,
    String hintText, {
    String? helperText,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: SellerTextField(
        key: Key('seller_product_field_${field.name}'),
        controller: textController,
        label: label,
        hintText: hintText,
        helperText: helperText,
        errorText: widget.controller.errorFor(field),
        keyboardType: keyboardType,
        maxLines: maxLines,
        enabled: !widget.controller.isSaving,
        onChanged: (_) => widget.controller.clearError(field),
      ),
    );
  }

  Future<void> _save() async {
    final SellerProduct? product = await widget.controller.save(
      SellerProductFormInput(
        name: _name.text,
        description: _description.text,
        annualPremium: _premium.text,
        coverageAmount: _coverage.text,
        durationMonths: _duration.text,
        coveredEvents: _coveredEvents.text,
        exclusions: _exclusions.text,
        terms: _terms.text,
      ),
    );
    if (product != null && mounted) {
      widget.onSaved(product);
    }
  }

  static String? _amount(double? value) =>
      value?.toStringAsFixed(value == value.roundToDouble() ? 0 : 2);
}
