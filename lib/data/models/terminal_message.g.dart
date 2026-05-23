part of 'terminal_message.dart';

TerminalMessage _$TerminalMessageFromJson(Map<String, dynamic> json) =>
    TerminalMessage(
      type: json['type'] as String,
      data: json['data'] as String?,
      sessionId: json['sessionId'] as String?,
    );

Map<String, dynamic> _$TerminalMessageToJson(TerminalMessage instance) =>
    <String, dynamic>{
      'type': instance.type,
      'data': instance.data,
      'sessionId': instance.sessionId,
    };
