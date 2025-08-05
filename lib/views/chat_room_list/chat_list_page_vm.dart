import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile1_flutter_coding_test/core/utils/load_file.dart';

import 'package:mobile1_flutter_coding_test/core/model/chat_payload.dart';
import 'package:mobile1_flutter_coding_test/core/model/chat_payload_repository.dart';

// 방 리스트(lastMessage) 갱신
import 'package:mobile1_flutter_coding_test/core/model/chat_room.dart';
import 'package:mobile1_flutter_coding_test/views/chat_room_list/chat_room_list_page_vm.dart';

final pChatListPageProvider =
NotifierProvider.autoDispose<ChatListPageNotifier, ChatListPageState>(
  ChatListPageNotifier.new,
);

class ChatListPageNotifier extends AutoDisposeNotifier<ChatListPageState> {
  late final ChatPayloadRepository _repo;

  @override
  ChatListPageState build() {
    _repo = ChatPayloadRepository(
      LocalDataSource<ChatPayload>(
        assetPath: 'assets/data/chat.json',
        fileName:  'chat.json',
        fromJson:  ChatPayload.fromJson,
        toJson:    (p) => p.toJson(),
      ),
    );
    return const ChatListPageState();
  }

  Future<void> init(String roomId) async {
    if (state.roomId == roomId && state.messages is AsyncData) return;
    state = state.copyWith(roomId: roomId);
    await _load();
  }

  Future<void> _load() async {
    final roomId = state.roomId;
    if (roomId == null) return;

    state = state.copyWith(messages: const AsyncLoading());
    try {
      final payload = await _repo.load();
      final filtered = payload.messages
          .where((m) => m.roomId == roomId)
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

      state = state.copyWith(messages: AsyncData(filtered));
    } catch (e, st) {
      state = state.copyWith(messages: AsyncError(e, st));
    }
  }

  void setInput(String value) {
    state = state.copyWith(input: value);
  }

  Future<void> send() async {
    final roomId = state.roomId;
    final content = state.input.trim();
    if (roomId == null || content.isEmpty) return;

    try {
      final all = await _repo.load();
      final nextId = _nextMessageId(all.messages);

      final now = DateTime.now().toUtc().toIso8601String();
      final newMessage = Chat(
        roomId: roomId,
        messageId: nextId,
        sender: 'user99',
        content: content,
        timestamp: now,
      );

      final current = state.messages.valueOrNull ?? const <Chat>[];
      final nextList = [newMessage, ...current];
      state = state.copyWith(messages: AsyncData(nextList), input: '');

      final updated = ChatPayload(messages: [...all.messages, newMessage]);
      await _repo.save(updated);

      final last = ChatLastMessage(
        sender: 'user99',
        timestamp: DateTime.now().toUtc(), content: content,
      );
      await ref
          .read(pChatRoomListPageProvider.notifier)
          .updateLastMessage(roomId, last);
    } catch (e, st) {
      state = state.copyWith(messages: AsyncError(e, st));
    }
  }

  String _nextMessageId(List<Chat> messages) {
    int maxN = 0;
    for (final m in messages) {
      final id = m.messageId;
      final match = RegExp(r'^msg(\d+)$').firstMatch(id);
      if (match != null) {
        final n = int.tryParse(match.group(1)!) ?? 0;
        if (n > maxN) maxN = n;
      }
    }
    return 'msg${maxN + 1}';
  }

  Future<void> refresh() => _load();
}

class ChatListPageState extends Equatable {
  final String? roomId;
  final String input;
  final AsyncValue<List<Chat>> messages;

  const ChatListPageState({
    this.roomId,
    this.input = '',
    this.messages = const AsyncValue.loading(),
  });

  ChatListPageState copyWith({
    String? roomId,
    String? input,
    AsyncValue<List<Chat>>? messages,
  }) =>
      ChatListPageState(
        roomId: roomId ?? this.roomId,
        input: input ?? this.input,
        messages: messages ?? this.messages,
      );

  @override
  List<Object?> get props => [roomId, input, messages];
}
