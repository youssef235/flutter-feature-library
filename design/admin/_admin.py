# Admin dashboard shared layout — desktop 1440x900, midnight-glass, RTL, indigo accent
HEAD_A = '''<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Arabic:wght@400;500;600;700;800;900&display=swap" rel="stylesheet">
<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:'Noto Sans Arabic',sans-serif; }
:root {
  --bg:#070a16; --glass:rgba(255,255,255,.045); --glass-2:rgba(255,255,255,.07);
  --line:rgba(255,255,255,.09); --ink:#eef2fb; --muted:#8b93ad;
  --acc:#818cf8; --acc-2:#6366f1; --acc-grad:linear-gradient(135deg,#818cf8,#6366f1);
  --acc-soft:rgba(129,140,248,.13); --acc-ink:#1e1b4b;
  --ok:#4ade80; --warn:#fbbf24; --bad:#f87171;
}
body { background:var(--bg); color:var(--ink); width:1440px; height:900px; overflow:hidden; direction:rtl; position:relative; }
.glow { position:fixed; border-radius:50%; filter:blur(130px); pointer-events:none; z-index:0; }
.glow.a { width:480px; height:480px; top:-190px; right:-130px; background:#4338ca; opacity:.3; }
.glow.b { width:420px; height:420px; bottom:-180px; left:-110px; background:#6d28d9; opacity:.22; }
.wrap { display:flex; height:100vh; position:relative; z-index:1; }
/* sidebar */
.side { width:236px; flex-shrink:0; border-left:1px solid var(--line); background:rgba(255,255,255,.02); backdrop-filter:blur(20px); display:flex; flex-direction:column; padding:18px 13px; }
.brand { display:flex; align-items:center; gap:10px; padding:2px 8px 16px; }
.brand .lg { width:34px; height:34px; border-radius:11px; background:var(--acc-grad); display:flex; align-items:center; justify-content:center; font-size:15px; font-weight:900; color:var(--acc-ink); }
.brand .t { font-size:13.5px; font-weight:900; }
.brand .s { font-size:9px; color:var(--muted); margin-top:1px; }
.navl { font-size:9px; color:var(--muted); font-weight:800; padding:10px 9px 6px; }
.nv { display:flex; align-items:center; gap:9px; padding:9px 10px; border-radius:11px; font-size:11.5px; font-weight:600; color:#b8bfd4; margin-bottom:2px; }
.nv svg { flex-shrink:0; }
.nv.on { background:var(--acc-soft); color:var(--acc); font-weight:800; border:1px solid rgba(129,140,248,.3); }
.nv .bd { margin-right:auto; font-size:8.5px; font-weight:800; background:var(--bad); color:#fff; border-radius:8px; padding:2px 7px; }
.side .foot { margin-top:auto; display:flex; align-items:center; gap:9px; padding:10px; border-radius:12px; background:var(--glass); border:1px solid var(--line); }
.side .foot .av { width:30px; height:30px; border-radius:50%; background:var(--acc-grad); display:flex; align-items:center; justify-content:center; font-size:11px; font-weight:900; color:var(--acc-ink); }
.side .foot .n { font-size:10.5px; font-weight:800; }
.side .foot .r { font-size:8.5px; color:var(--muted); }
/* main */
.main { flex:1; display:flex; flex-direction:column; min-width:0; }
.top { height:60px; border-bottom:1px solid var(--line); display:flex; align-items:center; gap:14px; padding:0 22px; background:rgba(255,255,255,.015); }
.top .tt { font-size:15px; font-weight:900; }
.top .crumb { font-size:10px; color:var(--muted); margin-top:2px; }
.srch { margin-right:auto; display:flex; align-items:center; gap:8px; background:var(--glass); border:1px solid var(--line); border-radius:11px; padding:8px 13px; width:250px; }
.srch span { font-size:10.5px; color:var(--muted); }
.tic { width:34px; height:34px; border-radius:11px; background:var(--glass); border:1px solid var(--line); display:flex; align-items:center; justify-content:center; position:relative; }
.tic .dot { position:absolute; top:7px; left:8px; width:7px; height:7px; border-radius:50%; background:var(--bad); border:2px solid var(--bg); }
.content { flex:1; overflow:hidden; padding:18px 22px; position:relative; }
/* cards */
.card { background:var(--glass); border:1px solid var(--line); border-radius:16px; backdrop-filter:blur(16px); }
.kpi { padding:14px 15px; }
.kpi .a { font-size:10px; color:var(--muted); font-weight:600; display:flex; align-items:center; gap:7px; }
.kpi .a .ic { width:27px; height:27px; border-radius:9px; display:flex; align-items:center; justify-content:center; }
.kpi .v { font-size:22px; font-weight:900; margin-top:7px; }
.kpi .d { font-size:9.5px; margin-top:4px; font-weight:700; }
.kpi .d.up { color:var(--ok); }
.kpi .d.dn { color:var(--bad); }
/* table */
table { width:100%; border-collapse:collapse; }
th { font-size:9.5px; color:var(--muted); font-weight:700; text-align:right; padding:9px 13px; border-bottom:1px solid var(--line); }
td { font-size:11px; padding:10px 13px; border-bottom:1px solid rgba(255,255,255,.045); color:#d5daea; }
tr:last-child td { border-bottom:0; }
.pill { display:inline-block; font-size:9px; font-weight:800; padding:3.5px 10px; border-radius:8px; }
.pill.ok { color:var(--ok); background:rgba(74,222,128,.12); }
.pill.warn { color:var(--warn); background:rgba(251,191,36,.12); }
.pill.bad { color:var(--bad); background:rgba(248,113,113,.12); }
.pill.info { color:#38bdf8; background:rgba(56,189,248,.12); }
.pill.acc { color:var(--acc); background:var(--acc-soft); }
/* buttons */
.btn { display:inline-flex; align-items:center; justify-content:center; gap:7px; font-size:11px; font-weight:800; padding:9px 16px; border-radius:11px; }
.btn.pri { background:var(--acc-grad); color:var(--acc-ink); box-shadow:0 6px 20px rgba(99,102,241,.35); }
.btn.gho { background:var(--glass-2); border:1px solid var(--line); color:var(--ink); }
.btn.dan { background:rgba(248,113,113,.12); color:var(--bad); }
.btn.sm { font-size:9.5px; padding:6px 11px; border-radius:9px; }
/* bars chart */
.chart { display:flex; align-items:flex-end; gap:9px; height:150px; padding:6px 8px 0; }
.chart .col { flex:1; display:flex; flex-direction:column; align-items:center; gap:6px; height:100%; justify-content:flex-end; }
.chart .bar { width:100%; max-width:34px; border-radius:6px 6px 3px 3px; background:var(--acc-grad); opacity:.9; }
.chart .bar.dim { background:var(--glass-2); }
.chart .lb { font-size:8.5px; color:var(--muted); }
/* misc */
.sec-h { display:flex; align-items:center; margin-bottom:11px; }
.sec-h .t { font-size:13px; font-weight:800; }
.sec-h .m { margin-right:auto; display:flex; gap:8px; align-items:center; }
.inp { background:var(--glass); border:1px solid var(--line); border-radius:11px; padding:9px 13px; font-size:11px; color:var(--ink); }
.inp .ph { color:var(--muted); }
.av { width:30px; height:30px; border-radius:50%; display:inline-flex; align-items:center; justify-content:center; font-size:10.5px; font-weight:900; color:#fff; flex-shrink:0; }
.prog { height:6px; border-radius:4px; background:rgba(255,255,255,.08); overflow:hidden; }
.prog i { display:block; height:100%; border-radius:4px; background:var(--acc-grad); }
CONTENT_CSS
</style>
</head>
<body>
<div class="glow a"></div><div class="glow b"></div>
BODY_HTML
</body></html>'''

def _svg(p, c='currentColor', w=16):
    return f'<svg width="{w}" height="{w}" viewBox="0 0 24 24" fill="none">{p}</svg>'

NAV_ICONS = {
 'overview': '<path d="M4 13h6V4H4zM4 20h6v-5H4zM14 20h6v-9h-6zM14 4h6v5h-6z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>',
 'orders': '<path d="M5 4h14l1.5 4.5a2.5 2.5 0 01-5 .5 2.5 2.5 0 01-5 0 2.5 2.5 0 01-5-.5zM6 12v8h12v-8M10 16h4" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>',
 'content': '<path d="M4 5a2 2 0 012-2h13v16H6a2 2 0 00-2 2z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/><path d="M8 7h7M8 11h5" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>',
 'customers': '<circle cx="9" cy="8" r="3.5" stroke="currentColor" stroke-width="1.6"/><path d="M3 20c0-3.3 2.7-5 6-5s6 1.7 6 5M16 8.5a3 3 0 010 6M21 20c0-2.5-1.5-4-3.5-4.5" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>',
 'notif': '<path d="M6 9a6 6 0 0112 0c0 5 2 6 2 6H4s2-1 2-6M10 19a2.2 2.2 0 004 0" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>',
 'offers': '<path d="M3 9l9-5 9 5-9 5-9-5zM3 9v6l9 5 9-5V9" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>',
 'reports': '<path d="M4 20V10M10 20V4M16 20v-8M22 20H2" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>',
 'reviews': '<path d="M12 2l3 6.6 7 .8-5.2 4.8L18.2 21 12 17.4 5.8 21l1.4-6.8L2 9.4l7-.8z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>',
 'team': '<circle cx="12" cy="7" r="3" stroke="currentColor" stroke-width="1.6"/><path d="M5 20c0-3.5 3-5.5 7-5.5s7 2 7 5.5" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/><path d="M12 14.5V17l-1.5 2L12 21l1.5-2L12 17" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round"/>',
 'payments': '<rect x="2" y="5" width="20" height="14" rx="3" stroke="currentColor" stroke-width="1.6"/><path d="M2 10h20M6 15h4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>',
 'appsettings': '<rect x="4" y="4" width="16" height="16" rx="4" stroke="currentColor" stroke-width="1.6"/><path d="M12 8.5v7M8.5 12h7" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>',
 'roles': '<path d="M12 2l8 4v6c0 5-3.5 8.5-8 10-4.5-1.5-8-5-8-10V6z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/><path d="M9 12l2 2 4-4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>',
 'audit': '<circle cx="12" cy="12" r="9" stroke="currentColor" stroke-width="1.6"/><path d="M12 7v5l3 3" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>',
 'settings': '<circle cx="12" cy="12" r="3.2" stroke="currentColor" stroke-width="1.6"/><path d="M19 12a7 7 0 00-.1-1.2l2-1.5-2-3.4-2.3 1a7 7 0 00-2-1.2L14.2 3h-4l-.4 2.7a7 7 0 00-2 1.2l-2.3-1-2 3.4 2 1.5a7 7 0 000 2.4l-2 1.5 2 3.4 2.3-1a7 7 0 002 1.2l.4 2.7h4l.4-2.7a7 7 0 002-1.2l2.3 1 2-3.4-2-1.5c.07-.4.1-.8.1-1.2z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>',
}

def page(title, crumb, active, content, extra_css='', nav_badges=None):
    nav_badges = nav_badges or {}
    items = [
        ('overview','المتابعة الرئيسية','a2'), ('orders','الطلبات والحجوزات','a3'),
        ('content','إدارة المحتوى','a4'), ('customers','العملاء','a5'),
        ('notif','مركز الإشعارات','a6'), ('offers','العروض والكوبونات','a7'),
        ('reports','التقارير والتحليلات','a8'), ('reviews','التقييمات','a9'),
        ('team','الفريق التشغيلي','a10'), ('payments','المدفوعات','a11'),
        ('appsettings','إعدادات التطبيق','a12'), ('roles','المستخدمون والأدوار','a13'),
        ('audit','سجل النشاط','a14'), ('settings','إعدادات اللوحة','a15'),
    ]
    nav = '<div class="navl">القائمة</div>'
    for key, label, scr in items:
        on = ' on' if scr == active else ''
        bd = f'<span class="bd">{nav_badges[key]}</span>' if key in nav_badges else ''
        nav += f'<div class="nv{on}">{_svg(NAV_ICONS[key])}<span>{label}</span>{bd}</div>'
    bell = _svg('<path d="M6 9a6 6 0 0112 0c0 5 2 6 2 6H4s2-1 2-6M10 19a2.2 2.2 0 004 0" stroke="#b8bfd4" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>')
    sicon = _svg('<circle cx="11" cy="11" r="7" stroke="#8b93ad" stroke-width="1.7"/><path d="M20 20l-3-3" stroke="#8b93ad" stroke-width="1.7" stroke-linecap="round"/>', w=13)
    body = f'''<div class="wrap">
<div class="side">
<div class="brand"><div class="lg">م</div><div><div class="t">لوحة مطعم الذوق</div><div class="s">مدعومة بمنصة AppForge</div></div></div>
{nav}
<div class="foot"><span class="av">ي</span><div><div class="n">يوسف نادر</div><div class="r">مدير عام</div></div></div>
</div>
<div class="main">
<div class="top"><div><div class="tt">{title}</div><div class="crumb">{crumb}</div></div>
<div class="srch">{sicon}<span>بحث سريع في اللوحة...</span></div>
<div class="tic">{bell}<span class="dot"></span></div>
<div class="btn pri">+ إجراء سريع</div>
</div>
<div class="content">{content}</div>
</div></div>'''
    return HEAD_A.replace('CONTENT_CSS', extra_css).replace('BODY_HTML', body)

def login_page(content, extra_css=''):
    body = f'<div style="display:flex;height:100vh;align-items:center;justify-content:center;position:relative;z-index:1">{content}</div>'
    return HEAD_A.replace('CONTENT_CSS', extra_css).replace('BODY_HTML', body)
