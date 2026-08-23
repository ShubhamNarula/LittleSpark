// ignore: avoid_web_libraries_in_flutter
import 'dart:js' as js;
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

void speakWebVoice(String text, double rate, double pitch) {
  try {
    print("[WebVoice] Speaking: $text");
    if (js.context.hasProperty('speakKidVoice')) {
      js.context.callMethod('speakKidVoice', [text, rate, pitch]);
    } else if (html.window.speechSynthesis != null) {
      html.window.speechSynthesis!.cancel();
      html.window.speechSynthesis!.resume();
      final u = html.SpeechSynthesisUtterance(text);
      u.rate = rate;
      u.pitch = pitch;
      u.lang = 'en-US';
      html.window.speechSynthesis!.speak(u);
    }
  } catch (e) {
    print("[WebVoice] Exception: $e");
  }
}

void stopWebVoice() {
  try {
    if (js.context.hasProperty('stopKidVoice')) {
      js.context.callMethod('stopKidVoice', []);
    } else if (html.window.speechSynthesis != null) {
      html.window.speechSynthesis!.cancel();
    }
  } catch (e) {
    print("[WebVoice] Stop Exception: $e");
  }
}
