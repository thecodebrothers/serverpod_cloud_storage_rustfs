import 'package:serverpod/serverpod.dart';
import 'package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart';

import 'config/rustfs_endpoint_config.dart';

/// RustFS cloud storage implementation for Serverpod.
///
/// This implementation uses the RustFS S3-compatible API with
/// multipart POST uploads.
///
/// ## Configuration
///
/// Set the following environment variables or add to `config/passwords.yaml`:
/// - `SERVERPOD_RUSTFS_ACCESS_KEY` or `rustfsAccessKey` (default: `rustfsadmin`)
/// - `SERVERPOD_RUSTFS_SECRET_KEY` or `rustfsSecretKey` (default: `rustfsadmin_secret`)
/// - `SERVERPOD_RUSTFS_REGION` or `rustfsRegion` (default: empty string)
/// - `SERVERPOD_RUSTFS_BUCKET` or `rustfsBucket` (default: `serverpod`)
///
/// ## Example
///
/// ```dart
/// pod.addCloudStorage(RustFsCloudStorage(
///   serverpod: pod,
///   storageId: 'public',
///   public: true,
///   // bucket defaults to 'serverpod' if not set
/// ));
/// ```
class RustFsCloudStorage extends S3CompatCloudStorage {
  /// Creates a new RustFS cloud storage.
  ///
  /// [serverpod] is the Serverpod instance for loading credentials.
  /// [storageId] identifies this storage (typically 'public' or 'private').
  /// [public] indicates whether files should be publicly accessible.
  /// [bucket] is the RustFS bucket name. If omitted, loaded from
  /// `rustfsBucket` in `config/passwords.yaml` or the
  /// `SERVERPOD_RUSTFS_BUCKET` environment variable (default: `serverpod`).
  /// [baseUri] is the base URI of the RustFS server. Defaults to
  /// `http://localhost:9001`.
  /// [publicHost] optionally overrides the public URL host (e.g., for custom
  /// domain or reverse proxy).
  RustFsCloudStorage({
    required Serverpod serverpod,
    required super.storageId,
    required super.public,
    String? bucket,
    Uri? baseUri,
    Uri? publicHost,
  }) : super(
          accessKey: _loadAccessKey(serverpod),
          secretKey: _loadSecretKey(serverpod),
          region: _loadRegion(serverpod),
          bucket: bucket ?? _loadBucket(serverpod),
          endpoints: RustFsEndpointConfig(
            baseUri: baseUri ??
                Uri(scheme: 'http', host: 'localhost', port: 9001),
            publicHost: publicHost,
          ),
          uploadStrategy: MultipartPostUploadStrategy(),
        );

  static String _loadAccessKey(Serverpod serverpod) {
    serverpod.loadCustomPasswords([
      (envName: 'SERVERPOD_RUSTFS_ACCESS_KEY', alias: 'rustfsAccessKey'),
    ]);
    return serverpod.getPassword('rustfsAccessKey') ?? 'rustfsadmin';
  }

  static String _loadSecretKey(Serverpod serverpod) {
    serverpod.loadCustomPasswords([
      (envName: 'SERVERPOD_RUSTFS_SECRET_KEY', alias: 'rustfsSecretKey'),
    ]);
    return serverpod.getPassword('rustfsSecretKey') ?? 'rustfsadmin_secret';
  }

  static String _loadBucket(Serverpod serverpod) {
    serverpod.loadCustomPasswords([
      (envName: 'SERVERPOD_RUSTFS_BUCKET', alias: 'rustfsBucket'),
    ]);
    return serverpod.getPassword('rustfsBucket') ?? 'serverpod';
  }

  static String _loadRegion(Serverpod serverpod) {
    serverpod.loadCustomPasswords([
      (envName: 'SERVERPOD_RUSTFS_REGION', alias: 'rustfsRegion'),
    ]);
    return serverpod.getPassword('rustfsRegion') ?? '';
  }
}
