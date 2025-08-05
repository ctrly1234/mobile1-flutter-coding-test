import 'package:mobile1_flutter_coding_test/core/model/users.dart';
import 'package:mobile1_flutter_coding_test/core/utils/load_file.dart';

class UsersRepository {
  final LocalDataSource<Users> ds;
  const UsersRepository(this.ds);

  Future<Users> load() => ds.load();
  Future<void> save(Users data) => ds.save(data);
}