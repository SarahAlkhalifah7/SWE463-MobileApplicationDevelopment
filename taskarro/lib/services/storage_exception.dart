// Thrown when data could not be saved on the device.
// Screens catch it and show a message instead of failing silently.
class StorageException implements Exception {
  const StorageException(this.message);

  final String message;

  @override
  String toString() => message;
}
