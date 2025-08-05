// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatPayload _$ChatPayloadFromJson(Map<String, dynamic> json) => ChatPayload(
      messages: (json['messages'] as List<dynamic>?)
              ?.map((e) => Chat.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$ChatPayloadToJson(ChatPayload instance) =>
    <String, dynamic>{
      'messages': instance.messages.map((e) => e.toJson()).toList(),
    };

Chat _$ChatFromJson(Map<String, dynamic> json) => Chat(
      roomId: json['roomId'] as String,
      messageId: json['messageId'] as String,
      sender: json['sender'] as String,
      content: json['content'] as String,
      timestamp: json['timestamp'] as String,
    );

Map<String, dynamic> _$ChatToJson(Chat instance) => <String, dynamic>{
      'roomId': instance.roomId,
      'messageId': instance.messageId,
      'sender': instance.sender,
      'content': instance.content,
      'timestamp': instance.timestamp,
    };
