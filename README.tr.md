# Prologue

[English](README.md)

Bilgisayarın açılışından giriş ekranına kadar tek bir sahne. Seçtiğin video ya da resim açılırken çapraz parçalar halinde, siyah-beyaz olarak yerine oturur; sistem yüklendikçe parça parça renklenir. Giriş ekranında aynı sahne canlanır. Kapanışta renk çekilir, parçalar dağılır.

![Açılıştan giriş ekranına](ekran/acilis.webp)

![Giriş ekranı](ekran/giris.jpg)

Görüntüler sanal makinede, depoyla gelen "Ember" sahnesiyle çekildi; animasyon biraz hızlandırıldı. İki parçadan oluşur: bir [Plymouth](https://www.freedesktop.org/wiki/Software/Plymouth/) açılış teması ve bir SDDM giriş teması.

## Kurulum

Gerekenler (Arch, CachyOS): `sudo pacman -S --needed sddm plymouth ffmpeg qt6-multimedia qt6-multimedia-ffmpeg`

```sh
curl -L https://github.com/oktayyavuz/prologue/releases/latest/download/prologue.tar.gz | tar xz
./prologue/kur.sh                      # hazır sahneyle
./prologue/kur.sh gece.mp4 sehir.jpg   # kendi sahnelerinle
```

Yönetici parolası ister, çünkü tema dosyaları sisteme yazılır ve önyükleme görüntüsü yenilenir. [Vantage](https://github.com/oktayyavuz/vantage) kuruluysa kitaplığındaki duvar kâğıtlarını seçebileceğin bir pencere açılır.

Kurmadan önce bilmen gerekenler:

- Açılış animasyonu için çekirdek satırında `splash`, `mkinitcpio.conf` içindeki `HOOKS` satırında `plymouth` olmalı. CachyOS'ta ikisi de hazır gelir. Eksikse kurulum söyler, kendisi eklemez.
- Önyükleme görüntüsü yenilenemezse önceki açılış temana kendiliğinden dönülür.

## Kullanım

```sh
prologue                    # sahne seçme penceresi (menüde de var)
prologue sahne a.mp4 b.jpg  # bu sahneleri kullan; ilki açılışta görünür
prologue dene               # giriş ekranını pencerede dene
prologue kaldir             # kaldır, önceki temalara dön
```

Giriş ekranında:

- Herhangi bir tuş parola alanını açar; bastığın ilk harf kaybolmaz.
- `←` `→` bekleme ekranında sahneyi değiştirir, `Esc` saate döner.
- Yazılar sahnenin sakin tarafına, sahnenin kendi rengiyle yerleşir. Açık renkli sahnede yazı koyulaşır.
- Birden çok kullanıcı, oturum ya da klavye düzeni varsa listeden seçilir. Kapatma ve yeniden başlatma onay ister.

## Ayarlar

`/usr/share/sddm/themes/prologue/theme.conf.user` dosyasına yazılır, güncellemede kalır:

```ini
[General]
sahneSuresi=60
beklemeSuresi=40
saat=24
dil=tr
taraf=
vurgu=
hareketAzalt=false
```

| | |
|---|---|
| `sahneSuresi` | kaç saniyede bir sahne değişsin, 0 değişmesin |
| `beklemeSuresi` | dokunulmazsa kaç saniyede saate dönsün, 0 dönmesin |
| `saat` | 24 ya da 12 |
| `dil` | tr ya da en |
| `taraf` | sol ya da sag; boşsa sahneye göre |
| `vurgu` | `#rrggbb`; boşsa sahnenin rengi |
| `hareketAzalt` | true: geçişler kapanır, video yerine ilk kare durur |

## Bilinen sınırlar

- Açılış ekranıyla giriş ekranı arasında, ekran sunucusu başlarken bir iki saniye siyah görünür.
- Şifreli diskte parola sorusu sahnenin üstünde çıkar. Plymouth önyükleme sırasında Türkçe harfleri çizemez; sistem soruyu orada zaten İngilizce sorar.
- Otomatik testi yok; sanal makinede denendi: açılış, yanlış ve doğru parola, kapanış, kurma, geri dönme, kaldırma. dracut ve Debian'ın `update-initramfs` yolu yazıldı ama denenmedi.
- Kullandığın video ve resimlerin hakkı sahiplerindedir.

## Dosyalar

`giris/` SDDM teması (QML), `acilis/` Plymouth betiği, `araclar/` sahneleri hazırlayan ve sisteme yerleştiren betikler, `varsayilan/` hazır sahne.

Lisans: GPL-3.0-or-later. Onest ve Anton yazı tipleri SIL Open Font License ile gelir (`giris/yazi/`).
