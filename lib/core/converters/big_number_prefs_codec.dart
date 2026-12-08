import 'package:idle_laboratory/core/utils/big_number.dart';

/// Compact prefs encoding for [BigNumber] (`mantissa`e`exponent`).
abstract final class BigNumberPrefsCodec {
  BigNumberPrefsCodec._();

  static BigNumber decode(String raw) {
    final parts = raw.split('e');
    return parts.length == 2
        ? BigNumber(double.parse(parts[0]), int.parse(parts[1]))
        : BigNumber.fromDouble(double.parse(raw));
  }

  static String encode(BigNumber value) => '${value.mantissa}e${value.exponent}';
}
