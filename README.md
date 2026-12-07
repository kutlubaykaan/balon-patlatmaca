# Balon Patlatmaca

Flutter ile yazılmış bir mobil mini oyun (iOS + Android). Balonlar aşağıdan süzülür, oyuncu kaçmadan dokunup patlatır.

## Oyun modları

| Mod | Kural |
|---|---|
| **Klasik** | 3 can. Kaçan normal balon ya da patlatılan bomba 1 can götürür. |
| **Süreli** | 60 saniye. Kaçan balon ceza getirmez, bomba 5 saniye düşürür. |

**Balonlar:** normal +1, altın +5 (küçük ve hızlı), bomba (2. seviyeden sonra çıkar, dokunma!).
**Kombo:** 0,9 sn içinde art arda patlatınca her 3 patlatmada çarpan 1 artar (en fazla ×5).
**Seviye:** her 15 balonda bir seviye atlanır. Balonlar hızlanır ve daha sık çıkar.

Ayrıca dokununca titreşim, en iyi skor kaydı (her mod için ayrı), uygulama arka plana geçince otomatik duraklatma ve gece/gündüz teması (sistem temasına göre) var.

## Kurulum

Flutter 3.22 veya üstü gerekir.

```bash
cd balon_patlatmaca
# android/ ve ios/ klasörlerini oluşturur (lib/ ve pubspec.yaml'a dokunmaz)
flutter create . --platforms=android,ios --org com.ornek --project-name balon_patlatmaca
flutter pub get
flutter test        # oyun mantığı testleri
flutter run         # bağlı telefon ya da emülatörde çalıştırır
```

Mağaza derlemesi için:

```bash
flutter build appbundle   # Google Play
flutter build ipa         # App Store (macOS + Xcode gerekir)
```

## Proje yapısı

```
lib/
  main.dart                 Uygulama girişi, tema, dikey mod
  theme.dart                Renkler ve renk yardımcıları
  models/entities.dart      Balon, parçacık, yüzen yazı, bulut
  game/game_controller.dart Oyun mantığı (üretim, hareket, dokunma, puan, can, süre)
  game/game_painter.dart    Gökyüzü, balon ve efekt çizimi (CustomPainter)
  widgets/game_view.dart    Oyun döngüsü (Ticker) + dokunma algılama
  widgets/ui.dart           Kart, buton, etiket, küçük balon bileşenleri
  screens/home_screen.dart  Ana menü (arka planda süzülen balonlar)
  screens/game_screen.dart  Oyun ekranı, üst bilgi, mola ve oyun sonu
  services/score_store.dart En iyi skorlar (shared_preferences)
test/
  game_controller_test.dart
```

Oyun mantığı (`GameController`) çizimden ayrı tutuldu. Bu yüzden yeni mod, güçlendirici veya ses eklemek tek bir yerden yapılabilir.

## Sonraki adımlar için fikirler

- Ses efektleri (`audioplayers` paketi + `assets/sfx/pop.mp3`)
- Uygulama ikonu ve açılış ekranı (`flutter_launcher_icons`, `flutter_native_splash`)
- Güçlendiriciler: dondurma, yavaşlatma, çoklu patlatma
