import 'package:serverpod/serverpod.dart';
import 'package:serverpod_cloud_storage_rustfs/serverpod_cloud_storage_rustfs.dart';

void configureRustFsCloudStorage(Serverpod pod) {
  pod.addCloudStorage(
    RustFsCloudStorage(
      serverpod: pod,
      storageId: 'public',
      public: true,
      bucket: 'serverpod',
      // baseUri defaults to http://localhost:9001
      // Override for production:
      // baseUri: Uri(scheme: 'https', host: 'rustfs.example.com'),
    ),
  );
}
