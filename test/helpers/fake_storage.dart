import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// In-memory replacement for FlutterSecureStorage.
/// Only read, write and delete are supported, which is all the app uses.
class FakeSecureStorage implements FlutterSecureStorage {
  final Map<String, String> data = {};

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final args = invocation.namedArguments;
    switch (invocation.memberName) {
      case #write:
        data[args[#key] as String] = args[#value] as String;
        return Future<void>.value();
      case #read:
        return Future<String?>.value(data[args[#key] as String]);
      case #delete:
        data.remove(args[#key] as String);
        return Future<void>.value();
    }
    return super.noSuchMethod(invocation);
  }
}
