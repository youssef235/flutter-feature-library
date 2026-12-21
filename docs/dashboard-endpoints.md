# خرايط اللوحة: كل صفحة والـendpoints اللي بتناديها

مستخرجة من كود اللوحة نفسه (`app/lib/ui/dash/*` + ملفات `*_admin_api.dart`)، لأن
الباك-إند المحلي اللي عندنا (`app-builder-backend`) موقف عند «Batch 26» ومفيهوش
كونترولرز الـ`*-admin`، فالكود ده هو المصدر الوحيد المتاح للعقد الحقيقي.

الغرض: الباك-إند يحط على كل مسار تحقق من (١) ملكية الـ`appId` لصاحب الجلسة،
(٢) إن الفيتشر المذكور مفعّل في التطبيق، وإلا ٤٠٣.

كل المسارات تحت `/api/v1`. كلها محتاجة `Authorization: Bearer <session>`.
`{appId}` و`{userId}` هما اللي بيتأكدوا في الباك-إند.

## الصفحات اللي مش فيتشرز

| الصفحة | المسار في اللوحة | الفيتشرز | الـendpoints |
|---|---|---|---|
| المتابعة | `#/apps/{appId}/overview` | — (بتظهر لكل تطبيق) | `GET /owner-admin/{appId}/reports/summary`<br>`GET /owner-admin/{appId}/orders?page&size` (لو فيه فيتشر طلبات)<br>`GET /booking-admin/{appId}/bookings?page&size` (لو فيه فيتشر حجوزات ومفيش طلبات) |
| إعدادات اللوحة | `#/apps/{appId}/settings` | — | مفيش نداءات سيرفر: بتقرا من `AppsStore` على الجهاز |

## صفحات المتجر / المطعم

| الصفحة | المسار | الفيتشرز اللي بتجيبها | الـendpoints |
|---|---|---|---|
| المنتجات | `/products` | `store_catalog` أو `catalog` | متجر: `GET /store-admin/{appId}/products?page&size` · `POST /store-admin/{appId}/products` · `PUT /store-admin/{appId}/products/{id}` · `DELETE /store-admin/{appId}/products/{id}` · `POST /store-admin/{appId}/demo-content`<br>مطعم (منيو): `GET /restaurant-admin/{appId}/items` · `POST /restaurant-admin/{appId}/items` · `PUT/DELETE /restaurant-admin/{appId}/items/{id}` |
| الأقسام | `/categories` | `store_catalog` أو `catalog` | متجر: `GET /store-admin/{appId}/categories`<br>مطعم: `GET /restaurant-admin/{appId}/categories` · `POST /restaurant-admin/{appId}/categories` · `PUT/DELETE /restaurant-admin/{appId}/categories/{id}` |
| البنرات | `/banners` | `banners` | `GET /apps/{userId}/{appId}/banners` · `POST /apps/{userId}/{appId}/banners` · `PUT /apps/{userId}/{appId}/banners/{bannerId}` · `PUT /apps/{userId}/{appId}/banners/order` · `DELETE /apps/{userId}/{appId}/banners/{bannerId}` · `GET /store-admin/{appId}/banner` (البنر القديم المفرد) · `POST /media/upload` |
| الكوبونات | `/coupons` | `coupons` أو `store_coupons` | `GET /store-admin/{appId}/coupons` · `POST /store-admin/{appId}/coupons` · `PUT /store-admin/{appId}/coupons/{code}` · `DELETE /store-admin/{appId}/coupons/{code}` · `GET /store-admin/{appId}/coupons/{code}/uses` |
| الولاء | `/loyalty` | `loyalty` | `GET /loyalty-admin/{appId}/members?page&size` · `GET /loyalty-admin/{appId}/members/{userId}` · `POST /loyalty-admin/{appId}/members/{userId}/points` |
| الإشعارات | `/notifications` | `notifications` | `GET /store-admin/{appId}/notifications?page&size` · `POST /store-admin/{appId}/notifications` |
| الدعم | `/support` | `support` أو `store_support` | `GET /support-admin/{appId}/threads` · `GET /support-admin/{appId}/threads/{userId}` · `POST /support-admin/{appId}/threads/{userId}/messages` |
| استعادة كلمة المرور | `/password-resets` | `auth` | `GET /{family}-admin/{appId}/password-resets` · `POST /{family}-admin/{appId}/password-resets/...` (إصدار كود) |
| مدن التوصيل | `/shipping-cities` | `cart` أو `store_cart` | `GET /store-admin/{appId}/shipping-cities` · `POST /store-admin/{appId}/shipping-cities` · `PUT /store-admin/{appId}/shipping-cities/{cityId}` · `DELETE /store-admin/{appId}/shipping-cities/{cityId}` |
| إعدادات الدفع | `/payments` | `payment` أو `store_payment` | `GET /payments/settings/{userId}/apps/{appId}` · `PUT /payments/settings/{userId}/apps/{appId}` · `POST /payments/settings/{userId}/apps/{appId}/test` · `DELETE` على نفس المسار (مسح الإعدادات) |
| الطلبات | `/orders-admin` | `orders` أو `store_orders` | `GET /owner-admin/{appId}/orders?page&size` · `PATCH /owner-admin/{appId}/orders/{orderId}/status` |
| العملاء | `/customers` | `auth` | `GET /owner-admin/{appId}/customers?page&size` |
| التقارير | `/reports` | أي فيتشر طلبات أو حجوزات | `GET /owner-admin/{appId}/reports/summary` |
| المراجعات | `/reviews` | `rating` أو `booking_rating` | `GET /owner-admin/{appId}/reviews?page&size` · `POST /booking-admin/{appId}/reviews/{id}/reply` |

## صفحات الحجوزات

| الصفحة | المسار | الفيتشرز | الـendpoints |
|---|---|---|---|
| الحجوزات | `/bookings` | أي فيتشر `booking_*` أو `my_bookings` | `GET /booking-admin/{appId}/bookings?page&size&status` · `GET /booking-admin/{appId}/bookings/{bookingId}` · `PATCH /booking-admin/{appId}/bookings/{id}/status` |
| إعدادات الحجز | `/booking-settings` | نفس المجموعة | `GET /booking-admin/{appId}/settings` · `PUT /booking-admin/{appId}/settings` |
| استفسارات الحجز | `/booking-chats` | `booking_chat` | `GET /booking-admin/{appId}/chats` · `GET /booking-admin/{appId}/chats/{userId}` · `POST /booking-admin/{appId}/chats/{userId}` |
| تذكيرات الحجز | `/booking-reminders` | `booking_reminders` | `GET /booking-admin/{appId}/reminders` · `PUT /booking-admin/{appId}/reminders/{userId}` |
| التخصصات | `/specialties` | `booking_catalog` | `GET/POST /booking-admin/{appId}/specialties` · `PUT/DELETE /booking-admin/{appId}/specialties/{id}` |
| الخدمات | `/services` | `booking_catalog` | `GET/POST /booking-admin/{appId}/services` · `PUT/DELETE /booking-admin/{appId}/services/{id}` |
| الأخصائيين | `/specialists` | `booking_catalog` | `GET/POST /booking-admin/{appId}/specialists` · `PUT/DELETE /booking-admin/{appId}/specialists/{id}` |
| الفروع | `/venues` | `booking_branches` أو `booking_catalog` | `GET/POST /booking-admin/{appId}/venues` · `PUT/DELETE /booking-admin/{appId}/venues/{id}` |

## ملاحظات للباك-إند

1. **`{family}` في استعادة كلمة المرور** بيتحدد من نوع التطبيق في الكلاينت
   (`store`/`restaurant`/`booking`) → المسار بيطلع `store-admin` أو
   `restaurant-admin` أو `booking-admin`. ده المكان الوحيد اللي الصفحة بتخمّن فيه
   عيلة المسار، فالأمان إن السيرفر يتحقق من إن `appId` فعلاً من العيلة دي،
   وإلا أي عيلة تنفع على أي تطبيق.
2. **البنرات** مساراتها في عيلة `apps` مش `store-admin`، وبتاخد `userId` كمان:
   لازم السيرفر يتأكد إن `userId` = صاحب الجلسة **و** إن `appId` بتاعه.
3. **إعدادات الدفع** مساراتها تحت `/payments/settings/{userId}/apps/{appId}`:
   نفس التحقق المزدوج، وزيادة إن فيتشر الدفع مفعّل في التطبيق.
4. **`/media/upload`** مشترك بين المنتجات والبنرات؛ بياخد `appId` في الـfields،
   فالملكية لازم تتأكد منه هو كمان.
5. **`POST /store-admin/{appId}/demo-content`** بيكتب بيانات تجريبية جوه التطبيق —
   أخطر مسار كتابة في اللوحة من ناحية إساءة الاستخدام، ويستاهل تحقق ملكية صريح.
6. كل صفحات اللوحة بتقرا الـ`appId` من الرابط، فملكية الـ`appId` هي بوابة الأمان
   الحقيقية: من غيرها أي حد بيعرف `appId` يقدر يقرا أو يكتب بيانات تطبيق غيره.

## بوابة الصفحة: المميزات مش العائلة

الجدول فوق بيقول لكل صفحة الفيتشرز اللي بتظهر عليها. القاعدة اللي اللوحة بتمشي
عليها دلوقتي (`StorePageKind.showsFor` في `app/lib/ui/dash/`):

1. الصفحة بتظهر لو التطبيق فيه **فيتشر** من فيتشرز الصفحة — مش لو نوعه
   `store` أو `restaurant` أو `booking`. تطبيق صيدلية فيه `store_catalog` بياخد
   صفحات المنتجات والأقسام زي أي متجر.
2. الباك-إند بيرد بـ**`FEATURE_NOT_ENABLED`** لما العيلة تظبط والفيتشر مش مفعّل
   في التطبيق، و**`NOT_APP_FAMILY`** لما التطبيق مش من العيلة أصلاً. الاتنين
   معناهم «الصفحة دي مش للتطبيق ده»، واللوحة بتعدّي للبوابة اللي بعدها في
   الاتنين.
3. قبل ٢١ ديسمبر كانت اللوحة بتعدّي على `NOT_APP_FAMILY` بس. فصفحة كانت بتفضل
   تعرض ٤٠٣ من `FEATURE_NOT_ENABLED` وكأنها صفحة معطوبة — والخطأ الحقيقي إن
   الفيتشر مش مفعّل، أو إن الصفحة مش من فيتشرز التطبيق.

**درس اتكرر:** ٤٠٣ مش «مقصود» غير لما يتجرب **نفس صاحب التطبيق** على endpoint
تاني في نفس المسار ويتقري الكود. الـ٤٠٣ على `/store-admin/{appId}/products` كان
`FEATURE_NOT_ENABLED` على فيتشر اسمه `catalog`، مش رفض صلاحية — والتطبيق كان
فيه `store_catalog`، والفيتشر اللي البوابة بتسأل عنه اسمه مختلف.
