import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile1_flutter_coding_test/core/model/users_repository.dart';
import 'package:mobile1_flutter_coding_test/core/model/users.dart';
import 'package:mobile1_flutter_coding_test/core/utils/load_file.dart';

final pUserDetailPageProvider = NotifierProvider.autoDispose<
    UserDetailPageNotifier, UserDetailPageState>(
  UserDetailPageNotifier.new,
);

class UserDetailPageNotifier
    extends AutoDisposeNotifier<UserDetailPageState> {
  late final UsersRepository _repo;

  @override
  UserDetailPageState build() {
    _repo = UsersRepository(
      LocalDataSource<Users>(
        assetPath: 'assets/data/users.json',
        fileName:  'users.json',
        fromJson:  Users.fromJson,
        toJson:    (u) => u.toJson(),
      ),
    );

    return const UserDetailPageState();
  }


  Future<void> updateUser(User updated) async {
    // Optimistic UI 업데이트
    state = state.copyWith(user: AsyncData(updated));

    try {
      final data = await _repo.load();
      final list = [
        for (final u in data.users) u.userId == updated.userId ? updated : u,
      ];
      final newData = Users(users: list);
      await _repo.save(newData);
    } catch (e, st) {
      state = state.copyWith(user: AsyncError(e, st));
    }
  }

  Future<void> load(String userId) async {
    state = state.copyWith(user: const AsyncLoading());
    try {
      final data = await _repo.load();
      final target =
      data.users.firstWhere((u) => u.userId == userId, orElse: () => throw Exception('User not found'));
      state = state.copyWith(user: AsyncData(target));
    } catch (e, st) {
      state = state.copyWith(user: AsyncError(e, st));
    }
  }

  Color statusColor(BuildContext context, UserStatus status) {
    switch (status) {
      case UserStatus.online:
        return Colors.green;
      case UserStatus.away:
        return Colors.orange;
      case UserStatus.doNotDisturb:
        return Colors.red;
      case UserStatus.offline:
      default:
        return Theme.of(context).colorScheme.outline;
    }
  }
}

class UserDetailPageState extends Equatable {
  final AsyncValue<User> user;

  const UserDetailPageState({this.user = const AsyncValue.loading()});

  UserDetailPageState copyWith({AsyncValue<User>? user}) =>
      UserDetailPageState(user: user ?? this.user);

  @override
  List<Object?> get props => [user];
}
