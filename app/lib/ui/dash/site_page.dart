import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_api.dart';
import 'package:url_launcher/url_launcher.dart';

import '../build_stages.dart';
import '../../site_api.dart';

/// The app's website: one button that builds it, and the result of the last
/// build — the link and the pages it made.
///
/// Every answer the backend gives is shown as it is. A switched-off server, a
/// build already running, a server with no generator and an app that is not
/// the token owner's are four different situations with four different
/// sentences; none of them spins forever and none is retried on its own.
/// The stages a website build goes through, in the server's own words.
///
/// The backend moves a build through QUEUED, then DISPATCHED, then IN_PROGRESS
/// before it ends, so those are the stages and the running one is the status
/// the server reports right now. Nothing here is invented, and nothing claims
/// a percentage.
const List<StageEntry> siteBuildStages = [
  StageEntry('في الطابور'),
  StageEntry('اتبعته للسيرفر'),
  StageEntry('بيتبني الموقع'),
];

/// Which of [siteBuildStages] the server's status puts us in.
int siteStageIndex(String status) => switch (status) {
  'QUEUED' => 0,
  'DISPATCHED' => 1,
  _ => 2,
};

DateTime? siteBuildStartedAt(SiteBuild build) =>
    DateTime.tryParse(build.createdAt ?? '')?.toLocal();

class SitePage extends StatefulWidget {
  const SitePage({
    super.key,
    required this.api,
    required this.userId,
    required this.appId,
  });

  final SiteApi api;
  final String userId;
  final String appId;

  @override
  State<SitePage> createState() => _SitePageState();
}

class _SitePageState extends State<SitePage> {
  SiteState? _site;
  SiteBuildRefusal? _refusal;
  String? _refusalDetail;
  bool _loading = true;
  bool _pressing = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final site = await widget.api.site(widget.userId, widget.appId);
      if (!mounted) return;
      setState(() {
        _site = site;
        _loading = false;
      });
      _watch(site.shown);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _refusalDetail = e.message;
      });
    }
  }

  /// Polls while a build is running, then stops. Never keeps polling after a
  /// final status, so a finished build costs nothing.
  void _watch(SiteBuild? build) {
    _poll?.cancel();
    if (build == null || !build.running) return;
    _poll = Timer(const Duration(seconds: 4), () async {
      try {
        final site = await widget.api.site(widget.userId, widget.appId);
        if (!mounted) return;
        setState(() => _site = site);
        _watch(site.shown);
      } on ApiException {
        // A failed poll is not a failed build: keep the last state on screen
        // and stop asking rather than piling errors on the owner.
      }
    });
  }

  Future<void> _press() async {
    setState(() {
      _pressing = true;
      _refusal = null;
      _refusalDetail = null;
    });
    try {
      final build = await widget.api.startBuild(widget.userId, widget.appId);
      if (!mounted) return;
      setState(() {
        _pressing = false;
        _site = SiteState(current: _site?.current, history: [build]);
      });
      _watch(build);
      // The server already knows about it; read the site again so the list of
      // pages and the link come from the same place as a fresh open.
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pressing = false;
        _refusal = SiteBuildRefusal.of(e);
        _refusalDetail = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final build = _site?.shown;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الموقع',
              key: const Key('site.title'),
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'نسخة ويب من التطبيق، بتتبني من نفس بياناته.',
              style: TextStyle(
                color: Midnight.label,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            _button(build),
            if (_refusal != null) ...[
              const SizedBox(height: 12),
              _refusalBox(),
            ],
            const SizedBox(height: 16),
            if (_loading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'بنجيب حالة الموقع…',
                  key: const Key('site.loading'),
                  style: TextStyle(color: Midnight.label, fontSize: 12),
                ),
              )
            else if (build == null)
              Text(
                'لسه مفيش بناء موقع للتطبيق ده.',
                key: const Key('site.empty'),
                style: TextStyle(color: Midnight.label, fontSize: 12),
              )
            else ...[
              if (build.running)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: BuildStagesView(
                    key: const Key('site.stages'),
                    // The server's own stage list when it sends one, and the
                    // statuses it reports otherwise. Never a made-up step.
                    stages: build.stages.stages.isEmpty
                        ? siteBuildStages
                        : build.stages.stages,
                    activeIndex: build.stages.stages.isEmpty
                        ? siteStageIndex(build.status)
                        : build.stages.activeIndex,
                    startedAt: siteBuildStartedAt(build),
                    accent: Midnight.accent,
                    ink: Midnight.ink,
                    muted: Midnight.muted,
                    line: Midnight.line,
                  ),
                ),
              _buildCard(build),
            ],
          ],
        ),
      ),
    );
  }

  Widget _button(SiteBuild? build) {
    final running = build?.running ?? false;
    final blocked = _pressing || running;
    return SizedBox(
      width: 220,
      child: GestureDetector(
        key: const Key('site.build'),
        behavior: HitTestBehavior.opaque,
        onTap: blocked ? null : _press,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: blocked ? Midnight.glass2 : Midnight.accent,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: blocked ? Midnight.line : Midnight.accent),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.language,
                size: 16,
                color: blocked ? Midnight.muted : Midnight.brandInk,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  running
                      ? 'الموقع بيتبني…'
                      : (_site?.history.isEmpty ?? true)
                          ? 'ابنِ الموقع'
                          : 'ابنِ الموقع تاني',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: blocked ? Midnight.muted : Midnight.brandInk,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _refusalBox() => Container(
        key: const Key('site.refusal'),
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Midnight.glass,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: Midnight.danger),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _refusal!.text,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (_refusalDetail != null && _refusalDetail!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                _refusalDetail!,
                style: TextStyle(color: Midnight.label, fontSize: 11),
              ),
            ],
          ],
        ),
      );

  Widget _buildCard(SiteBuild build) {
    final link = build.link;
    return Container(
      key: const Key('site.result'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Midnight.glass,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Midnight.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row('الحالة', _statusText(build)),
          if (link != null && link.isNotEmpty) ...[
            const SizedBox(height: 10),
            _row(
              'الرابط',
              link,
              key: const Key('site.link'),
              onTap: () => launchUrl(Uri.parse(link)),
            ),
          ],
          if (build.stale) ...[
            const SizedBox(height: 10),
            Text(
              'الموقع مش محدّث: بيانات التطبيق اتغيرت بعد آخر بناء. ابنيه تاني.',
              key: const Key('site.stale'),
              style: TextStyle(
                color: Midnight.brand,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (build.failed && (build.failureCode ?? build.failureMessage) != null) ...[
            const SizedBox(height: 10),
            Text(
              'سبب الفشل: ${buildFailureText(build)}',
              key: const Key('site.failure'),
              style: TextStyle(color: Midnight.danger, fontSize: 11.5),
            ),
          ],
          if (build.pages.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'الصفحات',
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            for (final page in build.pages)
              _pageRow(link, page),
          ],
        ],
      ),
    );
  }

  Widget _pageRow(String? base, String route) {
    final full = base == null ? null : _join(base, route);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: GestureDetector(
        key: Key('site.page.$route'),
        behavior: HitTestBehavior.opaque,
        onTap: full == null ? null : () => launchUrl(Uri.parse(full)),
        child: Row(
          children: [
            Icon(
              Icons.chevron_left,
              size: 14,
              color: full == null ? Midnight.muted : Midnight.accent,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                route,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Midnight.label,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// `/category/[id]` on `https://host/x/` is `https://host/x/category/[id]`.
  static String _join(String base, String route) {
    final b = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    final r = route.startsWith('/') ? route : '/$route';
    return '$b$r';
  }

  static String _statusText(SiteBuild b) => switch (b.status) {
        'QUEUED' => 'في الطابور',
        'DISPATCHED' => 'اتبعته للسيرفر',
        'IN_PROGRESS' => 'بيتبني',
        'SUCCESS' => 'خلص',
        'FAILURE' => 'فشل',
        'TIMED_OUT' => 'عدّى الوقت',
        'CANCELED' => 'اتلغى',
        _ => b.status,
      };

  Widget _row(String label, String value, {Key? key, VoidCallback? onTap}) =>
      GestureDetector(
        key: key,
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64,
              child: Text(
                label,
                style: TextStyle(color: Midnight.muted, fontSize: 11),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  color: onTap == null ? Midnight.ink : Midnight.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}
