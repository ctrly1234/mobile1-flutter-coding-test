import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile1_flutter_coding_test/core/model/chat_payload.dart';
import 'package:mobile1_flutter_coding_test/views/chat_room_list/chat_list_page_vm.dart';

class ChatListPage extends ConsumerStatefulWidget {
  final String roomId;
  final String? roomName;
  const ChatListPage({super.key, required this.roomId, this.roomName});

  @override
  ConsumerState<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends ConsumerState<ChatListPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pChatListPageProvider.notifier).init(widget.roomId);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pChatListPageProvider);

    // 입력 바인딩
    final input = state.input;
    if (_controller.text != input) {
      _controller.value = _controller.value.copyWith(
        text: input,
        selection: TextSelection.collapsed(offset: input.length),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.roomName ?? 'Room: ${widget.roomId}')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: state.messages.when(
                data: (messagesDesc) {
                  // 이미 내림차순(최신 상단). reverse=false 그대로.
                  return ListView.separated(
                    controller: _scroll,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: messagesDesc.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final m = messagesDesc[index];
                      final mine = m.sender == 'user99';
                      return _MessageBubble(message: m, mine: mine);
                    },
                  );
                },
                loading: () =>
                const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('에러: $e')),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: (v) =>
                          ref.read(pChatListPageProvider.notifier).setInput(v),
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: '메시지 입력…',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _send() async {
    await ref.read(pChatListPageProvider.notifier).send();

    // 최신이 상단이라 굳이 스크롤 변경 불필요하나,
    // 입력 후 리스트 상단을 보여주고 싶다면:
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0, // 상단으로
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
      );
    }
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.mine});
  final Chat message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final radius = const Radius.circular(12);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisAlignment:
        mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: mine
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.only(
                  topLeft: radius,
                  topRight: radius,
                  bottomLeft: mine ? radius : Radius.zero,
                  bottomRight: mine ? Radius.zero : radius,
                ),
              ),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment:
                  mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(message.content),
                    const SizedBox(height: 4),
                    Text(
                      _hhmm(message.timestamp),
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _hhmm(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}';
    } catch (_) {
      return '';
    }
  }
}
