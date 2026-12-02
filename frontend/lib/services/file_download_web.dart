import 'package:web/web.dart' as web;

Future<bool> downloadFile(
    {required String url, required String fileName}) async {
  try {
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName;
    anchor.style.display = 'none';
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    return true;
  } catch (_) {
    return false;
  }
}
