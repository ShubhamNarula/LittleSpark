export 'web_voice_stub.dart'
    if (dart.library.html) 'web_voice_web.dart'
    if (dart.library.js) 'web_voice_web.dart';
