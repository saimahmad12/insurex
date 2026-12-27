import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/seller_registration.dart';
import '../../../auth/presentation/widgets/seller_auth_form_fields.dart';
import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../../seller_shared/presentation/widgets/seller_action_button.dart';
import '../../../seller_shared/presentation/widgets/seller_dialogs.dart';
import '../../../seller_shared/presentation/widgets/seller_page.dart';
import '../../../seller_shared/presentation/widgets/seller_page_header.dart';
import '../../../seller_shared/presentation/widgets/seller_record_state_view.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_state_view.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../application/controllers/seller_profile_controller.dart';
import '../../domain/entities/seller_company_profile.dart';
import '../widgets/seller_menu_card.dart';

class SellerProfilePage extends StatelessWidget {
  const SellerProfilePage({
    required this.controller,
    required this.menuItems,
    required this.onEdit,
    required this.onLoggedOut,
    super.key,
  });

  final SellerProfileController controller;
  final List<SellerMenuItem> menuItems;
  final ValueChanged<SellerCompanyProfile> onEdit;
  final VoidCallback onLoggedOut;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        final SellerCompanyProfile? profile = controller.record;
        final String? actionError = controller.actionErrorMessage;
        return SellerPage(
          children: <Widget>[
            const SellerPageHeader(
              title: 'Company Profile',
              subtitle: 'Your company details and settings',
            ),
            const SizedBox(height: 18),
            if (controller.status == SellerRecordStatus.loaded &&
                profile != null)
              ..._buildProfile(profile)
            else
              SellerRecordStateView(
                controller: controller,
                notFoundMessage: 'The company profile is not available.',
              ),
            const SizedBox(height: 14),
            SellerMenuCard(title: 'More', items: menuItems),
            if (actionError != null) ...<Widget>[
              const SizedBox(height: 14),
              SellerInlineError(message: actionError),
            ],
            const SizedBox(height: 18),
            SellerActionButton(
              key: const Key('seller_profile_logout'),
              label: 'Log Out',
              icon: Icons.logout_rounded,
              tone: SellerStatusTone.danger,
              onPressed: controller.isSubmitting
                  ? null
                  : () => _logout(context),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildProfile(SellerCompanyProfile profile) {
    return <Widget>[
      SellerSectionCard(
        title: profile.companyName,
        action: const SellerStatusBadge(
          label: 'Approved',
          tone: SellerStatusTone.success,
        ),
        child: Column(
          children: <Widget>[
            SellerInfoRow(label: 'Email', value: profile.businessEmail),
            SellerInfoRow(
              label: 'Registration no.',
              value: profile.registrationNumber,
            ),
            SellerInfoRow(label: 'License no.', value: profile.licenseNumber),
            SellerInfoRow(
              label: 'Categories',
              value: profile.supportedCategories
                  .map((InsuranceCategory category) => category.label)
                  .join(', '),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SellerSectionCard(
        title: 'Contact Details',
        action: IconButton(
          key: const Key('seller_profile_edit'),
          tooltip: 'Edit contact details',
          onPressed: () => onEdit(profile),
          icon: const Icon(Icons.edit_outlined, color: AppColors.blue),
        ),
        child: Column(
          children: <Widget>[
            SellerInfoRow(
              label: 'Phone',
              value: profile.contact.businessPhoneNumber,
            ),
            SellerInfoRow(
              label: 'Office',
              value: profile.contact.officeAddress,
            ),
            SellerInfoRow(
              label: 'Representative',
              value: profile.contact.representativeName,
            ),
            SellerInfoRow(
              label: 'Designation',
              value: profile.contact.representativeDesignation.label,
            ),
          ],
        ),
      ),
    ];
  }

  Future<void> _logout(BuildContext context) async {
    final bool confirmed = await showSellerConfirmation(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to manage your company.',
      confirmLabel: 'Log Out',
      tone: SellerStatusTone.danger,
    );
    if (confirmed && await controller.logout() && context.mounted) {
      onLoggedOut();
    }
  }
}
