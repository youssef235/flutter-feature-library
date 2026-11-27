import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../admin_config.dart';
import '../../domain/entities/admin_collection.dart';
import '../../domain/repositories/admin_repository.dart';
import 'admin_records_screen.dart';

/// The dashboard home: the lists of content this app has. Pure UI
/// (rule 12).
class AdminCollectionsScreen extends StatelessWidget {
  const AdminCollectionsScreen({
    super.key,
    required this.appId,
    required this.repository,
    required this.config,
    this.pickImage,
  });

  final String appId;
  final AdminRepository repository;
  final AdminConfig config;
  final AdminImagePicker? pickImage;

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.violet,
      child: SafeArea(
        child: Column(
          children: [
            const MidnightAppBar(title: 'إدارة المحتوى'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    'كل أيقونة وصورة واسم بيظهر في التطبيق بيتعدّل من هنا.',
                    style: TextStyle(color: Midnight.muted, fontSize: 13),
                  ),
                  if (config.contentNotice != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      config.contentNotice!,
                      key: const Key('admin.notice'),
                      style: TextStyle(color: Midnight.label, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 14),
                  for (final c in config.collections)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        key: Key('admin.collection.${c.id}'),
                        radius: 16,
                        padding: const EdgeInsets.all(16),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AdminRecordsScreen(
                              appId: appId,
                              repository: repository,
                              config: config,
                              collection: c,
                              pickImage: pickImage,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.label,
                                style: TextStyle(
                                  color: Midnight.ink,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_left_rounded,
                              color: Midnight.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
