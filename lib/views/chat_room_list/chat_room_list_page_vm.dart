import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile1_flutter_coding_test/core/model/chat_room.dart';
import 'package:mobile1_flutter_coding_test/core/model/chat_room_repository.dart';
import 'package:mobile1_flutter_coding_test/core/utils/load_file.dart';

/// ChatRoom 리스트 Provider
final pChatRoomListPageProvider =
NotifierProvider.autoDispose<ChatRoomListPageNotifier, ChatRoomListPageState>(
  ChatRoomListPageNotifier.new,
);

class ChatRoomListPageNotifier extends AutoDisposeNotifier<ChatRoomListPageState> {
  late final ChatRoomRepository _repo;

  @override
  ChatRoomListPageState build() {
    _repo = ChatRoomRepository(
      LocalDataSource<ChatRooms>(
        assetPath: 'assets/data/chat_rooms.json',
        fileName:  'chat_rooms.json',
        fromJson:  ChatRooms.fromJson,
        toJson:    (c) => c.toJson(),
      ),
    );
    Future.microtask(_load);
    return const ChatRoomListPageState();
  }

  Future<void> _load() async {
    state = state.copyWith(rooms: const AsyncLoading());
    try {
      final data = await _repo.load();
      state = state.copyWith(
        rooms: AsyncData(data),
        roomCount: data.rooms.length,
      );
    } catch (e, st) {
      state = state.copyWith(rooms: AsyncError(e, st));
    }
  }

  Future<void> refresh() => _load();

  Future<void> addRoom(ChatRoom room) async {
    final current = state.rooms.valueOrNull ?? const ChatRooms(rooms: []);
    final updated = ChatRooms(rooms: [...current.rooms, room]);
    await _save(updated);
  }

  Future<void> updateRoom(ChatRoom room) async {
    final current = state.rooms.valueOrNull ?? const ChatRooms(rooms: []);
    final list = [
      for (final x in current.rooms) if (x.roomId == room.roomId) room else x,
    ];
    await _save(ChatRooms(rooms: list));
  }

  Future<void> removeRoom(String roomId) async {
    final current = state.rooms.valueOrNull ?? const ChatRooms(rooms: []);
    final list = current.rooms.where((x) => x.roomId != roomId).toList();
    await _save(ChatRooms(rooms: list));
  }

  Future<void> updateLastMessage(String roomId, ChatLastMessage msg) async {
    final current = state.rooms.valueOrNull ?? const ChatRooms(rooms: []);
    final list = current.rooms.map((r) {
      if (r.roomId == roomId) {
        return ChatRoom(
          roomId: r.roomId,
          roomName: r.roomName,
          creator: r.creator,
          participants: r.participants,
          createdAt: r.createdAt,
          lastMessage: msg,
          thumbnailImage: r.thumbnailImage,
        );
      }
      return r;
    }).toList();
    await _save(ChatRooms(rooms: list));
  }

  Future<void> _save(ChatRooms updated) async {
    state = state.copyWith(rooms: AsyncData(updated), roomCount: updated.rooms.length);
    try {
      await _repo.save(updated);
    } catch (e, st) {
      state = state.copyWith(rooms: AsyncError(e, st));
    }
  }
}

class ChatRoomListPageState extends Equatable {
  final int roomCount;
  final AsyncValue<ChatRooms> rooms;

  const ChatRoomListPageState({
    this.roomCount = 0,
    this.rooms = const AsyncValue.loading(),
  });

  ChatRoomListPageState copyWith({
    int? roomCount,
    AsyncValue<ChatRooms>? rooms,
  }) =>
      ChatRoomListPageState(
        roomCount: roomCount ?? this.roomCount,
        rooms: rooms ?? this.rooms,
      );

  @override
  List<Object?> get props => [roomCount, rooms];
}