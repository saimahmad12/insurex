import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../seller_shared/presentation/formatters/seller_formatters.dart';
import '../../../seller_shared/presentation/widgets/seller_section_card.dart';
import '../../../seller_shared/presentation/widgets/seller_status_badge.dart';
import '../../domain/entities/seller_dashboard.dart';

class SellerRecentApplicationsSection extends StatelessWidget {
  const SellerRecentApplicationsSection({
    required this.applications,
    super.key,
  });

  final List<SellerRecentApplication> applications;

  @override
  Widget build(BuildContext context) {
    return SellerSectionCard(
      title: 'Recent Applications',
      child: Column(
        children: <Widget>[
          for (int index = 0; index < applications.length; index++) ...<Widget>[
            _ApplicationRow(application: applications[index]),
            if (index != applications.length - 1) const SellerDivider(),
          ],
        ],
      ),
    );
  }
}

class _ApplicationRow extends StatelessWidget {
  const _ApplicationRow({required this.application});

  final SellerRecentApplication application;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  application.applicantName,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SellerStatusBadge(
                label: switch (application.status) {
                  SellerApplicationStatus.awaitingReview => 'Awaiting Review',
                  SellerApplicationStatus.documentsRequired =>
                    'Documents Required',
                  SellerApplicationStatus.approved => 'Approved',
                  SellerApplicationStatus.rejected => 'Rejected',
                },
                tone: switch (application.status) {
                  SellerApplicationStatus.awaitingReview =>
                    SellerStatusTone.info,
                  SellerApplicationStatus.documentsRequired =>
                    SellerStatusTone.warning,
                  SellerApplicationStatus.approved => SellerStatusTone.success,
                  SellerApplicationStatus.rejected => SellerStatusTone.danger,
                },
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            application.productName,
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.78),
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${application.reference}  •  ${SellerFormatters.date(application.submittedAt)}',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class SellerRecentClaimsSection extends StatelessWidget {
  const SellerRecentClaimsSection({required this.claims, super.key});

  final List<SellerRecentClaim> claims;

  @override
  Widget build(BuildContext context) {
    return SellerSectionCard(
      title: 'Recent Claims',
      child: Column(
        children: <Widget>[
          for (int index = 0; index < claims.length; index++) ...<Widget>[
            _ClaimRow(claim: claims[index]),
            if (index != claims.length - 1) const SellerDivider(),
          ],
        ],
      ),
    );
  }
}

class _ClaimRow extends StatelessWidget {
  const _ClaimRow({required this.claim});

  final SellerRecentClaim claim;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  claim.policyHolderName,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SellerStatusBadge(
                label: switch (claim.status) {
                  SellerClaimStatus.underReview => 'Under Review',
                  SellerClaimStatus.evidenceRequired => 'Evidence Required',
                  SellerClaimStatus.settlementReady => 'Settlement Ready',
                  SellerClaimStatus.rejected => 'Rejected',
                  SellerClaimStatus.settled => 'Settled',
                },
                tone: switch (claim.status) {
                  SellerClaimStatus.underReview => SellerStatusTone.info,
                  SellerClaimStatus.evidenceRequired =>
                    SellerStatusTone.warning,
                  SellerClaimStatus.settlementReady => SellerStatusTone.success,
                  SellerClaimStatus.rejected => SellerStatusTone.danger,
                  SellerClaimStatus.settled => SellerStatusTone.neutral,
                },
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '${claim.category}  •  ${SellerFormatters.currency(claim.claimedAmount)}',
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.78),
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${claim.reference}  •  ${SellerFormatters.date(claim.submittedAt)}',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class SellerSalesOverviewCard extends StatelessWidget {
  const SellerSalesOverviewCard({required this.points, super.key});

  final List<SellerSalesPoint> points;

  @override
  Widget build(BuildContext context) {
    final double maximum = points.fold<double>(
      1,
      (double current, SellerSalesPoint point) =>
          point.premium > current ? point.premium : current,
    );
    return SellerSectionCard(
      title: 'Sales Overview',
      child: Padding(
        padding: const EdgeInsets.only(top: 17, bottom: 5),
        child: SizedBox(
          height: 165,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: points
                .map(
                  (SellerSalesPoint point) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              SellerFormatters.compactCurrency(point.premium),
                              style: TextStyle(
                                color: AppColors.textSecondary.withValues(
                                  alpha: 0.7,
                                ),
                                fontSize: 9,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Flexible(
                            child: FractionallySizedBox(
                              heightFactor: point.premium / maximum,
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 6),
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(7),
                                  ),
                                  gradient: const LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: <Color>[
                                      AppColors.violet,
                                      AppColors.blue,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            point.label,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class SellerPolicyCategoryPerformanceCard extends StatelessWidget {
  const SellerPolicyCategoryPerformanceCard({
    required this.categories,
    super.key,
  });

  final List<SellerPolicyCategoryPerformance> categories;

  @override
  Widget build(BuildContext context) {
    return SellerSectionCard(
      title: 'Policy Category Performance',
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Column(
          children: categories
              .map(
                (SellerPolicyCategoryPerformance category) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              category.category,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${SellerFormatters.number(category.activePolicies)} ${category.activePolicies == 1 ? 'policy' : 'policies'}',
                            style: TextStyle(
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.7,
                              ),
                              fontSize: 10.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            SellerFormatters.compactCurrency(
                              category.premiumCollected,
                            ),
                            style: const TextStyle(
                              color: AppColors.blue,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: category.share.clamp(0, 1),
                          minHeight: 6,
                          backgroundColor: AppColors.white.withValues(
                            alpha: 0.08,
                          ),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.violet,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
