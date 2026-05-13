import 'package:serverpod_cloud_storage_rustfs/src/config/rustfs_endpoint_config.dart';
import 'package:test/test.dart';

void main() {
  group('Given a RustFsEndpointConfig with default settings', () {
    late RustFsEndpointConfig config;

    setUp(() {
      config = RustFsEndpointConfig(
        baseUri: Uri(scheme: 'http', host: 'localhost', port: 9001),
      );
    });

    test(
      'when building bucket URI '
      'then it returns the RustFS endpoint with bucket in path',
      () {
        final uri = config.buildBucketUri('my-bucket', '');

        expect(uri.scheme, 'http');
        expect(uri.host, 'localhost');
        expect(uri.port, 9001);
        expect(uri.path, '/my-bucket');
      },
    );

    test(
      'when building bucket URI with different regions '
      'then it ignores the region parameter',
      () {
        final uri1 = config.buildBucketUri('my-bucket', '');
        final uri2 = config.buildBucketUri('my-bucket', 'us-east-1');

        expect(uri1.host, uri2.host);
        expect(uri1.path, uri2.path);
      },
    );

    test(
      'when building public URI '
      'then it returns the RustFS URL format',
      () {
        final uri = config.buildPublicUri(
          'my-bucket',
          '',
          'path/to/file.txt',
        );

        expect(uri.scheme, 'http');
        expect(uri.host, 'localhost');
        expect(uri.port, 9001);
        expect(uri.path, '/my-bucket/path/to/file.txt');
      },
    );

    test(
      'when building public URI with simple file path '
      'then it handles the path correctly',
      () {
        final uri = config.buildPublicUri('my-bucket', '', 'file.txt');

        expect(uri.path, '/my-bucket/file.txt');
      },
    );

    test(
      'when getting service name '
      'then it returns RustFS',
      () {
        expect(config.serviceName, 'RustFS');
      },
    );

    test(
      'when checking object ACL support '
      'then it returns false',
      () {
        expect(config.supportsObjectAcl, isFalse);
      },
    );
  });

  group('Given a RustFsEndpointConfig with custom public host', () {
    late RustFsEndpointConfig config;

    setUp(() {
      config = RustFsEndpointConfig(
        baseUri: Uri(scheme: 'http', host: 'localhost', port: 9001),
        publicHost: Uri.https('cdn.example.com', '/assets'),
      );
    });

    test(
      'when building public URI '
      'then it uses the custom public host',
      () {
        final uri = config.buildPublicUri('my-bucket', '', 'file.txt');

        expect(uri.scheme, 'https');
        expect(uri.host, 'cdn.example.com');
        expect(uri.path, '/assets/file.txt');
      },
    );

    test(
      'when building public URI with override host '
      'then the override takes precedence',
      () {
        final overrideHost = Uri.https('override.example.com', '/');

        final uri = config.buildPublicUri(
          'my-bucket',
          '',
          'file.txt',
          publicHost: overrideHost,
        );

        expect(uri.host, 'override.example.com');
      },
    );
  });

  group('Given a RustFsEndpointConfig with a custom base URI', () {
    late RustFsEndpointConfig config;

    setUp(() {
      config = RustFsEndpointConfig(
        baseUri: Uri(scheme: 'https', host: 'rustfs.example.com'),
      );
    });

    test(
      'when building bucket URI '
      'then the custom base URI is correctly used',
      () {
        final uri = config.buildBucketUri('bucket', '');

        expect(uri.scheme, 'https');
        expect(uri.host, 'rustfs.example.com');
        expect(uri.path, '/bucket');
      },
    );

    test(
      'when building public URI '
      'then the custom base URI is correctly used',
      () {
        final uri = config.buildPublicUri('bucket', '', 'file.txt');

        expect(uri.scheme, 'https');
        expect(uri.host, 'rustfs.example.com');
        expect(uri.path, '/bucket/file.txt');
      },
    );
  });
}
