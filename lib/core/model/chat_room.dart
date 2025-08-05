import 'package:json_annotation/json_annotation.dart';
part 'chat_room.g.dart';

@JsonSerializable(explicitToJson: true)
class ChatRooms {
  @JsonKey(name: 'chatRooms', defaultValue: <ChatRoom>[])
  final List<ChatRoom> rooms;

  const ChatRooms({required this.rooms});

  factory ChatRooms.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomsFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomsToJson(this);
}

@JsonSerializable(explicitToJson: true)
class ChatRoom {
  final String roomId;
  final String roomName;
  final String creator;

  @JsonKey(defaultValue: <String>[])
  final List<String> participants;

  final DateTime createdAt;
  final ChatLastMessage lastMessage;
  final String thumbnailImage;

  const ChatRoom({
    required this.roomId,
    required this.roomName,
    required this.creator,
    required this.participants,
    required this.createdAt,
    required this.lastMessage,
    required this.thumbnailImage,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomToJson(this);
}

@JsonSerializable()
class ChatLastMessage {
  final String sender;
  final String content;
  final DateTime timestamp;

  const ChatLastMessage({
    required this.sender,
    required this.content,
    required this.timestamp,
  });

  factory ChatLastMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatLastMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatLastMessageToJson(this);
}
