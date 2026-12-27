import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../claims/domain/entities/fraud_risk_level.dart';
import '../../../seller_claims/domain/entities/seller_claim.dart';
import '../../../seller_dashboard/presentation/widgets/seller_dashboard_sections.dart';
import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_filter_tabs.dart';
import '../../../seller_shared/presentation/widgets/seller_page.dart';
import '../../../seller_shared/presentation/widgets/seller_page_header.dart';
import '../../../seller_shared/presentation/widgets/seller_record_state_view.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_state_view.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../application/controllers/seller_reports_controller.dart';
import '../../domain/entities/seller_report.dart';
import '../widgets/seller_distribution_card.dart';

class SellerReportsPage extends StatelessWidget {
  const SellerReportsPage({
    required this.controller,
    required this.onBack,
    super.key,
  });

  final SellerReportsController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, Widget? child) {
          final SellerReport? report = controller.record;
          return SellerPage(
            children: <Widget>[
              SellerPageHeader(
                title: 'Reports & Analytics',
                subtitle: 'Premium, claims and risk of your company',
                onBack: onBack,
              ),
              const SizedBox(height: 18),
              SellerFilterTabs<SellerReportPeriod>(
                filters: SellerReportPeriod.values,
                selectedFilter: controller.period,
                labelOf: (SellerReportPeriod period) => switch (period) {
                  SellerReportPeriod.threeMonths => '3 Months',
                  SellerReportPeriod.sixMonths => '6 Months',
                  SellerReportPeriod.year => '12 Months',
                },
                onSelected: controller.changePeriod,
              ),
              const SizedBox(height: 14),
              if (controller.status == SellerRecordStatus.loaded &&
                  report != null)
                ..._buildReport(report)
              else
                SellerRecordStateView(
                  controller: controller,
                  notFoundMessage: 'There is no report for this period.',
                  onBack: onBack,
                ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildReport(SellerReport report) {
    if (report.isEmpty) {
      return const <Widget>[
        SellerMessageView(
          key: Key('seller_report_empty'),
          icon: Icons.insights_outlined,
          title: 'No activity yet',
          message: 'There were no policies or claims in this period.',
        ),
      ];
    }
    final double? approvalRate = report.approvalRate;
    final double? decisionDays = report.averageDecisionDays;
    return <Widget>[
      SellerSectionCard(
        title: 'Overview',
        child: Column(
          children: <Widget>[
            SellerInfoRow(
              label: 'Period',
              value:
                  '${SellerFormatters.date(report.startDate)} to ${SellerFormatters.date(report.endDate)}',
            ),
            SellerInfoRow(
              label: 'Premium collected',
              value: SellerFormatters.currency(report.premiumCollected),
            ),
            SellerInfoRow(
              label: 'Policies sold',
              value: SellerFormatters.number(report.policiesSold),
            ),
            SellerInfoRow(
              label: 'Claims received',
              value: SellerFormatters.number(report.totalClaims),
            ),
            SellerInfoRow(
              label: 'Claims settled',
              value: SellerFormatters.currency(report.settledAmount),
            ),
            SellerInfoRow(
              label: 'Claim approval rate',
              value: approvalRate == null
                  ? 'No decisions yet'
                  : SellerFormatters.percentage(approvalRate),
            ),
            SellerInfoRow(
              label: 'Decision time',
              value: decisionDays == null
                  ? 'No decisions yet'
                  : _decisionTime(decisionDays),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SellerSalesOverviewCard(points: report.salesOverview),
      if (report.categoryPerformance.isNotEmpty) ...<Widget>[
        const SizedBox(height: 14),
        SellerPolicyCategoryPerformanceCard(
          categories: report.categoryPerformance,
        ),
      ],
      const SizedBox(height: 14),
      SellerDistributionCard(
        title: 'Claims by Status',
        items: <SellerDistributionItem>[
          for (final MapEntry<SellerClaimReviewStatus, int> entry
              in report.claimsByStatus.entries)
            _statusItem(entry.key, entry.value),
        ],
      ),
      const SizedBox(height: 14),
      SellerDistributionCard(
        title: 'AI Fraud Risk',
        items: <SellerDistributionItem>[
          for (final MapEntry<FraudRiskLevel, int> entry
              in report.claimsByRisk.entries)
            _riskItem(entry.key, entry.value),
        ],
      ),
    ];
  }

  static String _decisionTime(double days) => days >= 1
      ? '${days.toStringAsFixed(1)} days on average'
      : '${(days * Duration.minutesPerDay).round()} minutes on average';

  static SellerDistributionItem _statusItem(
    SellerClaimReviewStatus status,
    int count,
  ) {
    final (String label, SellerStatusTone tone) = switch (status) {
      SellerClaimReviewStatus.underReview => (
        'Under Review',
        SellerStatusTone.info,
      ),
      SellerClaimReviewStatus.evidenceRequired => (
        'Evidence Required',
        SellerStatusTone.warning,
      ),
      SellerClaimReviewStatus.approved => (
        'Ready to Settle',
        SellerStatusTone.success,
      ),
      SellerClaimReviewStatus.rejected => ('Rejected', SellerStatusTone.danger),
      SellerClaimReviewStatus.settled => ('Settled', SellerStatusTone.neutral),
    };
    return SellerDistributionItem(label: label, count: count, tone: tone);
  }

  static SellerDistributionItem _riskItem(FraudRiskLevel level, int count) {
    final (String label, SellerStatusTone tone) = switch (level) {
      FraudRiskLevel.pending => ('Not Analysed', SellerStatusTone.neutral),
      FraudRiskLevel.low => ('Low Risk', SellerStatusTone.success),
      FraudRiskLevel.medium => ('Medium Risk', SellerStatusTone.warning),
      FraudRiskLevel.high => ('High Risk', SellerStatusTone.danger),
    };
    return SellerDistributionItem(label: label, count: count, tone: tone);
  }
}
