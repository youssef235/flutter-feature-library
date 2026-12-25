import 'package:material_ui/material_ui.dart';

import 'store_admin_layout.dart';
import 'store_admin_strings.dart';

/// One dashboard table: a header line, then its rows.
/// A dashboard table page: a header band, then its rows, built lazily so a
/// long catalog only builds what the screen shows.
/// A small square image for a table row: the picture when there is one, the
/// first letter of the name otherwise, so rows never look broken or empty.
class RowThumb extends StatelessWidget {
  const RowThumb({required this.url, required this.fallbackIcon});

  final String? url;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final u = (url ?? '').trim();
    return Container(
      width: 36,
      height: 36,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: u.startsWith('http')
          ? Image.network(
              u,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Icon(fallbackIcon, size: 16, color: scheme.primary),
            )
          : Center(child: Icon(fallbackIcon, size: 16, color: scheme.primary)),
    );
  }
}

/// A dashboard table: an optional search box, the header band, one page of
/// rows, and a pager once the list runs past a single page. Paging is local to
/// the rows the screen already loaded, so the counts stay truthful.
class TablePage extends StatefulWidget {
  const TablePage({
    required this.header,
    required this.rowCount,
    required this.rowBuilder,
    this.searchText,
    this.searchHint,
    this.searchKey,
  });

  final List<Widget> header;
  final int rowCount;
  final Widget Function(BuildContext, int) rowBuilder;

  /// What the search box matches against for a row, by index.
  final String Function(int index)? searchText;

  /// What the box says before anything is typed; null uses the app's own
  /// word for a search.
  final String? searchHint;
  final Key? searchKey;

  @override
  State<TablePage> createState() => TablePageState();
}

/// How many rows one page of a dashboard table holds.
const rowsPerPage = 10;

class TablePageState extends State<TablePage> {
  final _search = TextEditingController();
  int _page = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<int> get _matched {
    final all = [for (var i = 0; i < widget.rowCount; i++) i];
    final q = _search.text.trim().toLowerCase();
    final text = widget.searchText;
    if (q.isEmpty || text == null) return all;
    return [
      for (final i in all)
        if (text(i).toLowerCase().contains(q)) i,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = StoreAdminStrings.forAppLanguage;
    final matched = _matched;
    final pages = (matched.length + rowsPerPage - 1) ~/ rowsPerPage;
    final page = pages == 0 ? 0 : _page.clamp(0, pages - 1);
    final start = page * rowsPerPage;
    final end = (start + rowsPerPage).clamp(0, matched.length);
    return panelWrap(
      ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          if (widget.searchText != null) ...[
            const SizedBox(height: 8),
            TableSearch(
              controller: _search,
              hint: widget.searchHint ?? s.search,
              fieldKey: widget.searchKey ?? const Key('table-search'),
              onChanged: (_) => setState(() => _page = 0),
            ),
            const SizedBox(height: 10),
          ],
          HeaderBand(header: widget.header),
          if (matched.isEmpty)
            Container(
              key: const Key('table-no-match'),
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0xFFDFE7F6)),
                ),
              ),
              child: Center(
                child: Text(
                  s.noResults,
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF8A93A8)),
                ),
              ),
            )
          else
            for (var k = start; k < end; k++)
              widget.rowBuilder(context, matched[k]),
          if (pages > 1) ...[
            const SizedBox(height: 12),
            Pager(
              page: page,
              pages: pages,
              shownFrom: start + 1,
              shownTo: end,
              total: matched.length,
              onPage: (p) => setState(() => _page = p),
            ),
          ],
        ],
      ),
    );
  }
}

/// The search box above a dashboard table.
class TableSearch extends StatelessWidget {
  const TableSearch({
    required this.controller,
    required this.hint,
    required this.fieldKey,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final Key fieldKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: TextField(
      key: fieldKey,
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 12.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF8A93A8)),
        prefixIcon: const Icon(Icons.search, size: 18),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.zero,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDFE7F6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDFE7F6)),
        ),
      ),
    ),
  );
}

/// Which slice of the table the owner is looking at, and the way to the next.
class Pager extends StatelessWidget {
  const Pager({
    required this.page,
    required this.pages,
    required this.shownFrom,
    required this.shownTo,
    required this.total,
    required this.onPage,
  });

  final int page;
  final int pages;
  final int shownFrom;
  final int shownTo;
  final int total;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final s = StoreAdminStrings.forAppLanguage;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          key: const Key('table-next'),
          onPressed: page + 1 < pages ? () => onPage(page + 1) : null,
          icon: const Icon(Icons.chevron_right, size: 20),
          tooltip: s.nextPage,
        ),
        Text(
          s.pageOf(shownFrom, shownTo, total),
          key: const Key('table-page-label'),
          style: const TextStyle(fontSize: 12, color: Color(0xFF5A647C)),
        ),
        IconButton(
          key: const Key('table-prev'),
          onPressed: page > 0 ? () => onPage(page - 1) : null,
          icon: const Icon(Icons.chevron_left, size: 20),
          tooltip: s.previousPage,
        ),
      ],
    );
  }
}

class HeaderBand extends StatelessWidget {
  const HeaderBand({required this.header});

  final List<Widget> header;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
    decoration: const BoxDecoration(
      color: Color(0xFFF7F7FB),
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      border: Border(
        top: BorderSide(color: Color(0xFFDFE7F6)),
        left: BorderSide(color: Color(0xFFDFE7F6)),
        right: BorderSide(color: Color(0xFFDFE7F6)),
      ),
    ),
    child: Row(children: header),
  );
}

/// The dashboard's loading state: the panel's own shape, not a bare spinner.
class LoadingPanel extends StatelessWidget {
  const LoadingPanel();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
        const SizedBox(height: 14),
        Text(
          StoreAdminStrings.forAppLanguage.preparingDashboard,
          style: TextStyle(fontSize: 12, color: Color(0xFF5A647C)),
        ),
      ],
    ),
  );
}

/// The dashboard's failure state: what went wrong and one way forward.
class ErrorPanel extends StatelessWidget {
  const ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: panelWrap(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDFE7F6)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 26,
                color: Color(0xFF8A93A8),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onRetry,
                child: Text(StoreAdminStrings.forAppLanguage.retry),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class PanelRow extends StatelessWidget {
  const PanelRow({
    super.key,
    required this.children,
    this.onTap,
    this.last = false,
  });

  final List<Widget> children;
  final VoidCallback? onTap;
  final bool last;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: last
            ? const BorderRadius.vertical(bottom: Radius.circular(16))
            : null,
        border: last
            ? Border.all(color: const Color(0xFFDFE7F6))
            : const Border(
                top: BorderSide(color: Color(0xFFF0F0F5)),
                left: BorderSide(color: Color(0xFFDFE7F6)),
                right: BorderSide(color: Color(0xFFDFE7F6)),
              ),
      ),
      child: Row(children: children),
    ),
  );
}

/// A column heading: names sit at the row's right, numbers in fixed columns.
class HeaderCell extends StatelessWidget {
  const HeaderCell(this.text, {this.width});

  final String text;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: Color(0xFF5A647C),
      ),
    ),
  );
}

class BodyCell extends StatelessWidget {
  const BodyCell(this.text, {this.width});

  final String text;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    ),
  );
}

class NameCell extends StatelessWidget {
  const NameCell(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111827),
    ),
  );
}

/// What a list shows while it has nothing: an icon, what is missing, and
/// what to do next.
class EmptyStatePanel extends StatelessWidget {
  const EmptyStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
  });

  final IconData icon;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: scheme.primary),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
