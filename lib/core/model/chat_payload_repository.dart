


import 'package:mobile1_flutter_coding_test/core/model/chat_payload.dart';
import 'package:mobile1_flutter_coding_test/core/utils/load_file.dart';

class ChatPayloadRepository {
  final LocalDataSource<ChatPayload> ds;
  const ChatPayloadRepository(this.ds);

  Future<ChatPayload> load() => ds.load();
  Future<void> save(ChatPayload data) => ds.save(data);
}