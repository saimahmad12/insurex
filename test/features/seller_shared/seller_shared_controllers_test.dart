import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:insurancex/features/seller_shared/application/controllers/seller_list_controller.dart';
import 'package:insurancex/features/seller_shared/application/controllers/seller_record_controller.dart';
import 'package:insurancex/features/seller_shared/application/validators/decision_reason_validator.dart';
import 'package:insurancex/features/seller_shared/presentation/formatters/seller_formatters.dart';

enum _Filter { all, short }

class _ListController extends SellerListController<String, _Filter> {
  _ListController(this.fetch) : super(initialFilter: _Filter.all);

  Future<List<String>> Function() fetch;

  @override
  String get failureMessage => 'failed';

  @override
  Future<List<String>> fetchItems() => fetch();

  @override
  bool matchesFilter(String item, _Filter filter) =>
      filter == _Filter.all || item.length < 5;

  @override
  String searchableText(String item) => item;

  @override
  int compareItems(String first, String second) => first.compareTo(second);
}

class _RecordController extends SellerRecordController<String> {
  _RecordController(this.fetch);

  Future<String?> Function() fetch;

  @override
  String get failureMessage => 'failed';

  @override
  Future<String?> fetchRecord() => fetch();

  Future<bool> change(Future<String> Function() action) =>
      submit(action, failureMessage: 'change failed');
}

void main() {
  group('SellerListController', () {
    test('sorts, searches and filters loaded items', () async {
      final _ListController controller = _ListController(
        () async => <String>['Zebra', 'Ant', 'Antelope'],
      );
      await controller.load();

      expect(controller.visibleItems, <String>['Ant', 'Antelope', 'Zebra']);
      controller.updateQuery(' ANT ');
      expect(controller.visibleItems, <String>['Ant', 'Antelope']);
      controller.changeFilter(_Filter.short);
      expect(controller.visibleItems, <String>['Ant']);
      expect(controller.countFor(_Filter.short), 1);
    });

    test('keeps items when a refresh fails and supports retry', () async {
      final _ListController controller = _ListController(
        () async => <String>['Ant'],
      );
      await controller.load();
      controller.fetch = () async => throw StateError('offline');
      await controller.load();

      expect(controller.status, SellerListStatus.loaded);
      expect(controller.visibleItems, <String>['Ant']);
      expect(controller.errorMessage, 'failed');
    });

    test('first load failure exposes failure', () async {
      final _ListController controller = _ListController(
        () async => throw StateError('offline'),
      );
      await controller.load();
      expect(controller.status, SellerListStatus.failure);
    });

    test('a load requested during a request fetches again', () async {
      final Completer<List<String>> first = Completer<List<String>>();
      int calls = 0;
      final _ListController controller = _ListController(() {
        calls++;
        return calls == 1
            ? first.future
            : Future<List<String>>.value(<String>['New']);
      });
      final Future<void> request = controller.load();
      await controller.load();
      first.complete(<String>['Old']);
      await request;

      expect(calls, 2);
      expect(controller.items, <String>['New']);
    });

    test('ignores completion after disposal', () async {
      final Completer<List<String>> completer = Completer<List<String>>();
      final _ListController controller = _ListController(
        () => completer.future,
      );
      final Future<void> request = controller.load();
      controller.dispose();
      completer.complete(<String>[]);
      await expectLater(request, completes);
    });
  });

  group('SellerRecordController', () {
    test('distinguishes missing records from failures', () async {
      final _RecordController controller = _RecordController(() async => null);
      await controller.load();
      expect(controller.status, SellerRecordStatus.notFound);

      controller.fetch = () async => throw StateError('offline');
      await controller.load();
      expect(controller.status, SellerRecordStatus.failure);
    });

    test('prevents double submission', () async {
      final _RecordController controller = _RecordController(() async => 'a');
      await controller.load();
      final Completer<String> completer = Completer<String>();
      final Future<bool> first = controller.change(() => completer.future);

      expect(await controller.change(() async => 'c'), isFalse);
      completer.complete('b');
      expect(await first, isTrue);
      expect(controller.record, 'b');
    });

    test('keeps the record when an action fails', () async {
      final _RecordController controller = _RecordController(() async => 'a');
      await controller.load();
      expect(
        await controller.change(() async => throw StateError('no')),
        isFalse,
      );
      expect(controller.record, 'a');
      expect(controller.actionErrorMessage, 'change failed');
      expect(controller.isSubmitting, isFalse);
    });
  });

  test('decision reasons must be meaningful', () {
    expect(DecisionReasonValidator.validate('   '), isNotNull);
    expect(DecisionReasonValidator.validate('too short'), isNotNull);
    expect(DecisionReasonValidator.validate('Licence has expired'), isNull);
  });

  test('formats values', () {
    expect(SellerFormatters.currency(1234567), 'PKR 1,234,567');
    expect(SellerFormatters.compactCurrency(2500000), 'PKR 2.5M');
    expect(SellerFormatters.duration(12), '1 year');
    expect(SellerFormatters.duration(18), '18 months');
    expect(SellerFormatters.date(DateTime(2026, 9, 5)), '5 Sep 2026');
  });
}
