import 'file_download_stub.dart'
    if (dart.library.js_interop) 'file_download_web.dart' as impl;

/// Starts a browser download of [url] saved as [fileName]. Resolves to
/// `false` where no browser download is available, so callers can fall back
/// to opening the file instead.
Future<bool> downloadFile({required String url, required String fileName}) =>
    impl.downloadFile(url: url, fileName: fileName);
