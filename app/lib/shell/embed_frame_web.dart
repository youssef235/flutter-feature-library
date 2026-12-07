import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../preview_session.dart';
import 'embed_route.dart';

int _frames = 0;

/// The preview as an iframe of this same origin. The session is made inside
/// the iframe: this side passes no token and learns none. Messages from it
/// are accepted only from this origin, from this iframe's own window and
/// from the allowed event list ([EmbedMessage]).
Widget buildEmbedFrame(
  String templateId,
  int attempt,
  void Function(String event) onEvent, {
  List<String>? features,
  Map<String, String> look = const {},
  String? appId,
}) => _EmbedFrame(
  key: ValueKey(
    'embed.$templateId.${features?.join(',')}.${look.entries.map((e) => '${e.key}${e.value}').join()}.$attempt',
  ),
  templateId: templateId,
  features: features,
  look: look,
  appId: appId,
  onEvent: onEvent,
);

/// Tells the parent page that the preview is ready or failed. Only the event
/// name is sent, to this origin only.
void notifyParent(String event) {
  final parent = web.window.parent;
  if (parent == null) return;
  final msg = {'type': EmbedMessage.type, 'event': event}.jsify();
  parent.postMessage(msg, web.window.location.origin.toJS);
}

class _EmbedFrame extends StatefulWidget {
  const _EmbedFrame({
    super.key,
    required this.templateId,
    required this.onEvent,
    this.features,
    this.look = const {},
    this.appId,
  });

  final String templateId;
  final List<String>? features;
  final Map<String, String> look;
  final String? appId;
  final void Function(String event) onEvent;

  @override
  State<_EmbedFrame> createState() => _EmbedFrameState();
}

class _EmbedFrameState extends State<_EmbedFrame> {
  late final String _viewType;
  late final web.HTMLIFrameElement _iframe;
  late final JSFunction _listener;

  @override
  void initState() {
    super.initState();
    _viewType = 'binaa-preview-embed-${_frames++}';
    _iframe = web.HTMLIFrameElement()
      ..src = EmbedRoute.urlForLook(
        widget.templateId,
        features: widget.features,
        look: widget.look,
        appId: widget.appId,
      )
      ..title = 'معاينة التطبيق'
      ..referrerPolicy = 'no-referrer';
    _iframe.style
      ..border = '0'
      ..width = '100%'
      ..height = '100%';
    _iframe.setAttribute('sandbox', 'allow-scripts allow-same-origin');
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int _) => _iframe,
    );
    _listener = ((web.MessageEvent e) {
      if (e.source != _iframe.contentWindow) return;
      final event = EmbedMessage.accept(
        origin: e.origin,
        ownOrigin: web.window.location.origin,
        data: e.data.dartify(),
      );
      if (event == null) return;
      if (event == EmbedMessage.hello) {
        _answerHello();
        return;
      }
      widget.onEvent(event);
    }).toJS;
    web.window.addEventListener('message', _listener);
  }

  /// The preview asked for the app's session: fetch it here, with the
  /// owner's token, and hand the preview the customer token it got back.
  Future<void> _answerHello() async {
    final appId = widget.appId;
    if (appId == null) return;
    final got = await PreviewSession.sessionFor(appId);
    final win = _iframe.contentWindow;
    if (win == null) return;
    final token = got.token;
    if (token == null) {
      // No session for this app: the preview is told why and shows that.
      // It is never handed the template's data instead.
      win.postMessage(
        EmbedMessage.sessionFailedMessage(got.reason ?? 'مفيش اتصال بالسيرفر')
            .jsify(),
        web.window.location.origin.toJS,
      );
      return;
    }
    win.postMessage(
      EmbedMessage.sessionMessage(
        token: token,
        userId: got.userId,
        appId: got.appId,
      ).jsify(),
      web.window.location.origin.toJS,
    );
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    _iframe.src = 'about:blank';
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
