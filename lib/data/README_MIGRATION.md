# دليل ترحيل المستودعات إلى Firebase

يعتمد التطبيق على واجهات المستودعات ومزوّدات Riverpod. تستدعي الشاشات الواجهات عبر المزوّدات، لذلك يمكن استبدال التطبيقات الوهمية بتنفيذ Firebase مع إبقاء الشاشات دون تعديل.

## قائمة الترحيل

- [ ] أضف حزم `firebase_*` المطلوبة إلى `pubspec.yaml`، ثم هيّئ Firebase في نقطة تشغيل التطبيق.
- [ ] أنشئ تطبيقًا لكل واجهة مع الحفاظ على التواقيع غير المتزامنة:
  - `FirebaseGovernorateRepository` يطبّق `GovernorateRepository`.
  - `FirebaseSubRegionRepository` يطبّق `SubRegionRepository`.
  - `FirebaseHallRepository` يطبّق `HallRepository`، بما في ذلك جلب الدواوين وإنشاء ديوان.
  - `FirebaseEventRepository` يطبّق `EventRepository`، بما في ذلك جلب المناسبة وإنشاؤها وإنهاؤها.
  - `FirebaseUserRepository` يطبّق `UserRepository` لجلب المستخدمين وإنشاء ملفاتهم.
  - `FirebaseAuthRepository` يطبّق `AuthRepository` لتسجيل الدخول وإنشاء حساب المسؤول الفرعي.
- [ ] غيّر ربط واجهات المستودعات في `lib/data/providers.dart` من `Fake*Repository` إلى تطبيقات `Firebase*Repository`. تبقى الشاشات معتمدة على الواجهات نفسها.
- [ ] عند تفعيل الخرائط، استبدل تنفيذ `PlaceholderMapWidget` في `lib/core/widgets/placeholder_map_widget.dart` بـ `google_maps_flutter` في هذا الموضع وحده، مع إبقاء مدخلي الإحداثيات كما هما.

## ملاحظات

- مخازن Riverpod الحالية تحدّث الواجهة فورًا وتستدعي واجهات المستودعات للحفظ. عند استخدام Firebase، تُنفّذ عمليات الإنشاء والإنهاء في المستودعات، ثم تعيد المخازن قراءة البيانات أو تحدّث حالتها.
- لا حاجة إلى تعديل الشاشات ما دامت تطبيقات Firebase تحافظ على سلوك الواجهات وتواقيعها.
- لا تضف ملفات الخطوط قبل تجهيزها؛ تغيير الخط لاحقًا يمر عبر ثابت `kAppFontFamily` وإعدادات الأصول.
