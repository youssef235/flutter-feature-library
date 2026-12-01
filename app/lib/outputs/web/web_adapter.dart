import '../output_adapter.dart';

/// The web output: the same Flutter code as mobile, served as a web app.
class WebAdapter extends OutputAdapter {
  const WebAdapter();

  @override
  String get target => 'web';
}
