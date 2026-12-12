import 'package:phone_numbers_parser/phone_numbers_parser.dart';

abstract final class PhoneNumberUtils {
  static String? toE164(String value, {required String countryCode}) {
    final input = value.trim();

    if (input.isEmpty) return null;

    if (!RegExp(r'^\+?[0-9\s()-]+$').hasMatch(input)) {
      return null;
    }

    try {
      final isoCode = IsoCode.fromJson(countryCode.toUpperCase());

      final phoneNumber = input.startsWith('+')
          ? PhoneNumber.parse(input)
          : PhoneNumber.parse(
              input,
              callerCountry: isoCode,
              destinationCountry: isoCode,
            );

      if (phoneNumber.isoCode != isoCode || !phoneNumber.isValid()) {
        return null;
      }

      final normalized = '+${phoneNumber.countryCode}${phoneNumber.nsn}';

      if (!RegExp(r'^\+[1-9][0-9]{1,14}$').hasMatch(normalized)) {
        return null;
      }

      return normalized;
    } on Exception {
      return null;
    }
  }

  static bool isValid(String value, {required String countryCode}) {
    return toE164(value, countryCode: countryCode) != null;
  }
}
