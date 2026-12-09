# Fakahani — فاكهاني

تطبيق فاكهة مصري: فاكهة طازة توصلك لحد الباب، والدفع عند الاستلام.
A fresh-fruit e-commerce app for Egypt — Arabic/English, cash on delivery.

Version **2.0.0+4** · Package `com.hsmsoftware.fakahani` · Flutter + Cubit

## ما يقدمه التطبيق / Features

- تصفح وبحث وفلترة وترتيب، وتصنيفات وعروض موسمية و«قطفة النهاردة».
- سلة الأسبوع الجاهزة، وكوبونات خصم، ونقاط ولاء، وإهداء سلة.
- عناوين محفوظة ومواعيد توصيل، وسعر نهائي واضح قبل التأكيد
  (الدفع عند الاستلام فقط، رسوم توصيل ثابتة ٦٠ جنيهًا).
- تتبع حالة الطلب، إشعارات، إلغاء/تعديل قبل التحضير، إعادة طلب سابق.
- عربي/إنجليزي، وضع فاتح وداكن، حذف الحساب من داخل التطبيق.
- لوحة إدارة بسيطة (للحسابات المصرّح لها فقط) للمنتجات والطلبات والكوبونات.

## التقنية / Tech

- Flutter, Dart, Cubit (flutter_bloc) + get_it
- Firebase Auth, Cloud Firestore, Firebase Cloud Messaging,
  Firebase Remote Config (force-update / maintenance gate)
- Sentry (DSN via `--dart-define=SENTRY_DSN=...` only, never in code)
- cached_network_image + shimmer for product photography
- GitHub Actions CI (analyze + test) and Fastlane lanes

> ملحوظة صادقة: لا يوجد دفع إلكتروني في التطبيق حاليًا — الدفع عند الاستلام فقط.
> Honest note: there is no online payment in the app today — cash on delivery only.

## التشغيل / Run

```sh
flutter pub get
flutter run \
  --dart-define=WEB_CLIENT_ID=<google-web-client-id> \
  --dart-define=IOS_CLIENT_ID=<google-ios-client-id> \
  --dart-define=SENTRY_DSN=<optional-sentry-dsn>
```

Firebase configuration files (`google-services.json`,
`GoogleService-Info.plist`) belong to the owner's Firebase project and are
registered for `com.hsmsoftware.fakahani`.

## الإصدار / Release

- Android: `cd android && bundle exec fastlane android build|beta|release`
- iOS: `cd ios && bundle exec fastlane ios build|beta|release`
- App Distribution needs `FIREBASE_ANDROID_APP_ID` and
  `FIREBASE_CLI_TOKEN` in the environment / CI secrets.
- Launcher icons: `python3 tool/generate_app_icons.py`
  (source: `assets/icon/app_icon.svg`).

## التواصل / Contact

- GitHub: <https://github.com/HusseinMohamed99/Fakahani>
