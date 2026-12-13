# Cholpon Academy — mobil ilova

O‘quvchilar uchun Flutter ilovasi. Barcha ma’lumotlar cholpon.uz saytining
`/api/v1` API’sidan keladi (Laravel + Sanctum tokenlari).

## Imkoniyatlar

- Ro‘yxatdan o‘tish, kirish, chiqish (token telefonda saqlanadi)
- Til → davlat → kasb yo‘nalishini tanlash
- Bosh sahifa: davom ettirish, seriya, statistika, tavsiya etilgan kurslar
- Kurslar: yo‘nalishim / kurslarim / barchasi + qidiruv
- Kurs sahifasi: bepul va yopiq darslar, progress, sotib olish
- Dars pleyeri: yuklangan videolar ilova ichida, YouTube/Vimeo pleyerda; “Darsni tugatdim”
- Payme orqali to‘lov: buyurtma, to‘lov sahifasi, qaytganda holat avtomatik yangilanadi
- Natijalar: 7 kunlik grafik, kurslar bo‘yicha progress
- Mentorga savol, buyurtmalar tarixi, profil

## Server manzili

Ilova sukut bo‘yicha **https://cholpon.uz** ga ulanadi (`lib/config.dart`).
Hech qanday qo‘shimcha parametr kerak emas:

```
flutter build apk --release
flutter build appbundle --release
flutter build web --release
```

Release build faqat HTTPS bilan ishlaydi (oddiy HTTP faqat debug build’da ruxsat etilgan).

## Lokal ishga tushirish

1. Saytni ishga tushiring (Laravel loyiha papkasida):

   ```
   php artisan migrate
   php artisan serve --host=0.0.0.0 --port=8010
   ```

2. Ilovani lokal serverga yo‘naltiring:

   | Qurilma | Buyruq |
   |---|---|
   | Android emulyator | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8010` |
   | iOS simulyator / desktop | `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8010` |
   | Brauzer | `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8010` |
   | Haqiqiy telefon (bir Wi‑Fi’da) | `flutter run --dart-define=API_BASE_URL=http://<kompyuter-IP>:8010` |

## Tuzilma

```
lib/
  config.dart          server manzili (API_BASE_URL)
  api/api_client.dart  HTTP + xatolarni o‘zbekcha xabarga aylantirish
  models/models.dart   API ma’lumot modellari
  state/session.dart   kirgan foydalanuvchi, token, ma’lumot yangilanish signali
  theme/               brend ranglari (navy + bronza) va mavzu
  widgets/             logo, kartalar, grafik, umumiy holatlar
  screens/             auth, onboarding, home, courses, lessons, orders, progress, profile, mentor
```

## Testlar

```
flutter analyze
flutter test
```

Eski (mock ma’lumotli) versiya `lib_zaxira_2026-12-10.zip` faylida saqlangan.
