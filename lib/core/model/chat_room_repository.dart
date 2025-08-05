import 'package:mobile1_flutter_coding_test/core/model/chat_room.dart';
import 'package:mobile1_flutter_coding_test/core/utils/load_file.dart';

class ChatRoomRepository {
  final LocalDataSource<ChatRooms> ds;
  const ChatRoomRepository(this.ds);

  Future<ChatRooms> load() => ds.load();
  Future<void> save(ChatRooms data) => ds.save(data);
}