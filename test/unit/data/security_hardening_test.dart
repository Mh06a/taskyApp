import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tasky/core/enums/auth_error_code.dart';
import 'package:tasky/core/enums/guest_data_merge_strategy.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/data/datasources/local/auth_local_data_source_impl.dart';
import 'package:tasky/data/datasources/local/avatar_storage_data_source.dart';
import 'package:tasky/data/datasources/remote/auth_remote_data_source.dart';
import 'package:tasky/data/models/app_settings_model.dart';
import 'package:tasky/data/models/user_model.dart';
import 'package:tasky/data/services/database_service.dart';
import 'package:tasky/data/services/preferences_manager.dart';
import 'package:tasky/data/services/secure_session_storage.dart';
import 'package:tasky/data/services/supabase_service.dart';

const _key = 'sb-abc-auth-token';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SecureSessionStorage', () {
    test('uses the key of the default supabase_flutter storage', () {
      expect(
        SecureSessionStorage.defaultKeyFor('https://abc.supabase.co'),
        _key,
      );
    });

    test('moves a plain-text session and removes the original', () async {
      SharedPreferences.setMockInitialValues({_key: 'session'});
      FlutterSecureStorage.setMockInitialValues({});
      final storage = SecureSessionStorage(sessionKey: _key);
      await storage.initialize();

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString(_key), isNull);
      expect(await storage.accessToken(), 'session');
    });

    test('ignores a keychain session left by a previous install', () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({_key: 'stale'});
      final storage = SecureSessionStorage(sessionKey: _key);
      await storage.initialize();

      expect(await storage.hasAccessToken(), isFalse);
      expect(await const FlutterSecureStorage().read(key: _key), isNull);
    });

    test('keeps a session across restarts until it is removed', () async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final first = SecureSessionStorage(sessionKey: _key);
      await first.initialize();
      await first.persistSession('session');

      final second = SecureSessionStorage(sessionKey: _key);
      await second.initialize();
      expect(await second.accessToken(), 'session');

      await second.removePersistedSession();
      expect(await second.accessToken(), isNull);
    });
  });

  test('Supabase rejects secret keys and unencrypted URLs', () {
    String jwt(String role) =>
        'h.${base64Url.encode(utf8.encode('{"role":"$role"}'))}.s';
    bool safe(String url, String key) =>
        SupabaseService.isSafeConfiguration(url: url, key: key);
    const url = 'https://abc.supabase.co';

    expect(safe(url, 'sb_publishable_x'), isTrue);
    expect(safe(url, jwt('anon')), isTrue);
    expect(safe('http://10.0.2.2:54321', 'sb_publishable_x'), isTrue);
    expect(safe(url, 'sb_secret_x'), isFalse);
    expect(safe(url, jwt('service_role')), isFalse);
    expect(safe('http://abc.supabase.co', 'sb_publishable_x'), isFalse);
  });

  test('the old device-wide sync switch opts nobody in', () {
    expect(
      AppSettingsModel.fromJson({'autoSyncEnabled': true}).autoSyncUserIds,
      isEmpty,
    );
    final saved = const AppSettingsModel(autoSyncUserIds: {'a'}).toJson();
    final restored = AppSettingsModel.fromJson(
      jsonDecode(jsonEncode(saved)) as Map<String, dynamic>,
    );
    expect(restored.autoSyncUserIds, {'a'});
  });

  test('avatars lose their metadata and are scaled down', () async {
    final source = _withText(await _png(1024, 512), 'GPS=24.7136,46.6753');
    expect(latin1.decode(source), contains('GPS='));

    final result = await AvatarStorageDataSource.reencodeWithoutMetadata(
      source,
    );
    expect(latin1.decode(result), isNot(contains('GPS=')));

    final codec = await ui.instantiateImageCodec(result);
    final image = (await codec.getNextFrame()).image;
    expect((image.width, image.height), (512, 256));
  });

  test('a file that is not an image is rejected', () {
    expect(
      AvatarStorageDataSource.reencodeWithoutMetadata(
        Uint8List.fromList(utf8.encode('not an image')),
      ),
      throwsA(isA<StorageException>()),
    );
  });

  group('auth operations', () {
    late DatabaseService database;
    late _FakeRemote remote;
    late AuthLocalDataSourceImpl auth;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      database = DatabaseService(path: inMemoryDatabasePath);
      remote = _FakeRemote();
      auth = AuthLocalDataSourceImpl(
        await PreferencesManager.create(),
        database,
        remote,
      );
      final db = await database.database;
      for (final (id, deleted) in [('visible', 0), ('deleted', 1)]) {
        await db.insert('tasks', {
          'id': id,
          'user_id': 'guest',
          'title': id,
          'created_at': 1,
          'updated_at': 1,
          'is_deleted': deleted,
        });
        await db.insert('task_occurrences', {
          'id': 'occurrence_$id',
          'parent_task_id': id,
          'user_id': 'guest',
          'occurrence_date': 1,
          'updated_at': 1,
        });
      }
    });

    tearDown(() => database.close());

    Future<List<Object?>> ownedBy(String table, String userId) async {
      final db = await database.database;
      final rows = await db.query(
        table,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      return [for (final row in rows) row['id']];
    }

    test('importing never moves deleted guest tasks', () async {
      await auth.signInWithEmail(
        email: 'b@example.com',
        password: 'password',
        guestDataStrategy: GuestDataMergeStrategy.merge,
      );

      expect(await ownedBy('tasks', 'account'), ['visible']);
      expect(await ownedBy('task_occurrences', 'account'), [
        'occurrence_visible',
      ]);
      expect(await ownedBy('tasks', 'guest'), ['deleted']);
    });

    test('keepSeparate moves nothing', () async {
      await auth.signInWithEmail(
        email: 'b@example.com',
        password: 'password',
        guestDataStrategy: GuestDataMergeStrategy.keepSeparate,
      );
      expect(await ownedBy('tasks', 'account'), isEmpty);
    });

    test('a failed sign-out everywhere keeps this device signed in', () async {
      remote
        ..signedIn = true
        ..failOthers = true;

      await expectLater(
        auth.signOut(everywhere: true),
        throwsA(isA<NetworkException>()),
      );
      expect(remote.signedIn, isTrue);

      remote.failOthers = false;
      await auth.signOut(everywhere: true);
      expect(remote.signedIn, isFalse);
    });

    test('a failed account deletion keeps the user signed in', () async {
      remote
        ..signedIn = true
        ..failDelete = true;
      await expectLater(auth.deleteAccount(), throwsA(isA<AuthException>()));
      expect((await auth.getCurrentUser())!.isGuest, isFalse);
    });
  });
}

class _FakeRemote implements AuthRemoteDataSource {
  bool signedIn = false;
  bool failOthers = false;
  bool failDelete = false;

  final _user = UserModel(
    id: 'account',
    email: 'b@example.com',
    isGuest: false,
    createdAt: DateTime(2026),
  );

  @override
  bool get isConfigured => true;
  @override
  UserModel? getCurrentUser() => signedIn ? _user : null;
  @override
  Stream<UserModel?> watchAuthState() => const Stream.empty();
  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signedIn = true;
    return _user;
  }

  @override
  Future<({UserModel user, bool isPendingConfirmation})> signUpWithEmail({
    required String email,
    required String password,
  }) => throw UnimplementedError();
  @override
  Future<void> signOut() async => signedIn = false;
  @override
  Future<void> signOutOtherDevices() async {
    if (failOthers) throw const NetworkException('offline');
  }

  @override
  Future<void> requestPasswordReset(String email) async {}
  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {}
  @override
  Future<void> deleteAccount() async {
    if (failDelete) {
      throw const AuthException('failed', code: AuthErrorCode.unknown);
    }
    signedIn = false;
  }
}

Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF336699), ui.BlendMode.src);
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// Adds a PNG text chunk right after the 33 bytes of signature and header.
Uint8List _withText(Uint8List png, String text) {
  final body = [...latin1.encode('tEXt'), ...latin1.encode('Comment\x00$text')];
  var crc = 0xFFFFFFFF;
  for (final byte in body) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  List<int> word(int value) =>
      (ByteData(4)..setUint32(0, value)).buffer.asUint8List();
  return Uint8List.fromList([
    ...png.take(33),
    ...word(body.length - 4),
    ...body,
    ...word(crc ^ 0xFFFFFFFF),
    ...png.skip(33),
  ]);
}
