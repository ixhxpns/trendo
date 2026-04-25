import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/constants/general_constants.dart';

final class StringToDateOnlyConverter extends JsonConverter<DateTime, String> {
  const StringToDateOnlyConverter();

  @override
  DateTime fromJson(String json) {
    try {
      final dt = DateTime.parse(json);
      return DateTime(dt.year, dt.month, dt.day);
    } catch (_) {
      return DateFormat(GeneralConstants.defaultDateFormat).parseStrict(json);
    }
  }

  @override
  String toJson(DateTime object) => DateFormat(GeneralConstants.defaultDateFormat).format(object);
}
