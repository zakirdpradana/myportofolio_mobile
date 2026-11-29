import 'package:json_annotation/json_annotation.dart';
part 'education.g.dart';

String? _dateToJson(DateTime? date) {
  if (date == null) return null;
  return date.toIso8601String().split('T').first;
}

DateTime? _dateFromJson(String? date) {
  if (date == null || date.isEmpty) return null;
  return DateTime.parse(date);
}

DateTime _requiredDateFromJson(String date) => DateTime.parse(date);

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.institutionName,
    required this.description,
    this.thumbnail = '',
    required this.startedAt,
    this.endedAt,
    this.isOngoing = true,    
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String institutionName;
  final String description;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  @JsonKey(toJson: _dateToJson, fromJson: _requiredDateFromJson)
  final DateTime startedAt;

  @JsonKey(toJson: _dateToJson, fromJson: _dateFromJson)
  final DateTime? endedAt;

  @JsonKey(includeToJson: false, defaultValue: true)
  final bool isOngoing;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}