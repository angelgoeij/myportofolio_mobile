import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Portfolio project synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.title,
    required this.description,
    required this.year,
    required this.educationUrl,
    this.educationImageUrl = '',
    this.id,
    this.starredBy = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);
  
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String year;
  final String educationUrl;
  final bool starredBy;

  @JsonKey(defaultValue: '')
  final String educationImageUrl;

Education copyWith({
    bool? starredBy,
  }) {
    return Education(
      id: id,
      title: title,
      description: description,
      year: year,
      educationUrl: educationUrl,
      educationImageUrl: educationImageUrl,
      starredBy: starredBy ?? this.starredBy,
    );
  }
  
  Map<String, dynamic> toJson() => _$EducationToJson(this);
}