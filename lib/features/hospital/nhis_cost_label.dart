/// What a visit costs the patient. Never a "co-pay": the NHIA says there is none
/// for covered services.
String nhisCostLabel({
  required bool nhisCovered,
  required double estimatedCostGhs,
}) => nhisCovered
    ? 'NHIS covered'
    : 'Not covered by NHIS, estimated cost ${cedis(estimatedCostGhs)}';

/// "GH₵ 20", or "GH₵ 20.50" when there are pesewas.
String cedis(double amount) =>
    'GH₵ ${amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2)}';
