# إعداد Firebase

## خدمات Firebase المستخدمة

- Firebase Authentication لتسجيل دخول المسؤولين بالبريد وكلمة المرور.
- Cloud Firestore لتخزين المحافظات والمناطق والدواوين والمناسبات وملفات المستخدمين.
- تبقى الشاشات معتمدة على واجهات المستودعات في `repositories/`، وربط Riverpod في `providers.dart` يستخدم تطبيقات Firebase.

## إعداد Android

1. تأكد أن `android/app/google-services.json` تابع للمشروع `nashmy-jo` ومسجل لحزمة Android `nshmy.jo`.
2. أنشئ قاعدة Cloud Firestore في Firebase Console.
3. فعّل مزود تسجيل الدخول Email/Password من إعدادات Firebase Authentication.
4. من حساب Firebase الذي يملك صلاحية على المشروع، انشر القواعد بالأمر:

   `firebase deploy --only firestore:rules --project nashmy-jo`

## إنشاء المسؤول الرئيسي أول مرة

Firebase Authentication يتطلب بريدًا وكلمة مرور. تبقي شاشة التطبيق حقل اسم المستخدم، وتحوله طبقة المصادقة إلى بريد داخلي ثابت بالشكل التالي:

`<اسم-المستخدم>@nashmy-jo.firebaseapp.com`

من Firebase Console:

1. أنشئ حساب المسؤول الرئيسي ببريد `admin@nashmy-jo.firebaseapp.com` وكلمة مرور تختارها.
2. انسخ UID للحساب من Authentication.
3. أنشئ مستندًا في `users` يكون معرّفه UID نفسه، والحقول:
   - `id`: UID
   - `role`: `mainAdmin`
   - `username`: `admin`
   - `hallId`: `null`

بعد أول دخول للمسؤول الرئيسي، يستورد التطبيق بيانات البداية الموجودة في `data/fake/` مرة واحدة لكل مجموعة Firestore فارغة. المجموعات غير الفارغة لا تتغير. لا تُستورد كلمات مرور المستخدمين الوهمية.

## بنية Firestore

المجموعات وأسماء الحقول تطابق نماذج Dart:

- `governorates/{id}`
- `subRegions/{id}` — يتضمن `governorateId`
- `halls/{id}` — يتضمن `governorateId` و`subRegionId` و`subAdminId`
- `events/{id}` — يتضمن `hallId` و`type` و`startAt` و`endAt` و`isActive` و`createdBy`
- `users/{uid}` — يتضمن `role` و`username` و`hallId`
- `workers/{workerId}` — يتضمن `name` و`phone` و`birthday` و`serviceId` و`governorateId` و`subRegionId`

إنشاء حساب مسؤول فرعي يتم عبر Firebase Authentication على نسخة ثانوية من Firebase لتبقى جلسة المسؤول الرئيسي فعالة. ثم يحفظ التطبيق ملفه في `users` ويربط UID الخاص به بالديوان.

## ملاحظات

- لا تضع كلمات مرور أو مفاتيح خدمة Firebase في المستودع. ملف `google-services.json` إعداد عميل Android وليس مفتاح خدمة؛ تحكم الوصول الفعلي يتم بقواعد Firestore.
- قواعد `firestore.rules` تسمح بقراءة بيانات الدواوين والمناسبات للزوار، وتحصر الكتابة على المسؤول الرئيسي أو المسؤول الفرعي ضمن ديوانه.
- يستطيع الزوار قراءة مجموعة `workers`، بينما تقتصر إضافتها وتعديلها وحذفها على المسؤول الرئيسي. بعد تحديث القواعد انشرها بالأمر `firebase deploy --only firestore:rules --project nashmy-jo`.
- بيانات اختيار المنطقة تبقى محفوظة محليًا على Android.
- تهيئة الخط والخرائط والإشعارات مستقلة عن Firebase وتبقى حسب إعداداتها الحالية.
