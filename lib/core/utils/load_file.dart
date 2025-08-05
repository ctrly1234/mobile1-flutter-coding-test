import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

typedef FromJson<T> = T Function(Map<String, dynamic> json);
typedef ToJson<T>   = Map<String, dynamic> Function(T data);

class LocalDataSource<T> {
  final String assetPath; // 초기 JSON (앱 번들)
  final String fileName;  // 문서 폴더 파일명
  final FromJson<T> fromJson;
  final ToJson<T> toJson;

  LocalDataSource({
    required this.assetPath,
    required this.fileName,
    required this.fromJson,
    required this.toJson,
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

  Future<T> load() async {
    final file = await _ensureLocalFile();
    final raw = await file.readAsString();
    final map = json.decode(raw) as Map<String, dynamic>;
    return fromJson(map);
    // 필요하면 여기서 리스트/맵 구조에 따라 파서 커스터마이즈 가능
  }

  Future<void> save(T data) async {
    final file = await _ensureLocalFile();
    final raw = json.encode(toJson(data));
    await file.writeAsString(raw);
  }
}
