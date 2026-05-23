part of 'studio_info.dart';

StudioInfo _$StudioInfoFromJson(Map<String, dynamic> json) => StudioInfo(
      name: json['name'] as String,
      status: json['status'] as String,
      machine: json['machine'] as String,
    );

Map<String, dynamic> _$StudioInfoToJson(StudioInfo instance) =>
    <String, dynamic>{
      'name': instance.name,
      'status': instance.status,
      'machine': instance.machine,
    };
