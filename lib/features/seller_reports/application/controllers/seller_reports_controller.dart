import '../../../seller_shared/application/controllers/seller_record_controller.dart';
import '../../domain/entities/seller_report.dart';
import '../../domain/repositories/seller_reports_reader.dart';

class SellerReportsController extends SellerRecordController<SellerReport> {
  SellerReportsController({required SellerReportsReader repository})
    : _repository = repository;

  final SellerReportsReader _repository;
  SellerReportPeriod _period = SellerReportPeriod.year;

  SellerReportPeriod get period => _period;

  @override
  String get failureMessage => 'Unable to load the report. Please try again.';

  /// Repeats the request when the period changed while it was running, so the
  /// report always matches the selected period.
  @override
  Future<SellerReport?> fetchRecord() async {
    SellerReportPeriod requestedPeriod;
    SellerReport report;
    do {
      requestedPeriod = _period;
      report = await _repository.getReport(requestedPeriod);
    } while (requestedPeriod != _period);
    return report;
  }

  Future<void> changePeriod(SellerReportPeriod period) async {
    if (_period == period) {
      return;
    }
    _period = period;
    notifyListeners();
    await load();
  }
}
