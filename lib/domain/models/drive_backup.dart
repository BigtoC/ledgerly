enum BackupFrequency { off, daily, weekly }

enum BackupFailure {
  noNetwork,
  storageFull,
  notAuthorized,
  newerSchema,
  corrupt,
  unknown,
}

/// Thrown by BackupRepository; the controller and the screen switch on
/// [failure], as csv_import.dart's CsvFileException carries CsvFileErrorKind.
class const BackupException(final BackupFailure failure) implements Exception;

/// One backup file in the connected account's appDataFolder.
typedef DriveBackup = ({
  String id,

  /// appProperties device_id of the device that made the file.
  String deviceId,
  DateTime createdAt, // UTC, from appProperties created_at
  String platform, // 'android' or 'ios'
  String appVersion,
  int sizeBytes,
  bool isThisDevice,
  bool restorable, // schema_version <= the app's schemaVersion (computed in the repository)
});

/// The connected account: its email and every backup in it, newest first.
typedef BackupAccount = ({String email, List<DriveBackup> backups});
