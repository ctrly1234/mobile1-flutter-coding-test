import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile1_flutter_coding_test/core/model/chat_room.dart';
import 'package:mobile1_flutter_coding_test/views/chat_room_list/chat_room_list_page_vm.dart';

class ChatRoomListPage extends ConsumerStatefulWidget {
  const ChatRoomListPage({super.key});
  @override
  ChatRoomListPageState createState() => ChatRoomListPageState();
}

class ChatRoomListPageState extends ConsumerState<ChatRoomListPage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pChatRoomListPageProvider);
    final notifier = ref.read(pChatRoomListPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Chats (${state.roomCount})'),
        actions: [
          IconButton(
            onPressed: notifier.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: state.rooms.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) => ListView.separated(
          itemCount: data.rooms.length,
          separatorBuilder: (_, __) => const Divider(height: 0),
          itemBuilder: (_, i) {
            final r = data.rooms[i];
            return ListTile(
              leading: CircleAvatar(
                radius: 24,
                foregroundImage: NetworkImage(r.thumbnailImage),
                onForegroundImageError: (_, __) {},
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.chat_bubble_outline),
              ),
              title: Text(r.roomName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (r.lastMessage.content.isNotEmpty)
                    Text(
                      r.lastMessage.content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDateTime(r.lastMessage.timestamp),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.outline),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => notifier.removeRoom(r.roomId),
              ),
              onTap: () {
                // TODO: 채팅방 상세로 이동 (필요 시 구현)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Open room: ${r.roomName}')),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final now = DateTime.now();
          final seed = now.millisecondsSinceEpoch;
          final newRoom = ChatRoom(
            roomId: 'room$seed',
            roomName: 'New Room',
            creator: 'user1',
            participants: const ['user1'],
            createdAt: now,
            lastMessage: ChatLastMessage(
              sender: 'user1',
              content: '방이 생성되었습니다.',
              timestamp: now,
            ),
            thumbnailImage: 'https://picsum.photos/seed/$seed/200/200',
          );
          notifier.addRoom(newRoom);
        },
        child: const Icon(Icons.add_comment),
      ),
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');
String _formatDateTime(DateTime dt) {
  final d = dt.toLocal();
  return '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';
}
