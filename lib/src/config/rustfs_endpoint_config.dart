import 'package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart';

/// RustFS endpoint configuration.
///
/// RustFS uses the same URL pattern for both API and public access:
/// - API/public endpoint: `{baseUri}/{bucket}/{path}`
///
/// RustFS supports S3-compatible multipart POST uploads.
class RustFsEndpointConfig extends S3EndpointConfig {
  /// The base URI for the RustFS server.
  ///
  /// For example: `Uri(scheme: 'http', host: 'localhost', port: 9001)`
  final Uri baseUri;

  /// Optional custom public host for file URLs.
  ///
  /// If not provided, uses [baseUri] for public URLs.
  /// Useful for custom domain or reverse proxy configurations.
  final Uri? publicHost;

  /// Creates a RustFS endpoint configuration.
  ///
  /// [baseUri] is the base URI of the RustFS server (required).
  /// [publicHost] optionally overrides the public URL host.
  const RustFsEndpointConfig({
    required this.baseUri,
    this.publicHost,
  });

  @override
  Uri buildBucketUri(String bucket, String region) =>
      baseUri.replace(path: '/$bucket');

  @override
  Uri buildPublicUri(
    String bucket,
    String region,
    String path, {
    Uri? publicHost,
  }) {
    final effectiveHost = publicHost ?? this.publicHost;
    if (effectiveHost != null) {
      return effectiveHost.appendPath(path);
    }
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return baseUri.replace(path: '/$bucket/$cleanPath');
  }

  @override
  bool get supportsObjectAcl => false;

  @override
  String get serviceName => 'RustFS';
}
