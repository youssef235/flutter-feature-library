# Deploy log

Every deploy this repo makes goes through `tools/deploy_pages.sh`, which writes
one row here. Production rows are the ones that changed the live site; each
needs the client's written order in the run that made it.

## الحواجز (كلها في `tools/deploy_pages.sh`، مش وعود)

1. **فصل البيئات**: التجارب بتروح مشروع `banna-web-experiments`، والإنتاج
   `app-builder-demo`. السكربت مش بيسمح لتجربة إنها تسمّي مشروع الإنتاج.
2. **`--confirm-production`**: الإنتاج مش بيشتغل من غيره، والسكربت بيطبع اسم
   المشروع والفرع والرابط والكوميت **قبل** ما يرفع حاجة.
3. **بصمة بعد كل نشر**: بيقارن sha256 لـ`index.html` المنشور مع المحلي، و
   `version.txt` مع الكوميت. الاختلاف = خروج بـ3 و«ALERT». التعذّر من القراءة
   خروج بـ4 و«UNREADABLE». مفيش حالة نجاح من غير تطابق.
4. **أمر مكتوب + سجل**: الإنتاج محتاج `--order "<نص أمر العميل>"`، وكل نشر
   (إنتاج أو تجربة) بيتسجل صف في الجدول تحت.

| time (UTC) | environment | project | branch | commit | deployment | fingerprint |
|---|---|---|---|---|---|---|
| 2026-12-10T19:24:21Z | experiment | banna-web-experiments | web-first-load-baseline | ecff6a8 | https://784847b7.banna-web-experiments.pages.dev | MISMATCH |
| 2026-12-10T19:25:14Z | experiment | banna-web-experiments | web-first-load-baseline | ecff6a8 | https://d6e6be4a.banna-web-experiments.pages.dev | UNREADABLE |
| 2026-12-10T19:28:10Z | experiment | banna-web-experiments | timing-beacon-off | 6cc19cc | https://6da97c33.banna-web-experiments.pages.dev | UNREADABLE |
| 2026-12-10T19:29:27Z | experiment | banna-web-experiments | timing-beacon-off | 6cc19cc | https://75bbf51a.banna-web-experiments.pages.dev | UNREADABLE |
| 2026-12-10T19:30:38Z | experiment | banna-web-experiments | web-timing-beacon-off | 6cc19cc | https://832441fd.banna-web-experiments.pages.dev | UNREADABLE |
| 2026-12-10T19:31:50Z | experiment | banna-web-experiments | experiment | 6cc19cc | https://8035a5d0.banna-web-experiments.pages.dev | UNREADABLE |
