import 'package:json_annotation/json_annotation.dart';

part 'studio_status.g.dart';

@JsonSerializable()
class StudioStatus {
  final String status;
  final String machine;
  final String? error;

  StudioStatus({
    required this.status,
    required this.machine,
    this.error,
  });

  factory StudioStatus.fromJson(Map<String, dynamic> json) => _$StudioStatusFromJson(json);
  Map<String, dynamic> toJson() => _$StudioStatusToJson(this);
}
