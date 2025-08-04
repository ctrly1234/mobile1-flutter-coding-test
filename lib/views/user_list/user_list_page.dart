
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile1_flutter_coding_test/core/model/users.dart';
import 'package:mobile1_flutter_coding_test/views/user_list/user_detail_page.dart';
import 'package:mobile1_flutter_coding_test/views/user_list/user_list_page_vm.dart';

class UserListPage extends ConsumerStatefulWidget{
  const UserListPage({super.key});
  @override
  UserListPageState createState() => UserListPageState();
}

class UserListPageState extends ConsumerState<UserListPage> {

  @override
  void initState(){
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pUserListPageProvider);
    final notifier = ref.read(pUserListPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Users (${state.userCount})'),
        actions: [
          IconButton(onPressed: notifier.refresh, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: state.users.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) => ListView.builder(
          itemCount: data.users.length,
          itemBuilder: (_, i) {
            final u = data.users[i];
            return ListTile(
              leading: CircleAvatar(
                radius: 24,
                foregroundImage: NetworkImage(u.profilePicture),
                onForegroundImageError: (_, __) {},
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                child: const Icon(Icons.person_outline), // 또는 Icons.account_circle
              ),
              title: Text(u.name),
              subtitle: Text('${u.status.name} • ${u.role.name}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => notifier.removeUser(u.userId),
              ),
              onTap: () async {
                final updated = await Navigator.push<User?>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserDetailPage(user: u),
                  ),
                );
                if (updated != null) {
                  ref
                      .read(pUserListPageProvider.notifier)
                      .updateUser(updated);
                }
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final newUser = User(
            userId: 'user${DateTime.now().millisecondsSinceEpoch}',
            name: 'New User',
            email: 'new.user@example.com',
            profilePicture:
            'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/200/200',
            status: UserStatus.away,
            role: UserRole.member,
          );
          notifier.addUser(newUser);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}