import '../../../seller_shared/application/controllers/seller_list_controller.dart';
import '../../domain/entities/seller_application.dart';
import '../../domain/repositories/seller_applications_repository.dart';

enum SellerApplicationFilter {
  awaitingReview,
  documentsRequired,
  approved,
  rejected,
  all,
}

class SellerApplicationsController
    extends SellerListController<SellerApplication, SellerApplicationFilter> {
  SellerApplicationsController({required SellerApplicationsReader repository})
    : _repository = repository,
      super(initialFilter: SellerApplicationFilter.awaitingReview);

  final SellerApplicationsReader _repository;

  @override
  String get failureMessage => 'Unable to load applications. Please try again.';

  @override
  Future<List<SellerApplication>> fetchItems() => _repository.getApplications();

  @override
  bool matchesFilter(SellerApplication item, SellerApplicationFilter filter) {
    return switch (filter) {
      SellerApplicationFilter.all => true,
      SellerApplicationFilter.awaitingReview =>
        item.status == SellerApplicationReviewStatus.awaitingReview,
      SellerApplicationFilter.documentsRequired =>
        item.status == SellerApplicationReviewStatus.documentsRequired,
      SellerApplicationFilter.approved =>
        item.status == SellerApplicationReviewStatus.approved,
      SellerApplicationFilter.rejected =>
        item.status == SellerApplicationReviewStatus.rejected,
    };
  }

  @override
  String searchableText(SellerApplication item) =>
      '${item.applicantName} ${item.id} ${item.productName}';

  @override
  int compareItems(SellerApplication first, SellerApplication second) =>
      second.submittedAt.compareTo(first.submittedAt);
}
