import 'package:json_annotation/json_annotation.dart';

part 'studio_info.g.dart';

@JsonSerializable()
class StudioInfo {
  final String name;
  final String status;
  final String machine;

  StudioInfo({
    required this.name,
    required this.status,
    required this.machine,
  });

  factory StudioInfo.fromJson(Map<String, dynamic> json) => _$StudioInfoFromJson(json);
  Map<String, dynamic> toJson() => _$StudioInfoToJson(this);
}
