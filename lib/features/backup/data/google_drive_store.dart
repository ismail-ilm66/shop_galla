import 'dart:async';
import 'dart:io';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

import '../../../app/app_config.dart';
import '../../../core/lifecycle/system_screens.dart';
import '../domain/backup.dart';

Future<void>? _ready;

/// google_sign_in may be initialized only once per run.
Future<void> googleSignInReady() => _ready ??= GoogleSignIn.instance.initialize(
  serverClientId: AppConfig.googleServerClientId.isEmpty
      ? null
      : AppConfig.googleServerClientId,
);

/// Backups in the user's Google Drive `appDataFolder` (brief §11): hidden
/// from their Drive file list, readable only by Galla.
class GoogleDriveStore implements CloudBackupStore {
  static const _scopes = [drive.DriveApi.driveAppdataScope];
  static const _space = 'appDataFolder';

  final _signIn = GoogleSignIn.instance;
  GoogleSignInAccount? _account;

  /// One sign-in / consent screen at a time: a second caller (the nightly
  /// backup meeting a tap) waits for the same answer.
  Future<String>? _connecting;
  Future<GoogleSignInClientAuthorization>? _authorizing;

  @override
  bool get available =>
      Platform.isAndroid && AppConfig.googleServerClientId.isNotEmpty;

  @override
  Future<String?> signedInAccount() async {
    if (!available) return null;
    await googleSignInReady();
    _account ??= await _signIn.attemptLightweightAuthentication();
    return _account?.email;
  }

  @override
  Future<String> connect() =>
      _connecting ??= _connect().whenComplete(() => _connecting = null);

  Future<String> _connect() async {
    await googleSignInReady();
    _account = await SystemScreens.show(
      () => _signIn.authenticate(scopeHint: _scopes),
    );
    await _authorize(_account!.authorizationClient);
    return _account!.email;
  }

  Future<GoogleSignInClientAuthorization> _authorize(
    GoogleSignInAuthorizationClient client,
  ) => _authorizing ??= SystemScreens.show(
    () => client.authorizeScopes(_scopes),
  ).whenComplete(() => _authorizing = null);

  @override
  Future<void> disconnect() async {
    await googleSignInReady();
    await _signIn.disconnect();
    _account = null;
  }

  Future<drive.DriveApi> _api({required bool interactive}) async {
    if (await signedInAccount() == null) {
      if (!interactive) throw StateError('Google Drive not connected');
      await connect();
    }
    final client = _account!.authorizationClient;
    final auth =
        await client.authorizationForScopes(_scopes) ??
        (interactive
            ? await _authorize(client)
            : throw StateError('Drive access needs the user'));
    return drive.DriveApi(auth.authClient(scopes: _scopes));
  }

  Future<List<drive.File>> _files(drive.DriveApi api) async {
    final out = <drive.File>[];
    String? page;
    do {
      final r = await api.files.list(
        spaces: _space,
        orderBy: 'createdTime desc',
        pageToken: page,
        $fields:
            'nextPageToken, files(id, name, createdTime, size, appProperties)',
      );
      out.addAll(
        (r.files ?? const []).where(
          (f) => f.name?.endsWith('.${BackupFile.extension}') ?? false,
        ),
      );
      page = r.nextPageToken;
    } while (page != null);
    return out;
  }

  @override
  Future<void> upload(BackupFile file, {bool interactive = true}) async {
    final api = await _api(interactive: interactive);
    await api.files.create(
      drive.File(
        name: file.name,
        parents: [_space],
        appProperties: {
          'entries': '${file.manifest.entries}',
          'photos': '${file.manifest.photos}',
        },
      ),
      uploadMedia: drive.Media(
        Stream.value(file.bytes),
        file.bytes.length,
        contentType: 'application/zip',
      ),
    );
  }

  @override
  Future<List<CloudBackup>> list({bool interactive = true}) async {
    final api = await _api(interactive: interactive);
    return [
      for (final f in await _files(api))
        CloudBackup(
          id: f.id!,
          name: f.name!,
          createdAt: f.createdTime ?? DateTime.fromMillisecondsSinceEpoch(0),
          size: int.tryParse(f.size ?? '') ?? 0,
          entries: int.tryParse(f.appProperties?['entries'] ?? ''),
        ),
    ];
  }

  @override
  Future<List<int>> download(CloudBackup backup) async {
    final api = await _api(interactive: true);
    final media =
        await api.files.get(
              backup.id,
              downloadOptions: drive.DownloadOptions.fullMedia,
            )
            as drive.Media;
    final bytes = <int>[];
    await for (final chunk in media.stream) {
      bytes.addAll(chunk);
    }
    return bytes;
  }

  @override
  Future<void> prune(int keep, {bool interactive = true}) async {
    final api = await _api(interactive: interactive);
    for (final f in (await _files(api)).skip(keep)) {
      await api.files.delete(f.id!);
    }
  }

  @override
  Future<void> deleteAll() async {
    if (await signedInAccount() == null) return;
    final api = await _api(interactive: false);
    for (final f in await _files(api)) {
      await api.files.delete(f.id!);
    }
  }
}
