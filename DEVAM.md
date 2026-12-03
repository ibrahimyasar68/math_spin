# Buradan devam — MathSpin (Flutter çocuk matematik oyunu)

Proje dizini: `/Users/ibrahimyasar/Desktop/mathSpin`
Depo: https://github.com/ibrahimyasar68/math_spin — yerel `main` ile
`origin/main` senkron; son push **5 Eyl 2026**, `d9c9253` (İngilizce
mağaza metni).
Flutter 3.47.9, null-safe, setState tabanlı. `flutter analyze` temiz, **47 test geçiyor**.

## Yapı

```
lib/main.dart
screens/  home, game, result, settings, cake_celebration, victory
widgets/  slot_reel, confetti_overlay, starry_background, candy_button,
          feedback_badge, mascot, avatar_picker, puzzle_panel, puzzle_board,
          animal_paintings (12 hayvan)
models/   question.dart, puzzle_image.dart
services/ audio_service, question_generator, avatar_store, progress_store,
          settings_store, puzzle_store
assets/   icon/, sounds/ (clap, wrong, spin), google_fonts/ (Baloo2 + Nunito)
privacy/index.html   -> GitHub Pages ile yayında
store/listing_en.md  -> İngilizce mağaza metni (kopyala-yapıştır hazır)
store/listing_tr.md  -> Türkçe kısa açıklama (ad + tam açıklama Console'dan
                        doldurulacak)
tools/ikon_duzelt.py -> ikon kart izini temizleyen betik
IMZALAMA.md          -> anahtar yedekleme ve doğrulama (parola içermez)
README.md            -> depo ön kapısı; 5 Eyl 2026'da güncel oyuna göre yenilendi
test/     10 dosya
```

## Oyun planı sürümleri

**Yürürlükteki plan: 2 bloklu.** 28 Ağu 2026'da 3 ve 4 basamaklı bantlar
(eski kategori 21–40) plandan çıkarıldı; kod da aynı gün buna göre değişti.
4 bloklu sürüm aşağıda arşiv olarak duruyor — geri dönülmek istenirse
`bandCount` ve `_band` oradaki değerlere döner.

## Oyun mekaniği — 4 BLOKLU SÜRÜM (arşiv, 28 Ağu 2026'ya kadar yürürlükteydi)

> Bu plan **artık uygulanmıyor**; kod 2 bloklu sürümü çalıştırıyor. Aşağıdaki
> tablo yalnızca kayıt amaçlı duruyor.
> Görsel çizelge (4 bloklu): https://claude.ai/code/artifact/17f88b95-ef57-41b1-aa00-7c9798e97359

**40 kategori**, 15'lik değil **10'luk 4 bant**. Toplam **340 soru**.

| Sıra | Soru | İşlemler | Blok 1 | Blok 2 | Blok 3 | Blok 4 |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 1-3 | 10 | + − | K1-3 | K11-13 | K21-23 | K31-33 |
| 4-5 | 10 | + − × | K4-5 | K14-15 | K24-25 | K34-35 |
| 6 | 9 | + − × ÷ | K6 | K16 | K26 | K36 |
| 7 | 8 | + − × ÷ | K7 | K17 | K27 | K37 |
| 8 | 7 | + − × ÷ | K8 | K18 | K28 | K38 |
| 9 | 6 | + − × ÷ | K9 | K19 | K29 | K39 |
| 10 | 5 | + − × ÷ | K10 | K20 | K30 | K40 |

Basamaklar: Blok 1 (K1-10) 1 basamak · Blok 2 (K11-20) 2 · Blok 3 (K21-30) 3
(+%10 oranında 1-2 basamaklı karışım) · Blok 4 (K31-40) 4 (+%15 oranında 1-3).

- **Puanlama yüzde**: doğru/toplam × 100, baraj **%80**. (Sabit "10 puan" kuralı
  soru adedi düşünce çalışmıyordu; 7 soruluk kategoride baraj asla geçilemezdi.)
- Barajın yan etkisi: hata hakkı soru adedine bağlı. Sırası 1-5 olan
  kategorilerde 10 soruda **2** yanlış hakkı var; 6. sıradan itibaren
  **tek yanlış** hakkı kalıyor (9/8/7/6/5 soruda sırasıyla 8/7/6/5/4 doğru
  gerekiyor). Yani bandın sonu hem işlem hem tolerans olarak sertleşiyor.
- Karışım kararı **soru başına** verilir — sayı başına verilseydi çıkarmadaki
  `a >= b` takası oranı bozardı.
- Çarpan/bölen 2-9; bölmeler tam bölünür; çıkarmada sonuç negatif olmaz.
- Soru iki biçimde gelir: `A op B = ?` veya `A op ? = C`.

## Oyun mekaniği — 2 BLOKLU SÜRÜM (yürürlükte, 28 Ağu 2026'dan beri)

**20 kategori**, 10'luk **2 bant**. Her kategoride **5 soru**, toplam
**100 soru** (bant başına 50).

Soru adedi eskiden bant içinde 10'dan 5'e kademeli azalıyordu; **28 Ağu 2026'da
kaldırıldı** — her kategori aynı uzunlukta, tek değişen zorluk.

| Sıra | Soru | Geçmek için | Hata hakkı | İşlemler | Blok 1 | Blok 2 |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 1-3 | 5 | 4 | 1 | + − | K1-3 | K11-13 |
| 4-5 | 5 | 4 | 1 | + − × | K4-5 | K14-15 |
| 6-10 | 5 | 4 | 1 | + − × ÷ | K6-10 | K16-20 |

**Barajın anlamı değişti:** 5 soruda %80 = 4 doğru, yani **her kategoride tek
yanlış hakkı** var. Eskiden bandın ilk beş kategorisinde 10 soruda 2 yanlış
hakkı vardı; artık baştan sona tek. İstenirse baraj `ResultScreen._passScore`
ile gevşetilir (%60 → 3 doğru yeter).

Görsel çizelge (2 bloklu):
https://claude.ai/code/artifact/bf3c4962-654a-4482-a585-f0fa0bae287c

Basamaklar: **Blok 1 (K1-10) 1 basamak (1-9)** · **Blok 2 (K11-20) 2 basamak
(10-99), %5 oranında tek basamaklı karışım**. Blok 1'de karışım yok ve
olamaz — 1 basamağın altına inilecek aralık yok, `_operandRange` içindeki
`digits > 1` koşulu o bandı zaten dışarıda bırakır. Oran düşük tutuldu: amaç
zorluğu seyreltmek değil, iki basamaklı sorularda tekdüzeliği kırmak.

Değişmeyenler: yüzde puanlama ve %80 barajı, iki soru biçimi (`A op B = ?` / `A op ? = C`), çarpan-bölen 2-9, tam bölünen
bölmeler, negatif olmayan çıkarma.

**Geçiş notu:** `ProgressStore.init` kayıtlı kategoriyi `1..maxCategory`
aralığına kırptığı için, eski sürümde 21+ kategoriye gelmiş test cihazları
açılışta sessizce **K20'ye** düşer. Ayrı bir göç kodu gerekmedi.

## Yapboz — kategori geçişi (28 Ağu 2026)

Kategori **matematik puanıyla geçilmiyor**. Her kategoriye 12 hayvandan biri
atanır, resim **10 gerçek yapboz parçasına** bölünür ve kapalı durur.

| Olay | Sonuç |
|---|---|
| Puan **≥ %80** | Rastgele **bir parça açılır** + **4 şık** sorulur (doğru + 3 rastgele yanlış) |
| Puan **< %80** | **Yapboz hiç gösterilmez**: "BAŞARISIZ" notu, kategori baştan tekrar edilir |
| Tahmin **doğru** | Kategori geçilir → pasta → sonraki kategori |
| Tahmin **yanlış** | Kategori aynı kalır, açık parçalar korunur |

Akış: oyun → **sonuç ekranı (yapboz içinde)** → oyun. Yapbozun ayrı ekranı yok;
iki oyun arasında tek durak olsun diye sonuç ekranının gövdesine kondu
(`widgets/puzzle_panel.dart`). Yer açmak için soru soru özet listesi yerini
✓/✗ rozet şeridine bıraktı.

**İlk sürümde oturmayan dört şey ve çözümleri** (hepsi bu revizyonda):

1. *Tahmin çok kolaydı* — 3 resim vardı ve şıklar hep aynı üçüydü. Havuz
   **12 hayvana** çıktı ve şıklar havuzun tamamı değil **4 tane**; kör tahminde
   isabet 1/3'ten 1/4'e indi, ezberleme yolu kapandı.
2. *Akış uzundu* — ayrı yapboz ekranı kaldırıldı (yukarıya bak).
3. *Baraj altında tahmin yoktu* — önce kaldırıldı (her oyundan sonra tahmin),
   sonra **28 Ağu 2026'da geri alındı ve sertleştirildi**: baraj altında yapboz
   hiç açılmıyor, ekran "BAŞARISIZ" diyor ve kategori baştan tekrar ediliyor.
   Böylece rastgele şıkka basarak ilerleme yolu tamamen kapandı; matematik
   yeniden zorunlu.
4. *Görünüş* — düz dikdörtgen ızgara yerine **tırtıklı yapboz parçaları**.

Teknik notlar:

- Parça yolları `widgets/puzzle_board.dart`. Kenar tırtığı t=0.5 ekseninde
  **simetrik** çizildiği için kenar ters yönde taransa da aynı eğri çıkar;
  komşu iki parça bu sayede boşluksuz ve çakışmasız oturur. `puzzle_test.dart`
  bunu `Path.combine` ile kanıtlıyor (birleşim = tahta, kesişim ≈ 0).
- Kenar yönleri resmin `id`'sinden türeyen sabit tohumla belirlenir: aynı resim
  her açılışta aynı biçimde bölünür.
- Tahta tek `CustomPaint`; tırtıklar komşu hücreye taştığı için parça başına
  ayrı kutu (Positioned + ClipRect) yetmiyordu.
- Resimler kodda **vektör** çiziliyor (`widgets/animal_paintings.dart`), asset
  yok. Yeni hayvan eklemek: bir `AnimalPainter` alt sınıfı + `puzzle_image.dart`
  listesine bir satır. Şıklar ve rastgele seçim kendiliğinden uyar.
- `PuzzleStore` kategoriyi **dinler**: kategori hangi sebeple değişirse değişsin
  parçalar kapanır, önceki resimden farklı yeni bir resim atanır.
- Kalıcı: `puzzle.imageIndex`, `puzzle.revealedMask` (10 bitlik maske).

## Bitirme senaryosu ve yıldızlar

- K20'de resim doğru bilinince: **10 mumlu final pastası**
  → **zafer ekranı** (taçlı maskot, "ŞAMPİYON!", 20/100/2 özeti, konfeti+alkış).
  Özetteki üç sayı da koddan türer (`maxCategory`, soru toplamı, `bandCount`).
- Her bitiriş **1 yıldız**. Yıldızlar kalıcı; baştan başlamak geri almaz.
- **Ana ekranda** avatarın iki yanında tek sütun, dengeli dağılım
  (1. sağa, 2. sola...) → 10'da 5 sağ / 5 sol.
- **Oyun ekranında** maskotun yanında **2+3 iki sıra**, **önce sol taraf** dolar.
- **10. yıldızda oyun tamamen biter**: ekran "OYUN BİTTİ!" olur, "Baştan başla"
  sunulmaz, yalnızca son kategori tekrar oynanabilir.

## Diğer güncel davranışlar

- **Ayarlar** (sağ üst dişli, ana ekran + oyun ekranı): tema (sistem/açık/koyu),
  ses aç-kapa, avatar (5 adet). İlk açılışta onboarding olarak gelir.
- **Cevap alanı sabit yükseklikte** (`_AnswerPad.totalHeight`); soru çerçevesi
  fazlar arasında ne kayar ne boyut değiştirir.
- **ÇEVİR ile TAMAM birebir aynı dikdörtgende** (28 Ağu 2026): ÇEVİR alanın
  tamamını kaplayıp alta hizalanır ve TAMAM'ın ölçülerini alır
  (`submitHeight`, fontSize 26). Çocuk fazlar arasında parmağını taşımıyor.
  `frame_stability_test.dart` iki dikdörtgenin eşitliğini kilitliyor.
- Kalan kısa içerik (doğru-cevap kartı, "Çevriliyor...") boşluğun **1/5'i kadar
  yukarıda** durur (`Alignment(0, 0.6)`).
- **Fontlar gömülü** (`assets/google_fonts/`): Baloo2 (başlık) + Nunito (gövde).
  `GoogleFonts.config.allowRuntimeFetching = false`. Fredoka kullanılmıyor —
  Türkçe **ğ Ğ ş Ş İ** harfleri yok.
- **Çark sesi** (`assets/sounds/spin.m4a`): ÇEVİR'e basınca çalar. Tık zamanları
  `Curves.easeOutCubic`'ten türetilir, görselle senkron yavaşlar. v4 ayarı:
  perde 1500→200 Hz, 15 tık, RMS 0.055. Ses kapalıyken çalmaz; ekrandan
  çıkılınca durur.
- Çok basamaklı sayılar için taşma koruması (FittedBox + maxLines:1) çark
  hücresi, sonuç kutusu, doğru-cevap kartı ve sonuç listesinde.

## Android / yayın yapılandırması

- `applicationId` / namespace: **com.iylabs.mathspin** (kalıcı, değiştirilemez)
- Uygulama adı: **MathSpin** · versionCode **4**, versionName **1.1.0**
  (versionCode 3 Console'da taslakken değiştirildi: ana ekran taşma
  düzeltmesi ve 6-12 yaş ifadesi ona yetişmemişti. versionName aynı
  kaldı, sürüm notu hâlâ geçerli.)
  (Play'deki kapalı test sürümü hâlâ versionCode 2 — 40 kategori/340 soru,
  yapbozsuz, eski ikonlu. Bu oturumun hiçbir değişikliği orada yok.)
- İmzalama: `android/key.properties` → `~/mathspin-upload.jks` (alias `upload`).
  Gradle key.properties yoksa debug'a düşer. `.aab` upload anahtarıyla imzalı
  olduğu doğrulandı (CN="Ibrahim YASAR").
- **INTERNET izni YOK** — uygulama tamamen çevrimdışı.
- Yapı araçları (**27 Kas 2026'da yükseltildi**, aşağıdaki nota bak):
  Gradle **8.14.8**, AGP **8.13.2**, Kotlin **2.3.21**, JVM hedefi 11,
  derleyen JDK 21 (Android Studio JBR).
- Yüklenecek paket:
  `build/app/outputs/bundle/release/app-release.aab` (42.1 MB)

## iOS (2 Ara 2026'da çalışır duruma getirildi)

iOS klasörü o güne kadar Flutter'ın dokunulmamış varsayılanıydı; hiç
derlenmemişti. Artık **simülatörde çalışıyor**. Oyun kodu zaten platformdan
bağımsızdı, değişen tek şey iOS yapılandırması oldu.

- **Bundle kimliği: `com.iylabs.mathspin`** — Android ile aynı. Eskiden
  `com.example.mathspin` idi; `com.example` ile App Store'a yükleme yapılamaz.
- Görünen ad **MathSpin** (`CFBundleDisplayName` + `CFBundleName`; eskiden
  "Mathspin" / "mathspin").
- **Minimum iOS 15.0** (Flutter 3.47 ilk derlemede 13.0'dan yükseltti).
- **UIScene yaşam döngüsüne geçildi**: `Info.plist`'e `UIApplicationSceneManifest`,
  `AppDelegate` artık `FlutterImplicitEngineDelegate`. İkisini de Flutter
  kendiliğinden yaptı.
- **Bağımlılıklar Swift Package Manager ile** çözülüyor; **Podfile üretilmedi**.
  CocoaPods 1.17.0 kurulu ama kullanılmıyor.
- **Ses için ek ayar gerekmedi.** audioplayers'ın iOS varsayılan kategorisi
  zaten `playback` (paket kaynağından doğrulandı), yani telefon sessizdeyken
  de efektler çalıyor. `AudioContext` ayarlamaya gerek yok.
- İkonlar yerinde; 1024'lük App Store ikonu alfasız (`remove_alpha_ios: true`).
- Yönlendirme `main.dart`'taki `SystemChrome` ile dikeye kilitli, Android'le
  aynı. `Info.plist` hâlâ yatayı da listeliyor ama Dart kilidi baskın geliyor.

```bash
flutter build ios --simulator --debug       # simülatör
xcrun simctl install booted build/ios/iphonesimulator/Runner.app
xcrun simctl launch booted com.iylabs.mathspin
```

**Henüz yapılmayanlar** (gerçek cihaz ve App Store için):
1. **Apple Developer hesabı** (yıllık 99 USD) ve Xcode'da imzalama ekibi
   seçimi. Bunlar olmadan `flutter build ipa` çalışmaz; simülatör imza
   istemediği için buraya kadar gelinebildi.
2. Gerçek iPhone'da test — simülatörde ses ve dokunma gerçek cihazdaki gibi
   davranmayabilir.
3. App Store Connect kaydı, gizlilik beyanı (Android'deki gibi "veri
   toplanmıyor"), ekran görüntüleri.

## Google Play Console durumu

**Tamamlananlar**
- Uygulama oluşturuldu (Oyun, Ücretsiz)
- Gizlilik politikası yayında ve doğrulandı:
  https://ibrahimyasar68.github.io/math_spin/privacy/
- App content beyanlarının **tamamı**: uygulama erişimi, reklamlar (yok),
  içerik derecelendirmesi (3+), hedef kitle (6-8 / 9-12, Families Policy),
  veri güvenliği (**veri toplanmıyor**), kısa beyanlar
- Mağaza görselleri: ikon (512, yenilendi), feature graphic (1024×500)
- **5 Eyl 2026 toplu güncellemesi tamamlandı:**
  - versionCode **4** (1.1.0) kapalı teste **yayınlandı** — 20 kategori,
    5 soruluk kategoriler, yapboz, yeni ikon
  - Türkçe **tam açıklama** yenilendi (metin `store/listing_tr.md`'de)
  - Türkçe **kısa açıklama**: "Çocuklar için matematik: çarkı çevir, işlemi
    çöz, yapboz parçası kazan!"
  - **5 telefon ekran görüntüsü** yenilendi — gerçek emülatörden alındı,
    1080×1920 (9:16), `store_assets/yeni_ekran_goruntuleri/`
- **İngilizce mağaza metni** (`store/listing_en.md`) 5 Eyl 2026'da güncel oyuna
  göre yeniden yazıldı: 20 kategori, 5 soruluk kategoriler, yapboz + 12 hayvan,
  2 bantlı basamak planı. Türkçe metinle aynı iskelet. Ad 24, kısa açıklama 69,
  tam açıklama 3110 karakter — üçü de sınır içinde. Sayılar koddan doğrulandı
  (`bandCount`/`maxCategory`, `_passScore`, `puzzle_image.dart`).
  Depoda: `fb70cb6` → main'e `d9c9253` ile alındı, GitHub'a push edildi.
  **Console'a girilmedi**; kopyala-yapıştır bekliyor.

**Sırada**
1. **Test kullanıcıları** — kişisel hesap olduğu için **12+ testçi × kesintisiz
   14 gün** şartı. Sayaç, kişiler **katılımı onaylayınca** başlar; listeye
   eklenmek yetmez. 15-18 kişi eklenmesi önerildi (tampon).
2. 14 gün dolunca **Production**'a başvuru.
3. **İngilizce listelemeyi Console'a girmek** — metin hazır
   (`store/listing_en.md`), karar verilmedi: arayüz Türkçe olduğu için metnin
   sonunda dil uyarısı duruyor. Ekran görüntüleri de Türkçe arayüzü gösteriyor.

**Ekran görüntüsü üretme notu:** Flutter'ın widget testinden render almak
işe yaramıyor — test ortamı emojileri ve `⌫` (U+232B) karakterini kutu
basıyor. Gerçek emülatörden `adb exec-out screencap` ile alındı; emülatör
1080×2400 (9:20) olduğu için durum/gezinme çubukları kırpılıp kalan 9:16'ya
oturtuldu (içerik kırpmak yerine kenar pikseli yanlara uzatıldı, gradyan
sürdüğü için dikiş görünmüyor). Kayıtlı ilerlemeyi ayarlamak için
`adb root` + `shared_prefs/FlutterSharedPreferences.xml` düzenlendi.

## İkon (28 Ağu 2026'da düzeltildi)

Kaynak görselde çizimin arkasında, tuvalden biraz daha açık, yuvarlak köşeli
bir panel vardı. İki iz bırakıyordu: dört köşede ~30 birim koyulukta 2-3 px'lik
keskin yay, ve panelin kendi aydınlık basamağı (asıl "çerçeve" hissi).
`tools/ikon_duzelt.py` önce yayları büyük yarıçaplı medyanla siliyor, sonra
çizimi maskeleyip arka plan alanını çok geniş Gauss ile tam sayfaya yayılan
yumuşak ışığa çeviriyor; oluşan düzeltme farkı bütün görüntüye ekleniyor, bu
yüzden dikiş izi olmuyor. `assets/icon/` içindeki iki PNG de işlendi, sonra:

```bash
dart run flutter_launcher_icons     # mipmap + ios ikonlarını yeniden üretir
```

Betik kaynaktan **birebir tekrar üretilebilir** (aynı SHA-1). Bir kez çalışır,
çıktısına ikinci kez uygulanmamalı.

- Play mağaza ikonu için 512×512 sürüm: `store_assets/store_icon_512.png`
  (git'te değil). **28 Ağu 2026'da Console'a yüklendi**, Google incelemesi
  onaylayana kadar mağazada eski simge görünür.
- Kullanıcıların telefonundaki başlatıcı ikonunun değişmesi için **versionCode
  3 + yeni `.aab`** gerekir; sadece asset değişmesi yetmez.

## Flutter 3.47 yükseltmesi — emülatörde açılmama sorunu (27 Kas 2026)

Makinedeki Flutter 3.35.6'dan **3.47.9**'a yükselmişti; proje artık hiç
derlenmiyordu, dolayısıyla emülatöre kurulamıyordu. Kod tarafında hata yoktu
(`flutter analyze` temiz), sorun tamamen Android yapı araçlarındaydı.

Flutter 3.47.9'un **zorunlu alt sınırları** (hepsi projede düşüktü) —
kaynak: `flutter_tools/gradle/.../DependencyVersionChecker.kt`:

| Araç | Alt sınır | Projede olan | Yapıldı |
|---|---|---|---|
| Gradle | 8.14.0 | 8.12 | **8.14.8** |
| AGP | 8.11.1 | 8.9.1 | **8.13.2** |
| Kotlin (KGP) | 2.2.20 | 2.1.0 | **2.3.21** |

İkinci hata yükseltmenin kendisinden çıktı: **Kotlin 2.3'ten beri
`android { kotlinOptions { jvmTarget = ... } }` derlemeyi kırıyor.** Blok
kaldırıldı, yerine `app/build.gradle.kts` sonunda üst düzey
`kotlin { compilerOptions { jvmTarget.set(JvmTarget.JVM_11) } }` kondu
(`org.jetbrains.kotlin.gradle.dsl.JvmTarget` import'u gerekir).

**AGP 9'a bilerek geçilmedi.** Flutter'ın yeni proje şablonu artık Gradle
9.3.1 / AGP 9.1.0 / Kotlin 2.4.0 kullanıyor ve yapı bu yüzden iki *uyarı*
basıyor (Gradle < 9.1.0, AGP < 9.0.1 "desteği yakında kalkacak"). Uyarılar
derlemeyi engellemiyor. AGP 9 yeni DSL'e zorluyor; `gradle.properties`'teki
`android.newDsl=false` ve `android.builtInKotlin=false` (ikisini de Flutter
migrator ekledi) şimdilik eski DSL'i koruyor. Sıradaki Flutter yükseltmesinde
bu geçiş ayrı bir iş olarak yapılmalı.

Flutter migrator'ın kendiliğinden eklediği diğer değişiklik:
`analysis_options.yaml`'a `build/`, `android/`, `ios/` dışlamaları.

Doğrulandı: `flutter analyze` temiz · 44 test geçiyor · debug ve release
APK'ları derleniyor · emülatöre kurulup açıldı, onboarding → ana ekran →
çark → doğru cevap → konfeti → soru 2/5 akışı çalışıyor, logcat'te hata yok.

## Oturumda öğrenilen tuzaklar

- **`adb install` sessizce başarısız olabiliyor** (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`
  — cihazda debug imzalı eski sürüm kalırsa). `tail -1` ile çıktı kırpılırsa fark
  edilmez ve eski yapı test edilir. Bu oturumda 3 kez oldu. Çözüm: `uninstall`
  + `install`, sonra **APK içindeki dosyanın hash'ini yereldekiyle karşılaştır**.
- Emülatörde prefs dosyası ancak uygulama bir kez çalıştıktan sonra oluşur;
  kategori/yıldız ayarlamak için önce onboarding'i geçmek gerekiyor.
- **Emülatörde test etmeden önce main'e merge et.** Worktree'deki commit'siz
  değişiklikler ana dizine yansımaz; oradan alınan yapı eski kodu içerir.
  Bu oturumda iki kez yaşandı (ÇEVİR konumu ve 5 soruluk kategori "değişmemiş"
  göründü). Kural: **commit → merge → build**, sırasıyla.
- **Worktree'de `android/key.properties` yok** (gitignore'da). Worktree içinde
  `flutter build appbundle --release` çalıştırılırsa yapı sessizce **debug**
  imzasına düşer ve Play reddeder. Yayın yapıları ana dizinde alınmalı.
- **Flutter yükseltmesi sessizce yapıyı kırar.** `flutter analyze` ve
  `flutter test` tertemiz geçerken Android derlemesi hiç başlamayabilir;
  araç sürümü denetimi Gradle adımında çalışıyor. Yükseltme sonrası ilk iş
  `flutter build apk --debug` denemek.
- **Depodaki her dosya birden "değişmiş" görünürse** içeriğe bakma, izin
  bitidir (644 → 755; `git diff --stat` 0 ekleme/0 silme gösterir). Dönüşü:
  `git diff --summary | grep '100644 => 100755' | sed 's/.*100755 //' |
  tr '\n' '\0' | xargs -0 chmod 644`
- **Pixel 6 emülatörü yanıltıcı geniş: 411 pt.** (1080 px / 2.625 yoğunluk.)
  iPhone'lar 390, yaygın Android telefonlar 360 pt. Yalnız bu emülatörde
  bakılan bir yerleşim, gerçek telefonların çoğunda taşabilir — avatar satırı
  tam olarak böyle kaçmıştı. Dar ekran testleri 360/390/411 üçlüsünü deniyor.
- Oyun ekranı koordinatları (1080×2400 emülatör): klavye satırları
  y≈1537/1710/1880/2050, sütunlar x≈207/540/872, **TAMAM ve ÇEVİR aynı yerde:
  y≈2245** (ÇEVİR eskiden 2040'taydı, aynı hizaya alındı).

## Depo temizliği (3 Ara 2026)

- **`android/build/reports/problems/problems-report.html` ilk kommitten beri
  takip ediliyordu.** Gradle bu raporu her Android derlemesinde yeniden
  üretiyor, bu yüzden her derlemeden sonra `git status` kirli görünüyordu.
  Takipten çıkarıldı; `android/.gitignore`'a `/build` ve `/.kotlin` eklendi.
  Kök `.gitignore`'daki `/build/` **sadece kök klasörü** kapsıyor — alt
  platform klasörleri kendi `.gitignore`'larına muhtaç.
- **`cupertino_icons` kaldırıldı**: Flutter şablonundan kalmaydı, kodda ne
  `CupertinoIcons` ne de `package:flutter/cupertino` kullanılıyordu.
- **Yazı tiplerinin hiçbiri silinemez.** `assets/google_fonts/` klasörü
  `google_fonts` paketine ada göre eşleşiyor ve `main.dart`'ta
  `allowRuntimeFetching = false` ayarlı — eksik bir ağırlık sessizce
  varsayılan fonta düşer, test de yakalamaz. Baloo2-Regular (w400) gerçekten
  kullanımda: `game_screen.dart:987` `GoogleFonts.baloo2()` çağrısını
  `fontWeight` vermeden yapıyor. Nunito'nun diğer ağırlıklarını
  `main.dart`'taki `nunitoTextTheme` tüketiyor.

### Disk

Proje klasörü 5,1 GB'a çıkmıştı; tamamı yeniden üretilebilir derleme
önbelleğiydi (kaynak + varlıklar ~19 MB). Dağılım: worktree'nin `build/`
3,3 GB (iOS derlemesi), ana dizin `build/` 1,5 GB, iki `.dart_tool` 292 MB,
`android/.gradle` 19 MB. **iOS derlemesi diski doldurup oturumu kilitleyebilir.**
Temizlik:

```bash
rm -rf build .dart_tool android/.gradle android/.kotlin
git worktree list   # bitmiş worktree'leri: git worktree remove --force <yol>
```

## Komutlar

```bash
flutter analyze && flutter test
flutter build apk --release      # emülatör testi
flutter build appbundle --release # Play yüklemesi
```
