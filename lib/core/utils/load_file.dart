import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:mobile1_flutter_coding_test/core/model/users.dart';

class LocalDataSource {
  final String assetPath; // 앱 번들 내 초기 JSON
  final String fileName;  // 문서 폴더 파일명
  const LocalDataSource({
    this.assetPath = 'assets/data/users.json',
    this.fileName = 'users.json',
  });

  Future<File> _ensureLocalFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    if (!await file.exists()) {
      final raw = await rootBundle.loadString(assetPath);
      await file.writeAsString(raw);
    }
    return file;
  }

  Future<Users> load() async {
    final file = await _ensureLocalFile();
    final raw = await file.readAsString();
    final map = json.decode(raw) as Map<String, dynamic>;
    return Users.fromJson(map);
  }

  Future<void> save(Users users) async {
    final file = await _ensureLocalFile();
    final raw = json.encode(users.toJson());
    await file.writeAsString(raw);
  }
}
