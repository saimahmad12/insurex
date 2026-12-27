import '../../../auth/domain/entities/seller_registration.dart';
import '../../../seller_applications/domain/entities/seller_application.dart';
import '../../domain/entities/seller_customer.dart';
import '../../domain/repositories/seller_customers_reader.dart';

class MockSellerCustomersRepository implements SellerCustomersReader {
  MockSellerCustomersRepository({
    this.delay = const Duration(milliseconds: 500),
    this.shouldFail = false,
    List<SellerCustomer>? initialCustomers,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _customers = <SellerCustomer>[
      ...initialCustomers ?? _defaultCustomers(_clock()),
    ];
  }

  static const int _firstIssuedPolicyNumber = 2301;

  final Duration delay;
  final DateTime Function() _clock;
  late final List<SellerCustomer> _customers;
  bool shouldFail;
  int _issuedCount = 0;

  @override
  Future<List<SellerCustomer>> getCustomers() async {
    await _respond();
    return List<SellerCustomer>.unmodifiable(_customers);
  }

  @override
  Future<SellerCustomer?> getCustomerById(String customerId) async {
    await _respond();
    for (final SellerCustomer customer in _customers) {
      if (customer.id == customerId) {
        return customer;
      }
    }
    return null;
  }

  /// Simulates the backend issuing a policy for an approved application.
  void issuePolicyFor(SellerApplication application) {
    final DateTime start = _clock();
    final SellerCustomerPolicy policy = SellerCustomerPolicy(
      policyNumber: 'POL-SYN-${_firstIssuedPolicyNumber + _issuedCount}',
      productName: application.productName,
      category: application.category,
      annualPremium: application.annualPremium,
      coverageAmount: application.coverageAmount,
      startDate: start,
      expiryDate: DateTime(
        start.year,
        start.month + application.durationMonths,
        start.day,
      ),
      status: SellerCustomerPolicyStatus.active,
    );
    _issuedCount++;

    final int index = _customers.indexWhere(
      (SellerCustomer customer) => customer.email == application.applicantEmail,
    );
    final SellerCustomer? existing = index < 0 ? null : _customers[index];
    final SellerCustomer updated = SellerCustomer(
      id: existing?.id ?? 'CUS-NEW-$_issuedCount',
      fullName: application.applicantName,
      email: application.applicantEmail,
      phone: application.applicantPhone,
      city: application.applicantCity,
      maskedIdentityNumber: application.maskedIdentityNumber,
      isIdentityVerified: application.isIdentityVerified,
      policies: <SellerCustomerPolicy>[policy, ...?existing?.policies],
    );
    if (existing == null) {
      _customers.add(updated);
    } else {
      _customers[index] = updated;
    }
  }

  Future<void> _respond() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (shouldFail) {
      throw StateError('Synthetic seller customers failure.');
    }
  }

  static List<SellerCustomer> _defaultCustomers(DateTime now) {
    SellerCustomerPolicy policy(
      int number,
      String product,
      InsuranceCategory category,
      double premium,
      double coverage,
      int startedDaysAgo,
    ) {
      final DateTime start = now.subtract(Duration(days: startedDaysAgo));
      final DateTime expiry = DateTime(start.year + 1, start.month, start.day);
      return SellerCustomerPolicy(
        policyNumber: 'POL-SYN-$number',
        productName: product,
        category: category,
        annualPremium: premium,
        coverageAmount: coverage,
        startDate: start,
        expiryDate: expiry,
        status: expiry.isAfter(now)
            ? SellerCustomerPolicyStatus.active
            : SellerCustomerPolicyStatus.expired,
      );
    }

    SellerCustomerPolicy health(int number, int startedDaysAgo) => policy(
      number,
      'Secure Health Plus',
      InsuranceCategory.health,
      48000,
      1500000,
      startedDaysAgo,
    );
    SellerCustomerPolicy vehicle(int number, int startedDaysAgo) => policy(
      number,
      'DriveGuard Comprehensive',
      InsuranceCategory.vehicle,
      62000,
      2800000,
      startedDaysAgo,
    );

    SellerCustomer customer(
      int number,
      String name,
      String city,
      List<SellerCustomerPolicy> policies, {
      bool verified = true,
    }) {
      return SellerCustomer(
        id: 'CUS-SYN-$number',
        fullName: name,
        email: '${name.split(' ').first.toLowerCase()}@example.test',
        phone: '+92 300 0000$number',
        city: city,
        maskedIdentityNumber: '*****-****$number-*',
        isIdentityVerified: verified,
        policies: policies,
      );
    }

    return <SellerCustomer>[
      customer(301, 'Bilal Ahmed', 'Lahore', <SellerCustomerPolicy>[
        vehicle(2201, 150),
        health(2207, 200),
      ]),
      customer(302, 'Mariam Ali', 'Karachi', <SellerCustomerPolicy>[
        health(2202, 45),
      ]),
      customer(303, 'Usman Tariq', 'Islamabad', <SellerCustomerPolicy>[
        policy(
          2203,
          'HomeSafe Property Cover',
          InsuranceCategory.property,
          55000,
          8000000,
          120,
        ),
      ]),
      customer(304, 'Sara Khan', 'Multan', <SellerCustomerPolicy>[
        policy(
          2204,
          'Family Life Shield',
          InsuranceCategory.life,
          36000,
          5000000,
          8,
        ),
      ]),
      customer(305, 'Hina Malik', 'Faisalabad', <SellerCustomerPolicy>[
        health(2205, 75),
      ]),
      customer(306, 'Omar Farooq', 'Rawalpindi', <SellerCustomerPolicy>[
        vehicle(2206, 20),
      ]),
      customer(307, 'Tariq Mehmood', 'Quetta', <SellerCustomerPolicy>[
        policy(
          2190,
          'Travel Easy International',
          InsuranceCategory.travel,
          14000,
          900000,
          400,
        ),
      ], verified: false),
    ];
  }
}
