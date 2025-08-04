import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile1_flutter_coding_test/core/model/users.dart';
import 'package:mobile1_flutter_coding_test/views/user_list/user_detail_page_vm.dart';

/// 상세 화면 (Stateful + Provider 연동)
/// 전달된 **User 객체**의 `userId`로 최신 정보를 Provider에서 로드해 사용.
class UserDetailPage extends ConsumerStatefulWidget {
  final User user;

  const UserDetailPage({Key? key, required this.user}) : super(key: key);

  @override
  UseerDetailpageUiState createState() => UseerDetailpageUiState();
}

class UseerDetailpageUiState extends ConsumerState<UserDetailPage> {
  TextEditingController? _nameCtr;
  TextEditingController? _emailCtr;
  late UserStatus _selectedStatus;

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Provider 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pUserDetailPageProvider.notifier).load(widget.user.userId);
    });
    _nameCtr = TextEditingController(text: widget.user.name);
    _emailCtr = TextEditingController(text: widget.user.email);
    _selectedStatus = widget.user.status;
    _initialized = true;
  }
  @override
  void dispose() {
    _nameCtr?.dispose();
    _emailCtr?.dispose();
    super.dispose();
  }

  void _save(User original) {
    final updated = User(
      userId: original.userId,
      name: _nameCtr!.text.trim(),
      email: _emailCtr!.text.trim(),
      profilePicture: original.profilePicture,
      status: _selectedStatus,
      role: original.role,
    );
    ref.read(pUserDetailPageProvider.notifier).updateUser(updated);
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pUserDetailPageProvider);

    return state.user.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('$e')),
      ),
      data: (user) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('User Detail'),
            actions: [
              IconButton(
                tooltip: '저장',
                icon: const Icon(Icons.save),
                onPressed: () => _save(user),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 64,
                  foregroundImage: NetworkImage(user.profilePicture),
                  onForegroundImageError: (_, __) {},
                  backgroundColor:
                  Theme.of(context).colorScheme.surfaceVariant,
                ),
                const SizedBox(height: 24),

                // 이름
                TextFormField(
                  controller: _nameCtr,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // 이메일
                TextFormField(
                  controller: _emailCtr,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                // 상태 선택
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<UserStatus>(
                      isExpanded: true,
                      value: _selectedStatus,
                      items: UserStatus.values
                          .where((e) => e != UserStatus.unknown)
                          .map(
                            (status) => DropdownMenuItem(
                          value: status,
                          child: Row(
                            children: [
                              Icon(Icons.circle,
                                  color:
                                  ref.read(pUserDetailPageProvider.notifier).statusColor(context, status),
                                  size: 12),
                              const SizedBox(width: 8),
                              Text(status.name),
                            ],
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (val) => setState(() {
                        if (val != null) _selectedStatus = val;
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 역할(읽기 전용)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: const Text('Role'),
                    subtitle: Text(user.role.name),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
