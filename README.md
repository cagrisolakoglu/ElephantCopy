# ElephantCopy

Kopyaladığın her şeyi hatırlayan, kısayolla açılan basit bir pano geçmişi uygulaması.

## Kurulum

```bash
./build.sh
mv ElephantCopy.app /Applications/
open /Applications/ElephantCopy.app
```

İlk yapıştırmada macOS Erişilebilirlik izni ister:
**Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik → ElephantCopy'i aç.**
İzin verilmezse seçilen öğe yalnızca panoya kopyalanır, Cmd+V ile kendin yapıştırırsın.

Bilgisayar açılınca başlasın istersen:
**Sistem Ayarları → Genel → Giriş Öğeleri → + → ElephantCopy.**

`build.sh` anahtar zincirinde "ElephantCopy Local Signing" sertifikası varsa uygulamayı onunla imzalar; böylece Erişilebilirlik izni yeniden derlemelerde korunur. Sertifika yoksa her derlemeden sonra izni kaldırıp yeniden vermen gerekir.

## Kullanım

| Tuş | İş |
|---|---|
| `Ctrl+\`` | Listeyi fare imlecinin yanında aç |
| Yazmak | Listeyi süz |
| ↑ / ↓ | Gez |
| Enter / çift tık | Aktif uygulamaya yapıştır |
| 1–9 | O satırı yapıştır (arama boşken) |
| Esc | Kapat |

Kısayolu menü çubuğundaki fil simgesinden "Kısayolu Değiştir…" ile değiştirebilirsin.

Geçmiş: `~/Library/Application Support/ElephantCopy/history.json`, resimler `images/` klasöründe (toplam son 500 öğe). Resimler listede küçük önizlemeyle görünür; arama yalnızca metinlerde çalışır.
Parola yöneticilerinden kopyalananlar kaydedilmez.

## Geliştirme

```bash
swift run ElephantSelfTest
```
