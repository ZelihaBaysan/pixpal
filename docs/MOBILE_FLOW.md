# Mobil UX Akışı (Güncel Plan)

1. **Giriş & Karakter Seçimi**
   - Kullanıcı açılışta doğrudan `ChatRoomScreen`’e gelir.
   - Yukarıda mood/bars bileşeni (`PetStatusBar`), ortada sohbet mesajları, aşağıda mesaj kutusu.
   - Karakter değiştirmek için sağ üstte profil butonu.

2. **Oda Geçişleri**
   - Chat ekranında yan kaydırma (swipe) ile `Bedroom`, `Kitchen`, `Bathroom`, `Games` odalarına geçiş.
   - Her oda tam sayfa; animasyonlu `PageView`/`AnimatedSwitcher`.

3. **Aktiviteler**
   - Oda içi buton/nesne tıklanınca `/activities/perform` çağrısı (bed, kitchen, shower, game).
   - Dönen `animation` değeri sprite oynatımını tetikler, mood/bars UI güncellenir.

4. **Sohbet Akışı**
   - Mesaj gönderildiğinde API `session_id`, `reply`, `mood`, `bars`, `expression_key` döndürür.
   - Portre ifadesi `expression_key` göre seçilir; mood nokta gösterimi güncellenir.

5. **Asset Durumu**
   - Karakter kaydı sonrası avatar/sprite job’ları takip edilir, sonuçlar state’e yansır.

6. **State Yönetimi**
   - Riverpod provider’ları mood/bars verisini backend’den çeker; yerel mock’lar kaldırılacak.


