
import 'package:json_annotation/json_annotation.dart';
part 'chat_payload.g.dart';

@JsonSerializable(explicitToJson: true)
class ChatPayload {
  @JsonKey(name: 'messages', defaultValue: <Chat>[])
  final List<Chat> messages;

  const ChatPayload({required this.messages});

  factory ChatPayload.fromJson(Map<String, dynamic> json) =>
      _$ChatPayloadFromJson(json);

  Map<String, dynamic> toJson() => _$ChatPayloadToJson(this);
}

@JsonSerializable(explicitToJson: true)
class Chat {
  final String roomId;
  final String messageId;
  final String sender;
  final String content;
  final String timestamp;

  const Chat({
    required this.roomId,
    required this.messageId,
    required this.sender,
    required this.content,
    required this.timestamp,
  });

  factory Chat.fromJson(Map<String, dynamic> json) =>
      _$ChatFromJson(json);

  Map<String, dynamic> toJson() => _$ChatToJson(this);
}