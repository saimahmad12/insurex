import '../entities/seller_report.dart';

abstract interface class SellerReportsReader {
  Future<SellerReport> getReport(SellerReportPeriod period);
}
