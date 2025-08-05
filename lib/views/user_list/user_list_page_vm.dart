import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile1_flutter_coding_test/core/model/users_repository.dart';
import 'package:mobile1_flutter_coding_test/core/model/users.dart';
import 'package:mobile1_flutter_coding_test/core/utils/load_file.dart';

final pUserListPageProvider =
NotifierProvider.autoDispose<UserListPageNotifier, UserListPageState>(
    UserListPageNotifier.new);

class UserListPageNotifier extends AutoDisposeNotifier<UserListPageState> {
  late final UsersRepository _repo;

  @override
  UserListPageState build() {
    _repo = UsersRepository(
      LocalDataSource<Users>(
        assetPath: 'assets/data/users.json',
        fileName:  'users.json',
        fromJson:  Users.fromJson,
        toJson:    (u) => u.toJson(),
      ),
    );
    Future.microtask(_load);
    return const UserListPageState();
  }

  Future<void> _load() async {
    state = state.copyWith(users: const AsyncLoading());
    try {
      final data = await _repo.load();
      state = state.copyWith(
        users: AsyncData(data),
        userCount: data.users.length,
      );
    } catch (e, st) {
      state = state.copyWith(users: AsyncError(e, st));
    }
  }

  Future<void> refresh() => _load();

  Future<void> addUser(User u) async {
    final current = state.users.valueOrNull ?? const Users(users: []);
    final updated = Users(users: [...current.users, u]);
    await _save(updated);
  }

  Future<void> updateUser(User u) async {
    final current = state.users.valueOrNull ?? const Users(users: []);
    final list = [
      for (final x in current.users) if (x.userId == u.userId) u else x,
    ];
    await _save(Users(users: list));
  }

  Future<void> removeUser(String userId) async {
    final current = state.users.valueOrNull ?? const Users(users: []);
    final list = current.users.where((x) => x.userId != userId).toList();
    await _save(Users(users: list));
  }

  Future<void> _save(Users updated) async {
    state = state.copyWith(users: AsyncData(updated), userCount: updated.users.length);
    try {
      await _repo.save(updated);
    } catch (e, st) {
      state = state.copyWith(users: AsyncError(e, st));
    }
  }
}

class UserListPageState extends Equatable {
  final int userCount;
  final AsyncValue<Users> users;

  const UserListPageState({
    this.userCount = 0,
    this.users = const AsyncValue.loading(),
  });

  UserListPageState copyWith({
    int? userCount,
    AsyncValue<Users>? users,
  }) =>
      UserListPageState(
        userCount: userCount ?? this.userCount,
        users: users ?? this.users,
      );

  @override
  List<Object?> get props => [userCount, users];
}
