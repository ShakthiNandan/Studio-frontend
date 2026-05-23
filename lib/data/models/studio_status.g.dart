part of 'studio_status.dart';

StudioStatus _$StudioStatusFromJson(Map<String, dynamic> json) => StudioStatus(
      status: json['status'] as String,
      machine: json['machine'] as String,
      error: json['error'] as String?,
    );

Map<String, dynamic> _$StudioStatusToJson(StudioStatus instance) =>
    <String, dynamic>{
      'status': instance.status,
      'machine': instance.machine,
      'error': instance.error,
    };
