import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

/// Serves the web app bundled in `assets/web` on `http://127.0.0.1:<port>`.
///
/// Why a local server and not file://: the camera (getUserMedia) only works in a
/// secure context, and 127.0.0.1 counts as one. The port is fixed so the page
/// origin never changes: localStorage (sessions, test results) survives restarts.
/// The server listens on the loopback interface only, so nothing outside the
/// phone can reach it.
class LocalServer {
  static const int port = 47821;
  static const String root = 'assets/web';
  HttpServer? _server;

  String get origin => 'http://127.0.0.1:$port';

  static const Map<String, String> _types = {
    'html': 'text/html; charset=utf-8',
    'js': 'text/javascript; charset=utf-8',
    'mjs': 'text/javascript; charset=utf-8',
    'css': 'text/css; charset=utf-8',
    'json': 'application/json',
    'webmanifest': 'application/manifest+json',
    'svg': 'image/svg+xml',
    'png': 'image/png',
    'wasm': 'application/wasm',
    'task': 'application/octet-stream',
  };

  Future<void> start() async {
    if (_server != null) return;
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, port, shared: true);
    _server!.listen(_handle);
  }

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    try {
      var path = Uri.decodeComponent(req.uri.path);
      if (path.isEmpty || path == '/') path = '/index.html';
      if (path.contains('..')) {
        res.statusCode = HttpStatus.forbidden;
        return;
      }
      final data = await rootBundle.load('$root$path');
      final ext = path.split('.').last.toLowerCase();
      res.headers
        ..set(HttpHeaders.contentTypeHeader, _types[ext] ?? 'application/octet-stream')
        ..set(HttpHeaders.cacheControlHeader, 'no-cache')
        ..set('X-Content-Type-Options', 'nosniff');
      res.add(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    } catch (_) {
      res.statusCode = HttpStatus.notFound;
    } finally {
      await res.close();
    }
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }
}
