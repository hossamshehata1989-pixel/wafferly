/// Raised when a Book's time zone cannot be resolved exactly. The Drift
/// persistence coordinator raises it before any write (Owner decision D8).
final class UnsupportedTimeZoneException implements Exception {
  final String timeZoneId;

  const UnsupportedTimeZoneException(this.timeZoneId);

  @override
  String toString() =>
      'UnsupportedTimeZoneException: time zone "$timeZoneId" is not supported '
      'on the Drift path.';
}

/// Resolves the Book-local calendar date of a UTC instant (Owner decision D8:
/// the Book time zone is authoritative; the device time zone is never used).
abstract interface class BookTimeZoneResolver {
  /// Returns `YYYY-MM-DD` for [utcInstant] in [timeZoneId], or throws
  /// [UnsupportedTimeZoneException].
  String localDateOf(DateTime utcInstant, String timeZoneId);
}

/// Exact resolver for fixed-offset zones only: `UTC`, `Etc/UTC`, `Etc/GMT`
/// and `Etc/GMT+N` / `Etc/GMT-N` (IANA sign convention: `Etc/GMT-2` is
/// UTC+02:00). Every other zone, including zones with daylight saving time
/// such as `Africa/Cairo`, is rejected. Real IANA zone support is an open
/// item that needs a separate Owner dependency decision.
final class FixedOffsetTimeZoneResolver implements BookTimeZoneResolver {
  const FixedOffsetTimeZoneResolver();

  static final RegExp _etcGmt = RegExp(r'^Etc/GMT([+-])(0|[1-9]|1[0-4])$');

  /// The fixed UTC offset of [timeZoneId], or null when it is not supported.
  static Duration? offsetOf(String timeZoneId) {
    if (timeZoneId == 'UTC' ||
        timeZoneId == 'Etc/UTC' ||
        timeZoneId == 'Etc/GMT') {
      return Duration.zero;
    }
    final match = _etcGmt.firstMatch(timeZoneId);
    if (match == null) return null;
    final hours = int.parse(match.group(2)!);
    // IANA Etc/GMT signs are inverted: Etc/GMT+12 is UTC-12, Etc/GMT-14 is
    // UTC+14. The valid ranges are +0..+12 and -0..-14.
    if (match.group(1) == '+') {
      return hours > 12 ? null : Duration(hours: -hours);
    }
    return Duration(hours: hours);
  }

  @override
  String localDateOf(DateTime utcInstant, String timeZoneId) {
    if (!utcInstant.isUtc) {
      throw ArgumentError.value(utcInstant, 'utcInstant', 'must be UTC');
    }
    final offset = offsetOf(timeZoneId);
    if (offset == null) throw UnsupportedTimeZoneException(timeZoneId);
    final local = utcInstant.add(offset);
    String two(int value) => value.toString().padLeft(2, '0');
    return '${local.year.toString().padLeft(4, '0')}-'
        '${two(local.month)}-${two(local.day)}';
  }
}
