class Utils {
  static String cleanFieldName(String fieldName) {
    return fieldName.replaceAll(RegExp(r'^[^\w.!#]+|[^\w.#]+$'), '');
  }

  static String lastSeenFromMilliseconds(dynamic milliseconds) {
    try {
      if (milliseconds == null || milliseconds.toString().isEmpty) {
        return "";
      }

      // If it's already a number, use it directly
      int ms;
      if (milliseconds is int) {
        ms = milliseconds;
      } else {
        // Try to parse the string to int
        ms = int.tryParse(milliseconds.toString()) ?? 0;
      }

      DateTime timestamp = DateTime.fromMillisecondsSinceEpoch(ms);
      Duration diff = DateTime.now().difference(timestamp);

      if (diff.inSeconds < 60) {
        return "Just now";
      } else if (diff.inMinutes < 60) {
        return "${diff.inMinutes} minutes";
      } else if (diff.inHours < 24) {
        return "${diff.inHours} hours";
      } else if (diff.inDays == 1) {
        return "Yesterday";
      } else {
        return "${diff.inDays} days";
      }
    } catch (e) {
      return "Invalid date";
    }
  }
}