import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

class TimeUtils {
  TimeUtils._();

  static String formatUpdatedAgo(DateTime updatedAt, AppLocalizations l10n) {
    final diff = DateTime.now().difference(updatedAt);
    if (diff.inSeconds < 60) {
      return l10n.justNow;
    }
    if (diff.inMinutes < 60) {
      return l10n.minsAgo(diff.inMinutes);
    }
    if (diff.inHours < 24) {
      return l10n.hoursAgo(diff.inHours);
    }
    return l10n.daysAgo(diff.inDays);
  }

  static String formatCountdown(Duration remaining) {
    if (remaining.isNegative || remaining.inSeconds <= 0) {
      return '00:00:00';
    }
    final hours = remaining.inHours.toString().padLeft(2, '0');
    final minutes = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  static String formatTimeOfDay(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  static String formatShortDateTime(DateTime dateTime) {
    return DateFormat('dd MMM, hh:mm a').format(dateTime);
  }
}
