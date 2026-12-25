import 'package:material_ui/material_ui.dart';

import '../domain/entities/admin_collection.dart'
    show AdminImagePicker, AdminPickedImage;
import 'store_admin.dart' show StoreAdminException;
import 'store_admin_cubit.dart';
import 'store_admin_strings.dart';

class StoreImageField extends StatefulWidget {
  const StoreImageField({
    required this.fieldKey,
    required this.controller,
    required this.cubit,
    this.picker,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final StoreAdminCubit cubit;
  final AdminImagePicker? picker;

  @override
  State<StoreImageField> createState() => StoreImageFieldState();
}

class StoreImageFieldState extends State<StoreImageField> {
  static const _maxBytes = 5 * 1024 * 1024;
  static const _allowed = ['png', 'jpg', 'jpeg', 'webp', 'gif'];

  bool _uploading = false;
  String? _error;

  String get _key => widget.fieldKey is ValueKey<String>
      ? (widget.fieldKey as ValueKey<String>).value
      : 'image';

  static String _ext(String name) {
    final i = name.lastIndexOf('.');
    return i < 0 ? '' : name.substring(i + 1).toLowerCase();
  }

  /// What the platform's media endpoint will refuse, refused here first so the
  /// owner reads Arabic instead of a round trip.
  String? _reject(AdminPickedImage img) {
    final s = StoreAdminStrings.forAppLanguage;
    if (img.bytes.isEmpty) return s.fileEmpty;
    if (!_allowed.contains(_ext(img.filename))) {
      return s.imageTypeUnsupported;
    }
    if (img.bytes.length > _maxBytes) {
      return s.imageTooBig;
    }
    return null;
  }

  Future<void> _upload() async {
    final pick = widget.picker;
    if (pick == null) return;
    setState(() => _error = null);
    final AdminPickedImage? img;
    try {
      img = await pick();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = StoreAdminStrings.forAppLanguage.couldNotOpenImages,
        );
      }
      return;
    }
    if (img == null) return;
    final rejected = _reject(img);
    if (rejected != null) {
      setState(() => _error = rejected);
      return;
    }
    setState(() => _uploading = true);
    try {
      final url = await widget.cubit.uploadImage(img);
      if (mounted) {
        setState(() {
          widget.controller.text = url;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is StoreAdminException
              ? e.message
              : StoreAdminStrings.forAppLanguage.uploadFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreAdminStrings.forAppLanguage;
    final url = widget.controller.text.trim();
    final valid = url.startsWith('http://') || url.startsWith('https://');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Container(
          height: 132,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7FB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDFE7F6)),
          ),
          clipBehavior: Clip.antiAlias,
          child: valid
              ? Image.network(
                  url,
                  key: Key('$_key-preview'),
                  fit: BoxFit.cover,
                  // A URL that fails never shows the browser's broken-image
                  // mark: the slot keeps its neutral image mark instead.
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 22,
                      color: Color(0xFF8A93A8),
                    ),
                  ),
                )
              : Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 22,
                        color: Color(0xFF8A93A8),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.imageHint,
                        textDirection: s.isArabic
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF8A93A8),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        if (widget.picker != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                OutlinedButton.icon(
                  key: Key('$_key-upload'),
                  onPressed: _uploading ? null : _upload,
                  icon: _uploading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_outlined, size: 16),
                  label: Text(
                    _uploading
                        ? s.uploading
                        : valid
                        ? s.changeImage
                        : s.uploadImage,
                  ),
                ),
                if (valid) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    key: Key('$_key-clear'),
                    onPressed: _uploading
                        ? null
                        : () => setState(() => widget.controller.clear()),
                    child: Text(s.clearImage),
                  ),
                ],
              ],
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              key: const Key('image-upload-error'),
              style: TextStyle(
                fontSize: 11.5,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        TextField(
          key: widget.fieldKey,
          controller: widget.controller,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: s.imageUrlLabel),
        ),
      ],
    );
  }
}
