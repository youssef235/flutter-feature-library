import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'version_check.dart';

/// The version baked into this bundle. Empty in tests and local runs, where
/// the guard stays off.
const String bundleVersion = String.fromEnvironment('APP_VERSION');

/// Tells the user when the deployed bundle is newer than the page they have
/// open, so an old tab never talks to the backend with outdated code.
class VersionGuard extends StatefulWidget {
  const VersionGuard({
    super.key,
    required this.child,
    this.current = bundleVersion,
    this.fetchDeployed = fetchDeployedVersion,
    this.reload = reloadPage,
    this.every = const Duration(minutes: 3),
  });

  final Widget child;
  final String current;
  final Future<String?> Function() fetchDeployed;
  final void Function() reload;
  final Duration every;

  @override
  State<VersionGuard> createState() => _VersionGuardState();
}

class _VersionGuardState extends State<VersionGuard> {
  Timer? _timer;
  bool _stale = false;

  @override
  void initState() {
    super.initState();
    if (widget.current.isEmpty) return;
    _timer = Timer.periodic(widget.every, (_) => _check());
    Timer(const Duration(seconds: 15), _check);
  }

  Future<void> _check() async {
    final deployed = await widget.fetchDeployed();
    if (!mounted || deployed == null || deployed == widget.current) return;
    setState(() => _stale = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_stale)
          Material(
            color: const Color(0xFFFBBF24),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    const Expanded(
                      child: Text(
                        'في نسخة جديدة، حدّث الصفحة',
                        key: Key('stale_version_banner'),
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          color: Color(0xFF1B1405),
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const Key('stale_version_reload'),
                      onPressed: widget.reload,
                      child: const Text(
                        'تحديث',
                        style: TextStyle(
                          color: Color(0xFF1B1405),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
