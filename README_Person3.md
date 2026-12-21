# Person 3 — Trip Planning + Real-Time Chatting

الملفات الجديدة فقط، مبنية على النسخة الموجودة داخل travel app.rar.
لا تستبدل main.dart أو أي ملف موجود. شاشة My Saved Trips القديمة الخاصة بـ Person 2 تظل كما هي.

## 1. إضافة الملفات وتشغيل جزء Person 3

1. فك الضغط عن هذا الملف.
2. انسخ محتويات مجلد lib إلى مجلد lib في مشروع travel_app الأصلي. ادمج المجلدات؛ الملفات كلها أسماء جديدة. لا تستبدل أي ملف.
3. من Terminal داخل مجلد المشروع:

```bash
flutter pub get
flutter run -t lib/person3_main.dart
```

هذا الملف نقطة تشغيل منفصلة للاختبار، يستخدم تسجيل الدخول وواجهة Profile من Person 1 و Firebase options والثيم الموجودين بالفعل. بعد تسجيل الدخول يفتح My Trips مباشرة. لا يحتاج تعديل main.dart ولا إضافة dependencies.

## 2. الربط في النسخة النهائية (Person 5)

في الشاشة التي سيختارها مسؤول Integration، يضيف import:

```dart
import 'package:travel_app/screens/planned_trips_screen.dart';
```

ثم يربط زر My Trips الموجود/الجديد بهذا الانتقال:

```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const PlannedTripsScreen()),
);
```

من My Trips يمكن فتح Create Trip أو Trip Details أو Travel Chat. لا يتم تغيير شاشة Smart Trip Planner أو البيانات المحلية الخاصة بها؛ حفظ الـ AI itineraries منفصل عن الرحلات اليدوية.

## 3. Firestore

- الرحلات: `users/{uid}/plannedTrips/{tripId}` — destination, startDate, numberOfDays.
- الشات الجماعي: `travelMessages/{messageId}` — senderId, senderName, text, sentAt.
- يتم جلب الرحلات والرسائل وتحديث التفاصيل باستخدام snapshots و StreamBuilder.
- نهاية الرحلة محسوبة من تاريخ البداية وعدد الأيام (اليوم الأول محسوب).
- اخترت حد 1 إلى 365 يوم للرحلة، و500 حرف للرسالة، والشات يعرض أحدث 100 رسالة. نصوص الشات مرئية لكل المستخدمين المسجلين، وليست رسائل خاصة.
- لا يتم إضافة API أو Media Sharing أو FCM أو مكتبة جديدة لأنها ليست مسؤولية Person 3.

### تنسيق قواعد Firestore مع Person 1

لو قواعد Firestore الحالية لا تسمح بالمسارات الجديدة، مطلوب من Person 1 إدراج القواعد التالية **داخل** `match /databases/{database}/documents` في قواعد الفريق الحالية ومراجعة عدم وجود قواعد عامة تسمح بالوصول غير المصرح به. هذا ليس ملفاً بديلاً عن قواعد الفريق؛ لا تستبدلها ولا تفعل Test Mode.

```
match /users/{uid}/plannedTrips/{tripId} {
  allow read, delete: if request.auth != null && request.auth.uid == uid;
  allow create, update: if request.auth != null
    && request.auth.uid == uid
    && request.resource.data.keys().hasOnly(['destination', 'startDate', 'numberOfDays'])
    && request.resource.data.destination is string
    && request.resource.data.destination.size() > 0
    && request.resource.data.destination.size() <= 100
    && request.resource.data.startDate is timestamp
    && request.resource.data.numberOfDays is int
    && request.resource.data.numberOfDays >= 1
    && request.resource.data.numberOfDays <= 365;
}
match /travelMessages/{messageId} {
  allow read: if request.auth != null;
  allow create: if request.auth != null
    && request.resource.data.keys().hasOnly(['senderId', 'senderName', 'text', 'sentAt'])
    && request.resource.data.senderId == request.auth.uid
    && request.resource.data.senderName is string
    && request.resource.data.text is string
    && request.resource.data.text.size() > 0
    && request.resource.data.text.size() <= 500
    && request.resource.data.sentAt == request.time;
}
```

## 4. خطوات اختبار يدوية قبل التسليم

- سجل الدخول وافتح My Trips؛ أنشئ رحلة باختيار وجهة وتاريخ وعدد الأيام، وتأكد أنها تظهر فوراً.
- جرب حفظ رحلة دون وجهة أو تاريخ، أو بعدد أيام صفر؛ يجب أن يرفض النموذج.
- افتح التفاصيل، عدل التاريخ والمدة أو الوجهة، ثم راجع التغيير مباشرة؛ احذف الرحلة بعد التأكيد.
- أغلق التطبيق وافتحه وتأكد أن الرحلات محفوظة في Firestore. افتح نفس الحساب على جهاز آخر وتأكد من التحديث المباشر.
- افتح الشات بحسابين مختلفين على جهازين؛ أرسل رسالة من حساب وتأكد من ظهورها فوراً للآخر. جرب الرسالة الفارغة.
- تأكد بحساب آخر أنه لا يرى الرحلات الخاصة بالحساب الأول.

ملاحظة: تم فحص بنية الملفات ومقارنتها بالمشروع الأصلي ومراجعة الربط برمجياً، لكن لا يوجد Flutter SDK في بيئة إعداد هذه الملفات ولم يتم تشغيل تطبيق فعلي أو اختبار Firebase الحي هنا. نفذ الخطوات السابقة على الجهاز عندك بعد التأكد من تفعيل Firestore والقواعد المناسبة.
