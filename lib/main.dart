import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile1_flutter_coding_test/views/chat_room_list/chat_room_list_page.dart';
import 'package:mobile1_flutter_coding_test/views/user_list/user_list_page.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo',
      theme: ThemeData(useMaterial3: true),
      home: const _HomeWithTabs(),
    );
  }
}

class _HomeWithTabs extends StatefulWidget {
  const _HomeWithTabs({Key? key}) : super(key: key);

  @override
  State<_HomeWithTabs> createState() => _HomeWithTabsState();
}

class _HomeWithTabsState extends State<_HomeWithTabs> {
  int _index = 0;                       // 0 = Users, 1 = Chats
  final _pages = const [UserListPage(), ChatRoomListPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],              // 현재 탭 화면
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chats',
          ),
        ],
      ),
    );
  }
}
