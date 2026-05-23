import 'package:json_annotation/json_annotation.dart';

part 'terminal_message.g.dart';

@JsonSerializable()
class TerminalMessage {
  final String type;
  final String? data;
  final String? sessionId;

  TerminalMessage({
    required this.type,
    this.data,
    this.sessionId,
  });

  factory TerminalMessage.fromJson(Map<String, dynamic> json) => _$TerminalMessageFromJson(json);
  Map<String, dynamic> toJson() => _$TerminalMessageToJson(this);
}
