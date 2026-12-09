# ElephantCopy

A simple clipboard history app for macOS. It lives in the menu bar, remembers everything you copy (text and images) and pastes it back with a hotkey.

macOS için basit bir pano geçmişi uygulaması. Menü çubuğunda çalışır, kopyaladığın her şeyi (metin ve resim) hatırlar ve kısayolla geri yapıştırır.

[English](#english) · [Türkçe](#türkçe)

![History list](docs/images/picker.jpg)

## English

The app's menus and dialogs are in Turkish.

### Install

Requires macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/cagrisolakoglu/ElephantCopy.git
cd ElephantCopy
./build.sh
mv ElephantCopy.app /Applications/
open /Applications/ElephantCopy.app
```

Pasting needs the Accessibility permission:
**System Settings → Privacy & Security → Accessibility → + → add `/Applications/ElephantCopy.app` and turn it on.**
Without it, the chosen item is only copied to the clipboard and you paste it yourself with Cmd+V.

To start it at login:
**System Settings → General → Login Items → + → ElephantCopy.**

If the keychain has a certificate named "ElephantCopy Local Signing", `build.sh` signs the app with it, so the Accessibility permission survives rebuilds. Without one, you have to remove and grant the permission again after every build.

### Usage

| Key | Action |
|---|---|
| `Ctrl+\`` | Open the list next to the mouse pointer |
| Typing | Filter the list |
| ↑ / ↓ | Move the selection |
| Enter / double-click | Paste into the active app |
| 1–9 | Paste that row (when the search is empty) |
| Esc | Close |

Change the hotkey from the elephant icon in the menu bar: "Kısayolu Değiştir…" (Change Shortcut).

![Change shortcut](docs/images/shortcut.jpg)

History is stored in `~/Library/Application Support/ElephantCopy/history.json`, images in the `images/` folder next to it (last 500 items in total). Images show as thumbnails; search covers text only.
Items copied from password managers are not saved.

### Development

```bash
swift run ElephantSelfTest
```

## Türkçe

### Kurulum

Gereken: macOS 13 veya üstü ve Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/cagrisolakoglu/ElephantCopy.git
cd ElephantCopy
./build.sh
mv ElephantCopy.app /Applications/
open /Applications/ElephantCopy.app
```

İlk yapıştırmada macOS Erişilebilirlik izni ister:
**Sistem Ayarları → Gizlilik ve Güvenlik → Erişilebilirlik → + ile `/Applications/ElephantCopy.app`'i ekle ve anahtarı aç.**
İzin verilmezse seçilen öğe yalnızca panoya kopyalanır, Cmd+V ile kendin yapıştırırsın.

Bilgisayar açılınca başlasın istersen:
**Sistem Ayarları → Genel → Giriş Öğeleri → + → ElephantCopy.**

`build.sh` anahtar zincirinde "ElephantCopy Local Signing" sertifikası varsa uygulamayı onunla imzalar; böylece Erişilebilirlik izni yeniden derlemelerde korunur. Sertifika yoksa her derlemeden sonra izni kaldırıp yeniden vermen gerekir.

### Kullanım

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

### Geliştirme

```bash
swift run ElephantSelfTest
```
