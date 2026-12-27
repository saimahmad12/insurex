enum SellerProductField {
  name,
  category,
  description,
  annualPremium,
  coverageAmount,
  durationMonths,
  coveredEvents,
  terms,
}

/// Raw form input before it is converted into a product draft.
class SellerProductFormInput {
  const SellerProductFormInput({
    required this.name,
    required this.description,
    required this.annualPremium,
    required this.coverageAmount,
    required this.durationMonths,
    required this.coveredEvents,
    required this.exclusions,
    required this.terms,
  });

  final String name;
  final String description;
  final String annualPremium;
  final String coverageAmount;
  final String durationMonths;
  final String coveredEvents;
  final String exclusions;
  final String terms;
}

class SellerProductValidator {
  const SellerProductValidator();

  static const int maximumDurationMonths = 360;

  Map<SellerProductField, String> validate(
    SellerProductFormInput input, {
    required bool hasCategory,
  }) {
    final double? premium = parseAmount(input.annualPremium);
    final double? coverage = parseAmount(input.coverageAmount);
    final int? duration = int.tryParse(input.durationMonths.trim());

    return <SellerProductField, String>{
      if (input.name.trim().length < 3)
        SellerProductField.name:
            'Product name must contain at least 3 characters.',
      if (!hasCategory)
        SellerProductField.category: 'Select an insurance category.',
      if (input.description.trim().length < 10)
        SellerProductField.description:
            'Description must contain at least 10 characters.',
      if (premium == null || premium <= 0)
        SellerProductField.annualPremium: 'Enter a premium greater than zero.',
      if (coverage == null || coverage <= 0)
        SellerProductField.coverageAmount:
            'Enter a coverage amount greater than zero.'
      else if (premium != null && coverage <= premium)
        SellerProductField.coverageAmount:
            'Coverage must be greater than the premium.',
      if (duration == null || duration < 1 || duration > maximumDurationMonths)
        SellerProductField.durationMonths:
            'Enter a duration from 1 to $maximumDurationMonths months.',
      if (parseLines(input.coveredEvents).isEmpty)
        SellerProductField.coveredEvents: 'Add at least one covered event.',
      if (input.terms.trim().length < 20)
        SellerProductField.terms: 'Terms must contain at least 20 characters.',
    };
  }

  static double? parseAmount(String value) {
    final double? amount = double.tryParse(
      value.replaceAll(',', '').replaceAll(' ', ''),
    );
    return amount != null && amount.isFinite ? amount : null;
  }

  static List<String> parseLines(String value) {
    return value
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
  }
}
