import 'package:flutter/material.dart';

class IslamicTopicResponse {
  final List<String> keywords;
  final String title;
  final String answer;
  final String? actionTitle;
  final String? actionType;
  final IconData? actionIcon;

  const IslamicTopicResponse({
    required this.keywords,
    required this.title,
    required this.answer,
    this.actionTitle,
    this.actionType,
    this.actionIcon,
  });
}

class IslamicKnowledgeBase {
  // ── IN-APP GUIDANCE & NAVIGATION RESPONSES ────────────────────────────────
  static const List<IslamicTopicResponse> inAppFeatures = [
    IslamicTopicResponse(
      keywords: [
        'zikirmatik',
        'zikir matik',
        'tesbih',
        'tespih',
        'zikir çek',
        'zikir sayacı',
        'subhanallah çek',
        'sayaç',
      ],
      title: 'Zikirmatik Bölümü',
      answer: '📿 **Zikirmatik Modülü:**\n'
          'Ezanım uygulamasındaki Zikirmatik bölümüne alt menüdeki **4. sekmeden** (dokunma simgesi) veya aşağıdaki butona tıklayarak hemen ulaşabilirsiniz.\n\n'
          '• Hazır zikir listeleri (Sübhanallah, Elhamdülillah, Allahu Ekber vb.)\n'
          '• Titreşim ve sesli geri bildirim\n'
          '• Hedef belirleme ve otomatik sayaç kaydı\n'
          '• Kendi özel zikirlerinizi ekleme imkanı mevcuttur.',
      actionTitle: 'Zikirmatiğe Git',
      actionType: 'dhikr',
      actionIcon: Icons.touch_app_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'kuran',
        'kuran-ı kerim',
        'kuranı kerim',
        'sure',
        'sureler',
        'ayet',
        'ayetler',
        'cüz',
        'tilavet',
        'meal',
        'sure oku',
        'yasin',
        'fatiha suresi',
      ],
      title: 'Kur\'an-ı Kerim Bölümü',
      answer: '📖 **Kur\'an-ı Kerim Modülü:**\n'
          'Uygulamamızdaki Kur\'an-ı Kerim sayfasına alt menüdeki **2. sekmeden** (kitap simgesi) veya aşağıdaki butondan anında ulaşabilirsiniz.\n\n'
          '• 114 surenin tamamı Arapça hat ve Türkçe mealleri\n'
          '• 30 Cüz fihristi\n'
          '• Ünlü karilerden sesli ayet tilaveti\n'
          '• Son okunan yeri otomatik kaydetme özelliği bulunmaktadır.',
      actionTitle: 'Kur\'an-ı Kerim\'e Git',
      actionType: 'quran',
      actionIcon: Icons.menu_book_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'kıble',
        'kible',
        'pusula',
        'kabe',
        'kıble bulucu',
        'kıble nerede',
        'kıbleyi bul',
        'kıble yönü',
        'pusulayı aç',
      ],
      title: 'Kıble Bulucu Pusula',
      answer: '🧭 **Kıble Bulucu Modülü:**\n'
          'Kıble yönünü tespit etmek için alt menüdeki **3. sekmedeki** (pusula simgesi) Kıble ekranımızı kullanabilir veya aşağıdaki butona dokunabilirsiniz.\n\n'
          '• Telefonunuzun manyetik sensörüyle 360° canlı pusula\n'
          '• Kâbe hizasına gelindiğinde titreşim ve yeşil halka uyarısı\n'
          '• Harita üzerinden doğrudan Mekke doğrultusu gösterme imkanı sunar.\n\n'
          '*Not: En doğru sonuç için cihazınızı yere paralel tutunuz.*',
      actionTitle: 'Kıble Bulucuya Git',
      actionType: 'qibla',
      actionIcon: Icons.explore_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'esma',
        'esmaül hüsna',
        'esmaul husna',
        'allahın isimleri',
        '99 isim',
        'güzel isimler',
      ],
      title: 'Esmaül Hüsna Modülü',
      answer: '✨ **Esmaül Hüsna (Allah\'ın 99 İsmi):**\n'
          'Yüce Allah\'ın 99 mübarek ismine ana sayfadaki hızlı erişim butonlarından veya aşağıdaki butona basarak doğrudan erişebilirsiniz.\n\n'
          '• Her ismin Arapça yazılışı ve Türkçe derin anlamı\n'
          '• Ebced değerleri ve tavsiye edilen zikir sayıları\n'
          '• Faziletleri ve Kur\'an-ı Kerim\'deki tecellileri listelenmektedir.',
      actionTitle: 'Esmaül Hüsna\'ya Git',
      actionType: 'esma',
      actionIcon: Icons.auto_awesome_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'imsakiye',
        'iftar',
        'sahur',
        'ramazan',
        'iftara ne kadar kaldı',
        'sahura ne kadar kaldı',
        'imsakiye nerede',
        'ramazan takvimi',
      ],
      title: 'İmsakiye & İftar Vakitleri',
      answer: '🌙 **Ramazan ve Aylık İmsakiye:**\n'
          'Bulunduğunuz şehrin 30 günlük namaz, sahur (imsak) ve iftar (akşam) saatleri tablosuna aşağıdaki butondan ulaşabilirsiniz.\n\n'
          '• İftar ve sahur geri sayım saatleri\n'
          '• Gün gün namaz vakitleri tablosu\n'
          '• PDF olarak cihazınıza indirme veya paylaşma imkanı bulunmaktadır.',
      actionTitle: 'İmsakiye\'ye Git',
      actionType: 'imsakiye',
      actionIcon: Icons.calendar_month_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'kaza',
        'kaza namazı',
        'kaza takibi',
        'kaza borcu',
        'kaza hesapla',
        'kılmadığım namazlar',
      ],
      title: 'Kaza Namazı Takipçisi',
      answer: '⏳ **Kaza Namazı Takip Modülü:**\n'
          'Geçmişe dönük namaz borçlarınızı hesaplamak ve kıldıkça düşmek için Kaza Takipçisi ekranımızı aşağıdaki butonla açabilirsiniz.\n\n'
          '• Sabah, Öğle, İkindi, Akşam, Yatsı ve Vitir kaza sayaçları\n'
          '• Otomatik yıl/ay bazlı borç hesaplayıcı\n'
          '• Kıldıkça artırma/azaltma ve buluta senkronizasyon imkanı sunar.',
      actionTitle: 'Kaza Namazı Takibine Git',
      actionType: 'kaza',
      actionIcon: Icons.history_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'cami',
        'camiler',
        'yakındaki cami',
        'en yakın cami',
        'mescit',
        'cami nerede',
      ],
      title: 'Yakındaki Camiler Radarı',
      answer: '🕌 **Yakındaki Camiler Haritası:**\n'
          'Bulunduğunuz konuma en yakın cami ve mescitleri harita üzerinde görüntülemek için aşağıdaki butona dokunabilirsiniz.\n\n'
          '• Canlı harita üzerinde cami işaretleri\n'
          '• Mesafeler ve yol tarifi alma seçeneği mevcuttur.',
      actionTitle: 'Yakındaki Camilere Git',
      actionType: 'mosques',
      actionIcon: Icons.mosque_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'dini günler',
        'kandil',
        'kandiller',
        'bayram',
        'kurban bayramı',
        'ramazan bayramı',
        'miraç',
        'regaip',
        'berat',
        'mevlid',
        'kadir gecesi',
        'hicri takvim',
      ],
      title: 'Dini Günler ve Geceler',
      answer: '📅 **Mübarek Gün ve Geceler:**\n'
          'Kandiller, dini bayramlar ve Hicri yıl dönümlerinin Miladi karşılıklarını görmek için aşağıdaki butona dokunabilirsiniz.\n\n'
          '• Yılın tüm kandil geceleri (Regaip, Miraç, Berat, Kadir, Mevlid)\n'
          '• Ramazan ve Kurban Bayramı tarihleri\n'
          '• Kalan gün sayaçları listelenmektedir.',
      actionTitle: 'Dini Günlere Git',
      actionType: 'religious_days',
      actionIcon: Icons.event_note_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'ibadet takibi',
        'alışkanlık',
        'namaz takibi',
        'çetele',
        'ibadetlerimi kaydet',
      ],
      title: 'İbadet & Namaz Takipçisi',
      answer: '📋 **Günlük İbadet Takipçisi:**\n'
          'Günün 5 vakit namazını kıldıkça işaretleyebileceğiniz ve devamlılık serinizi (streak) takip edebileceğiniz modüle aşağıdaki butondan ulaşabilirsiniz.\n\n'
          '• 5 vakit namaz kontrol listesi\n'
          '• Haftalık ve aylık ibadet grafikleri\n'
          '• Devamlılık serisi motivasyon rozetleri yer almaktadır.',
      actionTitle: 'İbadet Takipçisine Git',
      actionType: 'habits',
      actionIcon: Icons.check_circle_outline_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'ayar',
        'ayarlar',
        'bildirim',
        'ezan sesi',
        'ezan sesi değiştir',
        'tema',
        'renk',
        'koyu mod',
        'açık mod',
      ],
      title: 'Ayarlar & Bildirimler',
      answer: '⚙️ **Uygulama Ayarları:**\n'
          'Vakit bildirimlerini açıp kapatmak, ezan makamlarını seçmek, vakit öncesi hatırlatıcı kurmak ve tema rengini değiştirmek için Ayarlar sayfasına aşağıdaki butondan gidebilirsiniz.\n\n'
          '• Her vakit için ayrı ezan sesi seçimi\n'
          '• Vakit girmeden 15-30 dk önce hatırlatıcı\n'
          '• Yeşil & Beyaz, Koyu ve OLED tema seçenekleri.',
      actionTitle: 'Ayarlara Git',
      actionType: 'settings',
      actionIcon: Icons.settings_rounded,
    ),
    IslamicTopicResponse(
      keywords: ['başarı', 'başarılar', 'rozet', 'rozetler', 'seviye', 'puan'],
      title: 'Başarılar & Rozetler',
      answer: '🏆 **Başarılar ve Rozetler:**\n'
          'İbadetlerinizdeki devamlılık, Kur\'an okuma ve zikir serileriniz karşılığında kazandığınız manevi rozetleri görmek için Ayarlar menüsünden veya aşağıdaki butondan Başarılar sayfasına gidebilirsiniz.',
      actionTitle: 'Başarılara Git',
      actionType: 'achievements',
      actionIcon: Icons.military_tech_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'ana sayfa',
        'ana ekran',
        'vakitler',
        'namaz vakti nerede',
        'ezana kaç saat var',
      ],
      title: 'Ana Sayfa & Namaz Vakitleri',
      answer: '🏠 **Ana Sayfa:**\n'
          'İmsak, Güneş, Öğle, İkindi, Akşam ve Yatsı vakitlerini, sıradaki vakte kalan geri sayım sayacını ve günün ayet-hadis tavsiyelerini ana sayfamızda bulabilirsiniz.',
      actionTitle: 'Ana Sayfaya Git',
      actionType: 'home',
      actionIcon: Icons.home_rounded,
    ),
  ];

  // ── PURE RELIGIOUS KNOWLEDGE BASE (60+ DEEP TOPICS) ───────────────────────
  static const List<IslamicTopicResponse> religiousTopics = [
    // ══════════════════════════════ 1. NAMAZ ══════════════════════════════════
    IslamicTopicResponse(
      keywords: [
        'namaz nasıl kılınır',
        'namazın kılınışı',
        'nasıl namaz kılınır',
        'namaz kılmak',
        '2 rekat namaz nasıl kılınır',
        '4 rekat namaz nasıl kılınır',
        'sabah namazı nasıl kılınır',
        'öğle namazı nasıl kılınır',
        'ikindi namazı nasıl kılınır',
        'akşam namazı nasıl kılınır',
        'yatsı namazı nasıl kılınır',
      ],
      title: 'Namaz Nasıl Kılınır? (Adım Adım Kılınışı)',
      answer: '🕌 **Namaz Nasıl Kılınır? (Adım Adım Uygulamalı Rehber):**\n\n'
          '1. **Hazırlık:** Abdest alınır, temiz bir yerde Kıbleye dönülür ve kalben/dilen hangi vaktin namazı kılınacaksa (*"Niyet ettim Allah rızası için ... namazını kılmaya"*) niyet edilir.\n'
          '2. **1. Rekat (Başlangıç ve Kıyam):**\n'
          '• *"Allahu Ekber"* diyerek **İftitah Tekbiri** alınır (erkekler ellerini kulak hizasına, kadınlar omuz hizasına kaldırır) ve eller bağlanır.\n'
          '• **Sübhaneke** okunur, ardından **Eûzü-Besmele** çekilip **Fâtiha Suresi** ve bir **zamm-ı sure** (ör. Kevser veya İhlâs) okunur.\n'
          '3. **Rükû ve Secde:**\n'
          '• *"Allahu Ekber"* denerek rükûya eğilinir (eller dizlere konur) ve 3 defa **"Sübhâne Rabbiye\'l-azîm"** denir.\n'
          '• Doğrulurken **"Semiallâhu limen hamideh"**, dikilince **"Rabbenâ leke\'l-hamd"** denir.\n'
          '• *"Allahu Ekber"* denerek secdeye gidilir (alın, burun, eller, dizler, ayaklar yere değdirilir) ve 3 defa **"Sübhâne Rabbiye\'l-a\'lâ"** denir. Kısa oturulup (*celse*) tekrar ikinci secde yapılır.\n'
          '4. **2. Rekat:**\n'
          '• *"Allahu Ekber"* diyerek ayağa kalkılır, sadece **Besmele + Fâtiha + zamm-ı sure** okunur; aynı şekilde rükû ve iki secde yapılır.\n'
          '5. **Oturuş ve Selam:**\n'
          '• 2 rekatlı namazsa son oturuşta **Ettehiyyâtü, Allahümme Salli, Allahümme Bârik ve Rabbenâ** duaları okunur; önce sağa, sonra sola **"Esselâmü aleyküm ve rahmetullâh"** denerek selam verilir.\n'
          '• **3 ve 4 Rekatlı Namazlarda:** 2. rekatta yalnızca Ettehiyyâtü okunup 3. rekata kalkılır. Farzların 3. ve 4. rekatında yalnızca Besmele + Fâtiha okunur; sünnetlerin 3. ve 4. rekatında Fâtiha + sure okunur.\n\n'
          '📌 **Kısa Rekat Özeti:** Sabah 4 (2S+2F) • Öğle 10 (4S+4F+2S) • İkindi 8 (4S+4F) • Akşam 5 (3F+2S) • Yatsı 13 (4S+4F+2S+3V).',
    ),
    IslamicTopicResponse(
      keywords: [
        'namaz rekatları',
        'kaç rekat',
        'beş vakit namaz',
        'vakit namazlar',
        'namaz rekat tablosu',
      ],
      title: '5 Vakit Namaz ve Rekat Sayıları',
      answer: '🕌 **Günlük 5 Vakit Namaz Tablosu (Toplam 40 Rekat):**\n\n'
          '• **Sabah Namazı (4 Rekat):** 2 Sünnet + 2 Farz\n'
          '• **Öğle Namazı (10 Rekat):** 4 İlk Sünnet + 4 Farz + 2 Son Sünnet\n'
          '• **İkindi Namazı (8 Rekat):** 4 Sünnet (Gayr-i müekkede) + 4 Farz\n'
          '• **Akşam Namazı (5 Rekat):** 3 Farz + 2 Sünnet\n'
          '• **Yatsı Namazı (13 Rekat):** 4 İlk Sünnet + 4 Farz + 2 Son Sünnet + 3 Vitir Vacip\n\n'
          '📌 Günlük 17 rekat farz, 3 rekat vacip ve 20 rekat sünnet namaz bulunmaktadır.',
    ),
    IslamicTopicResponse(
      keywords: [
        'namazın farzları',
        'namazın şartları',
        'namaz farz',
        'namaz rükünleri',
        'namazın içindeki farzlar',
        'namazın dışındaki farzlar',
      ],
      title: 'Namazın 12 Farzı (6 Dışında, 6 İçinde)',
      answer: '🕋 **Namazın Farzları (12 Adet):**\n\n'
          '📌 **Dışındaki Şartlar (6 Adet):**\n'
          '1. **Hadesten Taharet:** Abdest veya gusül almak.\n'
          '2. **Necasetten Taharet:** Beden, elbise ve namaz yerinin temiz olması.\n'
          '3. **Setr-i Avret:** Örtülmesi gereken yerleri örtmek.\n'
          '4. **İstikbal-i Kıble:** Kâbe yönüne dönmek.\n'
          '5. **Vakit:** Namaz vaktinin girmiş olması.\n'
          '6. **Niyet:** Hangi namazı kılacağına kalben niyet etmek.\n\n'
          '📌 **İçindeki Rükünler (6 Adet):**\n'
          '1. **İftitah Tekbiri:** "Allahu Ekber" ile namaza başlamak.\n'
          '2. **Kıyam:** Ayakta durmak.\n'
          '3. **Kıraat:** Kur\'an\'dan ayet okumak.\n'
          '4. **Rükû:** Elleri dizlere koyup eğilmek.\n'
          '5. **Sücud (Secde):** Alın, burun, el, diz ve ayaklarla secde etmek.\n'
          '6. **Ka\'de-i Ahire:** Son oturuşta Tahiyyat okuyacak kadar oturmak.',
    ),
    IslamicTopicResponse(
      keywords: [
        'namazı bozan',
        'namazı bozanlar',
        'namaz ne zaman bozulur',
        'namazda gülmek',
        'namazda konuşmak',
      ],
      title: 'Namazı Bozan Durumlar',
      answer: '⚠️ **Namazı Bozan Başlıca Durumlar:**\n\n'
          '• Namazda konuşmak veya bir şey yiyip içmek.\n'
          '• Sesli gülmek (kahkaha hem namazı hem abdesti bozar; sadece kendinin duyacağı gülümseme abdesti bozmaz ama namazı bozar).\n'
          '• Özürsüz yere öksürmek veya ah-of demek.\n'
          '• Göğsü kıbleden başka tarafa çevirmek.\n'
          '• Amel-i kesir (dışarıdan bakanın namaz kılmadığını düşüneceği kadar çok ve art arda hareket yapmak).\n'
          '• Namazdayken abdestin bozulması veya avret yerinin bir rükün miktarı açılması.\n'
          '• İmamdan önce rükû veya secdeye gitmek ve imama katılmadan tamamlamak.',
    ),
    IslamicTopicResponse(
      keywords: [
        'sehiv secdesi',
        'sehiv secdesi nasıl yapılır',
        'sehiv',
        'yanılma secdesi',
        'namazda unutmak',
        'rekat şaşırmak',
      ],
      title: 'Sehiv (Yanılma) Secdesi',
      answer: '🤲 **Sehiv Secdesi Ne Zaman ve Nasıl Yapılır?**\n\n'
          'Namazın vaciplerinden birinin unutularak terk edilmesi veya bir farzın/vacibin geciktirilmesi durumunda yapılır.\n\n'
          '📌 **Yapılışı:**\n'
          '1. Son oturuşta yalnızca **Ettehiyyâtü** okunur.\n'
          '2. Sadece sağ tarafa selam verilir.\n'
          '3. "Allahu Ekber" denilerek art arda **iki secde** yapılır.\n'
          '4. Tekrar oturulur; **Ettehiyyâtü, Allahümme Salli, Allahümme Barik ve Rabbena** duaları okunup sağa ve sola selam verilerek namaz bitirilir.\n\n'
          '• *Not:* Farzı terk eden kimse sehiv secdesiyle düzeltemez; o namazı yeniden kılması gerekir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'vitir',
        'vitir namazı',
        'kunut',
        'kunut duası',
        'kunut duaları',
        'vitir vacip',
      ],
      title: 'Vitir Namazı ve Kunut Duaları',
      answer: '🌙 **Vitir Namazı ve Kunut (Hanefi / Şafii):**\n\n'
          '• **Hanefi Mezhebinde:** Vitir namazı **3 rekattır ve vaciptir**. Yatsı namazından sonra kılınır. 3. rekatta Fatiha ve zamm-ı sureden sonra rükûya gitmeden önce eller kaldırılıp *"Allahu Ekber"* denir, bağlanır ve **Kunut 1 (Allâhümme innâ nesteînüke)** ile **Kunut 2 (Allâhümme iyyâke na\'büdü)** duaları okunur.\n'
          '• Kunut bilmeyenler öğrenene kadar **"Rabbenâ âtinâ..."** veya 3 defa **"Allâhümmağfirlî"** okuyabilir.\n'
          '• **Şafii Mezhebinde:** Vitir namazı müekked sünnettir; tek rekat olarak da (1, 3, 5... 11) kılınabilir ve Ramazan\'ın ikinci yarısında rükûdan sonra kunut okunur.',
    ),
    IslamicTopicResponse(
      keywords: [
        'sabah namazı sünneti',
        'sabah namazının sünnetini',
        'cemaate yetişmek',
        'sabah sünneti kaçırırsam',
        'sabah sünneti kaza',
      ],
      title: 'Sabah Namazının Sünnetini Cemaate Yetişmek İçin Kaçırmak',
      answer: '🕌 **Sabah Namazının Sünneti Cemaat Başladığında Nasıl Kılınır?**\n\n'
          '• **Hanefi Mezhebine Göre:** Cemaatle sabah namazının farzı kılınıyorken imamın son oturuşuna yetişme ümidi varsa, caminin uygun bir köşesinde hızlıca 2 rekat sünnet kılınıp farza katılınır. Yetişememe ihtimali varsa sünnet bırakılıp hemen imama uyulur. Farzdan sonra güneş doğana kadar (kerahat vakti nedeniyle) sünnet kılınmaz; güneş doğup kerahat vakti çıktıktan (~45 dk sonra) öğleye kadar kaza edilebilir (tek başına sünnet kaza edilmez diyen görüş de vardır).\n'
          '• **Şafii Mezhebine Göre:** Farz kamet getirildiyse sünnete durulmaz, doğrudan imama uyulur; kaçırılan sünnet farzdan hemen sonra kılınabilir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'kaza namazı',
        'kaza nasıl kılınır',
        'kaza niyeti',
        'kaza borcu',
        'sünnetin kazası',
      ],
      title: 'Kaza Namazları ve Kılınışı',
      answer: '⏳ **Kaza Namazı Hükümleri:**\n\n'
          '• Vaktinde kılınamayan **farz namazlar ile vitir namazının** kazası gerekir; sünnetlerin kazası yoktur (sadece sabah namazının sünneti o gün öğle vaktinden önce kaza edilebilir).\n'
          '• **Niyet:** *"Niyet ettim Allah rızası için vaktine yetişemediğim en son (veya ilk) ... namazının farzını kılmaya"* şeklinde niyet edilir.\n'
          '• **Kolaylık:** Kaza namazlarında kamet getirilir, sünnet olan tesbihatı kısaltıp sadece rükû ve secdede birer kere tesbih okumak caizdir.\n\n'
          'Ezanım içindeki **Kaza Takibi** ekranından borçlarınızı takip edebilirsiniz.',
      actionTitle: 'Kaza Namazı Takibine Git',
      actionType: 'kaza',
      actionIcon: Icons.history_rounded,
    ),
    IslamicTopicResponse(
      keywords: [
        'kerahat vakti',
        'kerahat vakitleri',
        'kerahat vaktinde kaza',
        'ne zaman namaz kılınmaz',
        'güneş doğarken',
        'güneş batarken',
      ],
      title: 'Kerahat Vakitleri ve Kaza Namazı',
      answer: '☀️ **3 Tam Kerahat Vakti (Hiçbir Namaz Kılınmaz):**\n\n'
          '1. **Güneş doğarken** (doğuştan ~45 dakika sonrasına kadar).\n'
          '2. **Güneş tam tepedeyken (İstiva vakti)** (öğle ezanına ~20-30 dk kala).\n'
          '3. **Güneş batarken** (akşam ezanına ~45 dk kala sarardığı vakit — sadece o günün ikindi namazının farzı kılınabilir).\n\n'
          '📌 **Kısmi Kerahat (Nafile Kılınmaz, Kaza Kılınabilir):**\n'
          'Sabah namazından sonra güneş doğana kadar ve ikindi namazından sonra güneş sararana kadar nafile namaz kılınmaz; ancak **kaza namazı kılınabilir**.',
    ),
    IslamicTopicResponse(
      keywords: [
        'cuma namazı',
        'cuma nasıl kılınır',
        'cuma kaç rekat',
        'zuhri ahir',
        'hutbe',
      ],
      title: 'Cuma Namazı ve Kılınışı',
      answer: '🕌 **Cuma Namazı (10 Rekat):**\n\n'
          'Akıllı, ergen, sağlıklı ve mukim (seferi olmayan) erkeklere farzdır.\n'
          '1. **4 Rekat İlk Sünnet:** Öğlenin ilk sünneti gibi kılınır.\n'
          '2. **Hutbe:** İmamın okuduğu hutbe konuşmadan ve namaz kılmadan dinlenir.\n'
          '3. **2 Rekat Cuma Farzı:** İmama uyularak cemaatle kılınır.\n'
          '4. **4 Rekat Son Sünnet:** Farzdan sonra tek başına kılınır.\n\n'
          '*(Dileyenler ardından 4 rekat Zühr-i Âhir ve 2 rekat vaktin sünnetini de kılabilir.)*',
    ),
    IslamicTopicResponse(
      keywords: [
        'bayram namazı',
        'ramazan bayramı namazı',
        'kurban bayramı namazı',
        'bayram tekbirleri',
        'zevaid tekbir',
      ],
      title: 'Bayram Namazı Nasıl Kılınır?',
      answer: '🌙 **Bayram Namazı (2 Rekat • Vacip):**\n\n'
          '• **1. Rekat:** Niyet edilir, İftitah Tekbiri alınır ve Sübhaneke okunur. Ardından eller 3 defa kulak hizasına kaldırılarak **zevaid tekbirleri** alınır (ilk ikisinde eller yana salınır, üçüncüsünde bağlanır). İmam Fatiha ve sure okur, rükû ve secde yapılır.\n'
          '• **2. Rekat:** İmam Fatiha ve sure okuduktan sonra rükûdan önce yine 3 defa tekbir alınır (üçünde de eller yana salınır), dördüncü tekbirle rükûya gidilir ve namaz tamamlanır.\n'
          '• Ardından bayram hutbesi dinlenir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'teravih',
        'teravih namazı',
        'teravih kaç rekat',
        'ramazan namazı',
      ],
      title: 'Teravih Namazı',
      answer: '✨ **Teravih Namazı:**\n\n'
          '• Ramazan ayına mahsus, erkek ve kadınlara **sünnet-i müekkede** olan bir namazdır.\n'
          '• Yatsı namazının farzı ve son sünnetinden sonra, vitir namazından önce kılınır.\n'
          '• Toplam **20 rekattır** (2\'şer veya 4\'er rekatlık selamlarla kılınabilir; 2 rekatta bir selam vermek daha faziletlidir).\n'
          '• Her 4 rekatın sonunda bir miktar dinlenip salavat veya tesbih okunur.',
    ),
    IslamicTopicResponse(
      keywords: [
        'cenaze namazı',
        'cenaze namazı nasıl kılınır',
        'cenaze duası',
        'ölü namazı',
      ],
      title: 'Cenaze Namazı Nasıl Kılınır?',
      answer: '🕊️ **Cenaze Namazı (4 Tekbir • Farz-ı Kifaye):**\n\n'
          'Rükûsu ve secdesi yoktur, ayakta 4 tekbir ile kılınır:\n'
          '1. **1. Tekbir:** Niyet edilip eller bağlanır, **Sübhaneke** (*"ve celle senâük"* ilavesiyle) okunur.\n'
          '2. **2. Tekbir:** Eller kaldırılmadan tekbir alınır, **Allahümme Salli ve Barik** okunur.\n'
          '3. **3. Tekbir:** Tekbir alınır, biliniyorsa **Cenaze Duası**, bilinmiyorsa *"Rabbenâ âtinâ..."* veya Fatiha (dua niyetiyle) okunur.\n'
          '4. **4. Tekbir:** Tekbir alınıp önce sağa, sonra sola selam verilerek namaz bitirilir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'istihare',
        'istihare namazı',
        'istihare namazı nasıl kılınır',
        'istihare duası',
        'istihareye yatmak',
      ],
      title: 'İstihare Namazı ve Duası',
      answer: '🌟 **İstihare Namazı Nasıl Kılınır?**\n\n'
          'Mubah olan önemli bir işin (evlilik, iş, yolculuk vb.) hayırlı olup olmadığını Allah\'a danışmak için kılınır (farz veya haram olan işlerde istihare yapılmaz).\n\n'
          '1. Abdest alınıp gece veya uygun bir vakitte **2 rekat nafile namaz** kılınır (1. rekatta Kâfirûn, 2. rekatta İhlâs suresi okunması tavsiye edilir).\n'
          '2. Selamdan sonra **İstihare Duası** (*"Allâhümme innî estehîruke bi-ilmike..."*) veya Türkçe anlamıyla *"Allah\'ım! Bu iş benim dinim, dünyam ve ahiretim için hayırlıysa onu bana nasip ve kolay eyle; değilse benden uzaklaştır"* diye dua edilir.\n'
          '3. Kıbleye dönük olarak yatılır. Rüya görmek şart değildir; kalpte o işe karşı oluşan **ferahlık veya daralma** esas alınır (7 geceye kadar tekrarlanabilir).',
    ),
    IslamicTopicResponse(
      keywords: [
        'teheccüd',
        'teheccüd namazı',
        'gece namazı',
        'kuşluk namazı',
        'duha namazı',
        'evvabin',
        'tesbih namazı',
      ],
      title: 'Nafile Namazlar (Teheccüd, Kuşluk, Evvabin, Tesbih)',
      answer: '✨ **Faziletli Nafile Namazlar:**\n\n'
          '• **Teheccüd:** Yatsıdan sonra uyuyup gecenin son üçte birinde imsaktan önce 2-8 rekat kılınan en faziletli gece namazıdır.\n'
          '• **Kuşluk (Duhâ):** Güneş doğduktan ~45 dk sonra öğleye ~45 dk kalana kadar 2-8 rekat kılınır.\n'
          '• **Evvâbîn:** Akşam namazının sünnetinden sonra 2-6 rekat kılınır.\n'
          '• **Tesbih Namazı:** 4 rekattır; her rekatta 75 defa olmak üzere toplam **300 kez** *"Sübhânallâhi velhamdülillâhi velâ ilâhe illallâhu vallâhu ekber"* okunan çok sevaplı bir namazdır.',
    ),
    IslamicTopicResponse(
      keywords: [
        'seferi',
        'yolculukta namaz',
        'seferilik',
        'kasr',
        'yolcu namazı',
        '90 km',
      ],
      title: 'Seferilik (Yolculuk) Hükümleri',
      answer: '🧳 **Seferilik ve Namazların Kısaltılması:**\n\n'
          '• **Şartlar:** Hanefi mezhebine göre en az **90 km** uzaklığa gitmek ve gidilen yerde **15 günden az** kalmak niyetiyle yola çıkan kişi seferi sayılır.\n'
          '• **Namaz:** 4 rekatlı farz namazlar (Öğle, İkindi, Yatsı) **2 rekat** olarak kılınır. Sabah (2) ve Akşam (3) namazlarının farzı ile Vitir (3) kısaltılmaz.\n'
          '• **Cemaat:** Seferi kişi mukim (yerleşik) imama uyarsa namazı 4 rekat tamamlar; seferi imam namazı 2 rekat kıldırıp selam verdiğinde mukim cemaat ayağa kalkıp 4\'e tamamlar.',
    ),
    IslamicTopicResponse(
      keywords: [
        'mesbuk',
        'cemaate sonradan yetişmek',
        'imama sonradan uymak',
        'cemaatle namaz',
      ],
      title: 'Cemaate Sonradan Yetişen (Mesbuk) Nasıl Kılar?',
      answer: '🕌 **İmama Sonradan Yetişme (Mesbuk) Kuralları:**\n\n'
          '• İmama rükûda yetişen kişi o rekata yetişmiş sayılır; rükûdan sonra yetişirse o rekatı kaçırmış olur.\n'
          '• İmam namazın sonunda sağa-sola selam verirken mesbuk selam vermez; *"Allahu Ekber"* diyerek ayağa kalkar ve **kaçırdığı rekatları** tamamlar.\n'
          '• **Okuma Sırası:** Kaçırdığı rekatları kılarken kıraat açısından ilk rekatlardan başlıyormuş gibi (Fatiha + zamm-ı sure) okur; oturuş sayısı bakımından ise namazın sonuna göre hareket eder.',
    ),
    IslamicTopicResponse(
      keywords: [
        'zammı sure',
        'zamm-ı sure sırası',
        'tadil-i erkan',
        'tadili erkan',
        'namazda okunan sureler',
      ],
      title: 'Zamm-ı Sure Sırası ve Tadil-i Erkan',
      answer: '📖 **Zamm-ı Sure Sırası ve Tadil-i Erkan:**\n\n'
          '• **Sure Sırası:** Kur\'an\'daki tertibe (Mushaf sırasına) uymak sünnettir. İlk rekatta kısa da olsa ikinci rekatta okunandan önce gelen bir sure okunur (örneğin 1. rekatta Fil veya Kevser, 2. rekatta İhlas).\n'
          '• İkinci rekatta arada sadece **1 sure atlayarak** okumak (örneğin 1. rekatta Kâfirûn, 2. rekatta Tebbet okumak) mekruhtur; ya peş peşe okunmalı ya da arada en az iki sure bulunmalıdır.\n'
          '• **Tadil-i Erkan:** Rükû, secde, kavme (rükûdan doğrulma) ve celse (iki secde arası oturuş) rükünlerini acele etmeden, en az bir *"Sübhânallâh"* diyecek kadar sükûnetle yapmaktır (Hanefide vacip, Şafiide farzdır).',
    ),
    IslamicTopicResponse(
      keywords: [
        'kadınların namazı',
        'kadınlar nasıl namaz kılar',
        'kadın namazda',
      ],
      title: 'Kadınların Namaz Kılışındaki Farklar',
      answer: '🧕 **Kadınların Namaz Kılışı (Hanefi Mezhebi):**\n\n'
          'Namazın farzları ve rükünleri kadın ve erkek için aynıdır; yalnızca edep/tesettür gereği duruşlarda şu farklar vardır:\n'
          '• **Tekbir:** Eller omuz hizasına kadar kaldırılır (kulaklara değdirilmez).\n'
          '• **Kıyam:** Sağ el sol elin üzerine konularak göğüs üzerinde bağlanır.\n'
          '• **Rükû:** Erkekler kadar dik eğilinmez, dizler hafif bükülür ve eller dizlerin üzerine parmaklar kapalı olarak konur.\n'
          '• **Secde:** Dirsekler yere ve yanlara yaklaştırılarak toplu halde secde edilir.\n'
          '• **Oturuş:** Ayaklar sağ tarafa çıkarılarak yere oturulur.',
    ),

    // ════════════════════════════ 2. ABDEST & TEMİZLİK ════════════════════════
    IslamicTopicResponse(
      keywords: [
        'abdest nasıl alınır',
        'nasıl abdest alınır',
        'abdestin alınışı',
        'abdestin farzları',
        'abdestin farzı',
        'abdest farz',
        'abdest alma',
      ],
      title: 'Abdest Nasıl Alınır? (Adım Adım ve Farzları)',
      answer: '💧 **Abdest Nasıl Alınır? (Adım Adım):**\n\n'
          '1. **Niyet ve Besmele:** *"Niyet ettim Allah rızası için abdest almaya, Eûzü billâhi mineşşeytânirracîm Bismillâhirrahmânirrahîm"* denir.\n'
          '2. **Eller:** Bileklere kadar parmak aralarıyla birlikte 3 kez yıkanır.\n'
          '3. **Ağız ve Burun:** Sağ avuçla ağza 3 kez su alınıp çalkalanır; ardından burna 3 kez su çekilip sol elle temizlenir.\n'
          '4. **Yüz:** Alın saç bitiminden çene altına ve kulak yumuşaklarına kadar 3 kez yıkanır (**1. Farz**).\n'
          '5. **Kollar:** Önce sağ, sonra sol kol dirseklerle beraber 3\'er kez yıkanır (**2. Farz**).\n'
          '6. **Baş, Kulak ve Boyun:** Islak ellerle başın tamamı veya en az dörtte biri meshedilir (**3. Farz**); serçe parmaklarla kulak içi, başparmaklarla kulak arkası ve elin dışıyla boyun meshedilir.\n'
          '7. **Ayaklar:** Önce sağ, sonra sol ayak parmak aralarından başlanarak topuklarla beraber 3\'er kez yıkanır (**4. Farz**).\n\n'
          '🤲 Bitince Kelime-i Şehadet getirilir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'abdesti bozan',
        'abdesti bozanlar',
        'abdest ne zaman bozulur',
        'abdest bozulur mu',
        'kan abdesti bozar mı',
      ],
      title: 'Abdesti Bozan ve Bozmayan Durumlar',
      answer: '⚠️ **Abdesti Bozan Haller (Hanefi / Şafii):**\n\n'
          '1. İdrar, dışkı, gaz, meni, mezi vb. bir şey çıkması.\n'
          '2. **Kan/İrin:** Hanefi mezhebinde yaradan çıkıp etrafına yayılan kan abdesti bozar; Şafii mezhebinde akıcı kan abdesti bozmaz.\n'
          '3. Ağız dolusu kusmak.\n'
          '4. Bir şeye yaslanarak veya uzanarak uyumak.\n'
          '5. Bayılmak veya rükû-secdeli namazda kahkaha ile gülmek.\n\n'
          '❌ **Bozmayanlar:** Ağlamak, tırnak/saç kesmek, kanamadan kabuk soyulması, oturduğu yerde yaslanmadan hafif uyuklamak abdesti bozmaz.',
    ),
    IslamicTopicResponse(
      keywords: [
        'gusül nasıl alınır',
        'nasıl gusül alınır',
        'boy abdesti nasıl alınır',
        'gusül',
        'gusül abdesti',
        'boy abdesti',
        'gusul',
        'cünüp',
        'guslün farzları',
        'hayız',
        'nifas',
      ],
      title: 'Gusül (Boy) Abdesti Nasıl Alınır?',
      answer: '🌊 **Gusül (Boy) Abdesti Nasıl Alınır? (Adım Adım):**\n\n'
          '1. **Besmele ve Niyet:** *"Bismillâh, niyet ettim Allah rızası için gusül abdesti almaya"* denir.\n'
          '2. **Temizlik:** Önce eller yıkanır, ardından avret yerleri ve bedende necaset varsa temizlenir.\n'
          '3. **Ağız ve Burun (1. ve 2. Farz):** Ağza 3 kez bolca su verilip boğaza kadar çalkalanır (oruçlu değilken gargara); burna 3 kez genze kadar su çekilir.\n'
          '4. **Namaz Abdesti:** Normal bir namaz abdesti alınır (su birikiyorsa ayaklar sonda yıkanabilir).\n'
          '5. **Tüm Vücudu Yıkamak (3. Farz):** Önce başa 3 kez, sonra sağ omuza 3 kez, sonra sol omuza 3 kez su dökülüp bütün vücut **iğne ucu kadar kuru yer kalmayacak şekilde** ovularak yıkanır (göbek çukuru, küpe delikleri ve saç dipleri dahil).',
    ),
    IslamicTopicResponse(
      keywords: [
        'teyemmüm',
        'teyemmüm nasıl alınır',
        'teyemmüm nedir',
        'teyemmümün farzları',
      ],
      title: 'Teyemmüm Nasıl Yapılır?',
      answer: '🏜️ **Teyemmüm (Su Yokluğunda veya Hastalıkta):**\n\n'
          'Su bulunamadığında veya su kullanımı hastalığı artıracaksa temiz toprak, kum, taş veya kireç cinsinden bir yüzeye vurularak yapılır.\n\n'
          '📌 **Yapılışı (2 Farz + Niyet):**\n'
          '1. **Niyet:** *"Niyet ettim Allah rızası için teyemmüm etmeye"* denir.\n'
          '2. **1. Vuruş:** İki el temiz toprağa vurulup silkelenir ve **yüzün tamamı** meshedilir.\n'
          '3. **2. Vuruş:** Eller tekrar vurulup silkelenir; sol elle sağ kol (dirsekle beraber), sağ elle sol kol meshedilir.\n\n'
          '• Abdesti bozan her şey teyemmümü de bozar; ayrıca su bulunup kullanma imkanı doğunca teyemmüm bozulur.',
    ),
    IslamicTopicResponse(
      keywords: [
        'mest',
        'mest üzerine mesh',
        'çorap üzerine mesh',
        'mesh nasıl yapılır',
      ],
      title: 'Mest Üzerine Mesh Hükümleri',
      answer: '🧦 **Mest Üzerine Mesh:**\n\n'
          '• **Şartları:** Abdestli (ayaklar yıkanmış) iken giyilen, topukları örten, su geçirmeyen ve yürünebilen deri veya kalın mestler üzerine mesh edilebilir (ince naylon/pamuk çoraba mesh caiz değildir).\n'
          '• **Süresi:** Mukim (yerleşik) için **24 saat**, seferi (yolcu) için **72 saattir** (süre giyildiğinden değil, giydikten sonra abdestin ilk bozulduğu andan başlar).\n'
          '• **Yapılışı:** Islak elin parmakları açık olarak mestin üst kısmına, ayak parmaklarından topuğa doğru bir kez çekilir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'oje',
        'dövme',
        'lens',
        'yara bandı',
        'alçı',
        'sargı',
        'abdeste engel',
      ],
      title: 'Oje, Dövme, Lens ve Yara Bandı Abdeste Engel mi?',
      answer: '💧 **Abdeste ve Gusle Engel Olan/Olmayan Durumlar:**\n\n'
          '• **Oje:** Tırnak üzerinde su geçirmeyen bir tabaka oluşturduğu için **abdeste ve gusle engeldir**; çıkarılması gerekir.\n'
          '• **Dövme:** Derinin alt tabakasında kaldığı ve suyun üst deriye ulaşmasını engellemediği için yapılmış olan dövme **abdeste ve gusle engel değildir** (ancak yaptırmak dinen haram/sakıncalıdır).\n'
          '• **Göz Lensi:** Göz içi yıkanması gereken bir yer olmadığı için lens abdeste engel değildir.\n'
          '• **Sargı / Alçı / Yara Bandı:** Çıkarılması zarar veriyorsa ıslak elle **üzerine mesh etmek** yeterlidir.',
    ),
    IslamicTopicResponse(
      keywords: ['özür sahibi', 'daimi özür', 'idrar kaçırma', 'burun kanaması'],
      title: 'Özür Sahibi (Daimi Özür) Kimdir?',
      answer: '🩹 **Özür Sahibi Hükümleri (Hanefi):**\n\n'
          '• Abdesti bozan bir akıntı (idrar damlaması, sürekli burun kanaması vb.) **bir namaz vaktinin tamamı boyunca** abdest alıp namaz kılacak kadar bile kesilmezse kişi "özür sahibi" sayılır.\n'
          '• Özür sahibi her namaz vakti girdiğinde abdest alır ve o vakit çıkana kadar bu özrü abdestini bozmaz (vakit çıkınca abdest bozulur).\n'
          '• Başka bir abdest bozucu durum olursa yeniden abdest alması gerekir.',
    ),

    // ════════════════════════════ 3. ORUÇ & RAMAZAN ═══════════════════════════
    IslamicTopicResponse(
      keywords: [
        'oruç nasıl tutulur',
        'nasıl oruç tutulur',
        'orucun tutuluşu',
        'oruç tutmak',
        'oruç nasıl başlar',
        'oruç nasıl açılır',
      ],
      title: 'Oruç Nasıl Tutulur? (Adım Adım Rehber)',
      answer: '🌙 **Oruç Nasıl Tutulur? (Adım Adım):**\n\n'
          '1. **Sahur:** İmsak vaktinden önce kalkılıp yemek yenir ve su içilir (sahur sünnettir ve bereketlidir). İmsak girdiği anda yeme-içme bırakılır.\n'
          '2. **Niyet:** Kalben oruç tutmaya niyet edilir ve *"Niyet ettim Allah rızası için yarınki Ramazan orucunu tutmaya"* denir (Ramazan orucunda öğleden ~1 saat öncesine kadar da niyet edilebilir; kaza/adak oruçlarında imsaktan önce niyet şarttır).\n'
          '3. **Gün Boyu Oruç ve Edep:** İmsak vaktinden akşam ezanına kadar yeme, içme ve cinsel ilişkiden uzak durulur. Ayrıca gözü, dili ve kalbi gıybet, yalan ve kötü sözden korumak orucun sevabını artırır.\n'
          '4. **İftar (Orucu Açma):** Akşam ezanı okununca vakit kaybetmeden hurma veya su ile oruç açılır ve **"Allâhümme leke sumtü ve bike âmentü ve aleyke tevekkeltü ve alâ rızkıke eftartü"** (*"Allah\'ım! Senin rızan için oruç tuttum, Sana inandım, Sana güvendim ve Senin verdiğin rızıkla orucumu açtım"*) duası okunur.',
    ),
    IslamicTopicResponse(
      keywords: [
        'orucu bozan',
        'orucu bozanlar',
        'oruç ne zaman bozulur',
        'orucu bozar mı',
        'kaza ve kefaret',
      ],
      title: 'Orucu Bozan ve Bozmayan Haller',
      answer: '🌙 **Oruç Hükümleri:**\n\n'
          '🔴 **Hem Kaza Hem Kefaret Gerektirenler (60 + 1 gün):**\n'
          'Ramazan orucuna niyetli iken bilerek, mazeretsiz yemek, içmek veya cinsel ilişkide bulunmak.\n\n'
          '🟡 **Yalnızca Kaza Gerektirenler (1 gün):**\n'
          '• İlaç yutmak, besleyici serum/iğne yaptırmak.\n'
          '• Abdest alırken hataen boğaza su kaçması.\n'
          '• Kendi isteğiyle ağız dolusu kusmak.\n\n'
          '🟢 **Orucu Bozmayanlar:**\n'
          '• Unutarak yiyip içmek (hatırlayınca hemen bırakılmalı).\n'
          '• Kan vermek, banyo yapmak, parfüm koklamak, diş fırçalamak (su/macun yutmadan).',
    ),
    IslamicTopicResponse(
      keywords: [
        'burun spreyi',
        'burun spreyi orucu bozar mı',
        'göz damlası',
        'göz damlası orucu bozar mı',
        'kulak damlası',
        'astım spreyi',
        'astım spreyi orucu bozar mı',
        'iğne orucu',
        'aşı orucu',
        'serum',
      ],
      title: 'Tıbbi Uygulamalar (Sprey, Damla, İğne) Orucu Bozar mı?',
      answer: '🩺 **Diyanet Fetvasına Göre Tıbbi İşlemler:**\n\n'
          '• **Burun Spreyi:** Burun mukozasından emilip mideye ulaşmadığı sürece orucu **bozmaz** (genizden boğaza akıp yutulursa bozar).\n'
          '• **Göz Damlası:** Çok az miktar gözeneklerden emildiği için orucu **bozmaz**.\n'
          '• **Kulak Damlası:** Kulak zarı delik değilse orucu **bozmaz**.\n'
          '• **Astım Spreyi (İnhaler):** Nefes darlığını gideren hava/ilaç doğrudan akciğere gittiği için Diyanet\'e göre orucu **bozmaz**.\n'
          '• **İğne / Aşı / Serum:** Gıda ve keyif verici olmayan tedavi iğneleri (kas/damar içi ağrı kesici, antibiyotik, aşı) orucu **bozmaz**; vitamin ve besleyici serumlar ise orucu **bozar**.',
    ),
    IslamicTopicResponse(
      keywords: [
        'sahura kalkmadan',
        'imsak vakti',
        'sahurda ezan okunurken',
        'oruç niyeti',
        'sahur',
      ],
      title: 'Sahur, İmsak ve Oruç Niyeti',
      answer: '🌙 **Sahur ve Niyet Kuralları:**\n\n'
          '• **Sahura Kalkmadan Oruç:** Sahura kalkmak sünnettir ve bereketlidir; ancak sahura kalkamayan kişi güneş tepeden batıya kaymadan (yaklaşık öğleden 1 saat öncesine kadar), imsaktan sonra hiçbir şey yiyip içmemişse niyet edip Ramazan orucunu tutabilir.\n'
          '• **İmsak Vakti:** İmsak girdiği anda yeme-içme kesilmelidir; ezan okunmaya başladığında ağızdaki lokma yutulmadan çıkarılmalıdır.\n'
          '• **Kaza/Kefaret/Adak Orucu:** Bu oruçlara mutlaka imsak vaktinden önce (geceden) niyet edilmiş olmalıdır.',
    ),
    IslamicTopicResponse(
      keywords: ['unutarak yemek', 'oruçluyken unutarak', 'yanlışlıkla yedim'],
      title: 'Unutarak Yemek İçmek Orucu Bozar mı?',
      answer: '💧 **Unutarak Yiyip İçmek:**\n\n'
          'Peygamber Efendimiz (s.a.v.) *"Kim oruçlu olduğunu unutarak yer veya içerse orucunu tamamlasın; çünkü onu Allah yedirip içirmiştir"* buyurmuştur (Buhârî, Müslim).\n\n'
          '• Hatırlandığı anda ağızdaki lokma hemen çıkarılıp ağız su ile çalkalanır ve oruca devam edilir. Bilerek devam edilirse oruç bozulur.',
    ),
    IslamicTopicResponse(
      keywords: ['fitre', 'fıtır sadakası', 'fidye', 'oruç fidyesi'],
      title: 'Fitre (Fıtır Sadakası) ve Fidye',
      answer: '🤲 **Fitre ve Fidye Nedir, Kimler Verir?**\n\n'
          '• **Fitre (Vacip):** Ramazan bayramına kavuşan ve temel ihtiyaçları dışında nisap miktarı (80.18 gr altın değerinde) mala sahip her Müslümanın kendisi ve küçük çocukları için vermesi vacip olan sadakadır. Bayram namazından önce verilmesi faziletlidir; bir günlük yemek (iki öğün) bedelidir.\n'
          '• **Fidye:** İhtiyarlık veya iyileşme ümidi olmayan hastalık sebebiyle oruç tutamayan ve kaza da edemeyecek kimselerin tutamadıkları her gün için bir fakiri bir gün doyuracak (fitre miktarı) bedel ödemesidir. Sonradan iyileşirse kaza eder.',
    ),
    IslamicTopicResponse(
      keywords: ['itikaf', 'kadir gecesi', 'bin aydan hayırlı', 'şevval orucu', '6 gün orucu', 'aşure orucu'],
      title: 'Kadir Gecesi, İtikaf ve Şevval Oruçları',
      answer: '✨ **Mübarek Gün ve Nafile Oruçlar:**\n\n'
          '• **Kadir Gecesi:** Kur\'an\'ın indirilmeye başlandığı, *"bin aydan daha hayırlı"* gecedir. Ramazan\'ın son 10 gününde (özellikle 27. gecede) aranır. *"Allâhümme inneke afüvvün tuhibbü\'l-afve fa\'fü annî"* duası okunur.\n'
          '• **İtikaf:** Ramazan\'ın son 10 gününde ibadet niyetiyle camide kalmaktır (sünnet-i kifayedir).\n'
          '• **Şevval Orucu:** Ramazan\'dan sonra Şevval ayında 6 gün oruç tutmak bütün yılı oruçlu geçirmiş gibi sevap kazandırır.\n'
          '• **Aşure Orucu:** Muharrem ayının 9-10 veya 10-11. günleri tutulması sünnettir.',
    ),

    // ═══════════════════════ 4. ZEKAT, KURBAN, HAC, TİCARET ═══════════════════
    IslamicTopicResponse(
      keywords: [
        'zekat',
        'zekât',
        'zekat nasıl verilir',
        'zekat nasıl hesaplanır',
        'nisap',
        'zekat kimlere verilir',
        'zekat kimlere verilmez',
        'zekat hesaplama',
      ],
      title: 'Zekat Nasıl Verilir, Nasıl Hesaplanır?',
      answer: '💰 **Zekat Nasıl Hesaplanır ve Nasıl Verilir?**\n\n'
          '1. **Nisap ve Yıl Şartı:** Temel ihtiyaçlar ve borçlar çıkarıldıktan sonra elde **80.18 gram altın** veya karşılığı nakit/ticaret malı varsa ve üzerinden **1 kameri yıl** geçtiyse zekat farz olur.\n'
          '2. **Hesaplama:** Zekata tabi net birikimin **%2.5\'i (40\'ta 1\'i)** hesaplanır (ör. 400.000 TL için 10.000 TL).\n'
          '3. **Verilişi:** Verirken **"zekat"** niyeti taşınır (alıcıya "bu zekattır" demek gerekmez, hediye gibi verilebilir).\n\n'
          '👥 **Kimlere Verilir (Tevbe, 60)?** Fakirler, düşkünler, borçlular, yolda kalmışlar (ihtiyaç sahibi kardeş, amca, dayı, teyze, hala ve yeğenlere verilmesi çok faziletlidir).\n'
          '❌ **Kimlere Verilmez?** Anne-baba, dede-nine, çocuk-torun, eşler birbirine ve zenginlere zekat verilmez.',
    ),
    IslamicTopicResponse(
      keywords: [
        'kurban',
        'kurban nasıl kesilir',
        'kurban şartları',
        'kurban kesmek',
        'kurban hisse',
        'adak kurbanı',
        'akika',
      ],
      title: 'Kurban Nasıl Kesilir? (Şartları ve Adabı)',
      answer: '🐑 **Kurban Nasıl Kesilir? (Adım Adım ve Hükümler):**\n\n'
          '1. **Vakit ve Şart:** Kurban bayramının 1. günü bayram namazından sonra 3. gün akşamına kadar kesilir. Nisap miktarı (80.18 gr altın veya dengi) malı olan Müslümana vaciptir. Koyun/keçi 1 kişi; sığır/deve en fazla **7 kişi** ortak kesilebilir.\n'
          '2. **Kesim Adabı:** Hayvan eziyet edilmeden kıbleye doğru sol yanı üzerine yatırılır, ayakları bağlanır, kurban duası (*"İnnî veccehtü..."*) okunur.\n'
          '3. **Tekbir ve Besmele:** Kesim anında **"Bismillâhi Allâhu Ekber"** denir ve keskin bıçakla yemek borusu, nefes borusu ve şah damarları tek seferde kesilir.\n'
          '4. **Paylaşım:** Etin üçe bölünüp bir kısmının fakirlere, bir kısmının komşu/akrabaya, bir kısmının aileye ayrılması müstehaptır (**Adak kurbanından** adayan ve ailesi yiyemez, tamamı dağıtılır).',
    ),
    IslamicTopicResponse(
      keywords: [
        'hac',
        'umre',
        'hac nasıl yapılır',
        'haccın farzları',
        'umre nasıl yapılır',
        'ihram',
        'tavaf',
        'sa\'y',
      ],
      title: 'Hac ve Umre Nasıl Yapılır?',
      answer: '🕋 **Hac ve Umre Nasıl Yapılır?**\n\n'
          '• **Umre (Adım Adım):**\n'
          '1. Mîkat sınırında boy abdesti alınıp **İhrama** girilir ve niyet edilip *Telbiye* getirilir.\n'
          '2. Kâbe etrafında **7 şavt Tavaf** yapılır ve 2 rekat tavaf namazı kılınır.\n'
          '3. Safâ ve Merve tepeleri arasında **7 kez Sa\'y** yapılır.\n'
          '4. Saç tıraşı olunarak ihramdan çıkılır.\n\n'
          '• **Hac (Farz):** Zilhicce ayında yapılır; umreye ek olarak **Arefe günü Arafat\'ta vakfe** (farz), Müzdelife vakfesi, Mina\'da şeytan taşlama, kurban kesme ve Ziyaret Tavafı (farz) yerine getirilir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'kripto',
        'bitcoin',
        'coin',
        'blockchain',
        'kripto para caiz mi',
        'borsa caiz mi',
        'hisse senedi caiz mi',
      ],
      title: 'Kripto Para ve Borsa Hükmü',
      answer: '⚖️ **Kripto Para ve Borsa Hakkında Fıkhi Görüş (Diyanet):**\n\n'
          '• **Kripto Paralar (Bitcoin vb.):** Diyanet İşleri Yüksek Kurulu\'na göre, arkasında merkezi bir otorite ve devlet güvencesi bulunmaması, aşırı belirsizlik (garar), spekülasyon ve aldatmaya açık olması sebebiyle dijital kripto paraların alım-satımı **caiz görülmemiştir**.\n'
          '• **Borsa / Hisse Senedi:** Faizsiz, helal alanda üretim/ticaret yapan (katılım endeksine uygun) şirketlerin hisselerine uzun vadeli ortaklık niyetiyle yatırım yapmak caizdir; kaldıraçlı işlemler, açığa satış ve faiz/haram sektörü barındıran hisseler caiz değildir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'faiz',
        'kredi',
        'banka kredisi',
        'kredi kartı',
        'taksit',
        'vade farkı',
        'katılım bankası',
      ],
      title: 'Faiz, Banka Kredisi ve Vade Farkı',
      answer: '🚫 **Faiz ve Ticaret Hükümleri:**\n\n'
          '• **Faiz (Riba):** Kur\'an-ı Kerim\'de (Bakara, 275-279) ve hadislerde kesin olarak haram kılınmıştır. İhtiyaç, ev veya araç için faizli nakit kredi çekmek caiz değildir (hayati zaruret halleri müstesna).\n'
          '• **Vadeli Satış (Vade Farkı):** Bir malın peşin fiyatıyla taksitli fiyatının baştan net olarak belirlenmesi şartıyla taksitli satılması caizdir.\n'
          '• **Kredi Kartı:** Ödemeler zamanında yapılıp hiç gecikme faizine düşülmezse sadece ödeme aracı olarak kullanılabilir.',
    ),
    IslamicTopicResponse(
      keywords: ['kumar', 'şans oyunu', 'piyango', 'iddaa', 'bahis', 'çekiliş', 'loto'],
      title: 'Kumar, İddaa, Bahis ve Şans Oyunları',
      answer: '⚠️ **Kumar ve Şans Oyunları (Mâide Suresi, 90):**\n\n'
          '• Karşılığında para veya menfaat ortaya konulan her türlü şans oyunu (iddaa, bahis, milli piyango, sayısal loto, kazı kazan, sanal kumar) İslam\'da **haramdır**.\n'
          '• Haksız kazanç sağladığı ve emeğe dayanmadığı için buradan elde edilen gelir helal değildir.\n'
          '• Hiçbir ücret ödemeden veya normal fiyatlı bir ürün alırken satıcının kendi kârından verdiği hediye çekilişlerine katılmak ise caizdir.',
    ),

    // ════════════════════ 5. AİLE, AHLAK & GÜNLÜK HAYAT ═══════════════════════
    IslamicTopicResponse(
      keywords: ['nikah', 'dini nikah', 'nikahın şartları', 'mehir', 'evlilik', 'imam nikahı'],
      title: 'Nikahın Şartları ve Mehir',
      answer: '💍 **İslam\'da Nikahın Şartları:**\n\n'
          '1. Evlenecek kişilerin arasında dinen evlenme engeli bulunmaması.\n'
          '2. Tarafların evlenmeyi açıkça kabul etmesi (**icap ve kabul**).\n'
          '3. Akıl baliğ ve hür **iki erkek** (veya 1 erkek 2 kadın) Müslüman şahidin hazır bulunması.\n'
          '4. **Mehir:** Kadının hakkıdır; nikah esnasında veya sonrasında verilmek üzere belirlenen mal/altındır.\n\n'
          '• *Not:* Şafii ve diğer üç mezhepte kadının velisinin izni de şarttır; ayrıca günümüzde resmi nikah da hakların korunması için gereklidir.',
    ),
    IslamicTopicResponse(
      keywords: ['boşanma', 'talak', 'iddet', 'üç talak'],
      title: 'Boşanma (Talak) ve İddet Süresi',
      answer: '⚖️ **Boşanma ve İddet Hükümleri:**\n\n'
          '• Peygamberimiz (s.a.v.) *"Allah katında en sevilmeyen helal boşanmadır"* buyurmuştur; sorunlar önce hakem ve ıslah ile çözülmeye çalışılır.\n'
          '• **İddet:** Boşanan kadının yeniden evlenebilmesi için beklemesi gereken süredir (3 hayız/temizlik dönemi; hamile ise doğuma kadar; adetten kesilmişse 3 ay). Vefat iddeti ise 4 ay 10 gündür.',
    ),
    IslamicTopicResponse(
      keywords: ['kul hakkı', 'helallik', 'gıybet', 'iftira', 'yalan', 'dedikodu'],
      title: 'Kul Hakkı, Gıybet ve Helalleşme',
      answer: '⚖️ **Kul Hakkı ve Dilin Afetleri:**\n\n'
          '• **Kul Hakkı:** Allah Teâlâ kendi hakkına giren günahları tövbe ile affeder; ancak kul hakkını **hak sahibi bağışlamadıkça affetmez**.\n'
          '• **Gıybet:** Bir kimsenin arkasından, duysa hoşlanmayacağı bir özelliğini söylemektir (Hucurât, 12). Eğer söylenen şey onda yoksa bu **iftiradır** ve günahı daha büyüktür.\n'
          '• **Helalleşme:** Maddi haklar iade edilmeli, manevi kırgınlıklarda helallik istenmeli, ulaşılamayan kişiler için çokça dua ve istiğfar edilip adlarına sadaka verilmelidir.',
    ),
    IslamicTopicResponse(
      keywords: ['anne baba hakkı', 'ana baba', 'sıla-i rahim', 'akraba ziyareti'],
      title: 'Anne-Baba Hakkı ve Sıla-i Rahim',
      answer: '❤️ **Anne-Baba Hakkı (İsrâ Suresi, 23):**\n\n'
          '• Yüce Allah kendisine ibadetten hemen sonra anne-babaya iyilik etmeyi emretmiş, onlara **"öf" bile demeyi** yasaklamıştır.\n'
          '• Allah\'a isyan (haram) içermeyen konularda anne-babanın gönlünü hoş tutmak, yaşlandıklarında hizmet etmek en büyük ibadetlerdendir.\n'
          '• **Sıla-i Rahim:** Akrabaları ziyaret etmek, hal hatır sormak ömrün ve rızkın bereketlenmesine vesiledir.',
    ),
    IslamicTopicResponse(
      keywords: ['köpek beslemek', 'kedi beslemek', 'müzik dinlemek', 'helal gıda', 'jelatin', 'alkol'],
      title: 'Günlük Hayat Fıkhı (Evcil Hayvan, Müzik, Gıda)',
      answer: '🌿 **Günlük Hayat Fıkhı Özeti:**\n\n'
          '• **Kedi:** Evde beslemek caiz ve temizdir (Peygamberimiz kedi için *"etrafınızda dolaşan temiz hayvanlardandır"* buyurmuştur).\n'
          '• **Köpek:** Güvenlik, çobanlık veya av gibi ihtiyaçlar için bahçede beslemek caizdir; ancak salyasının necis sayılması (Şafii/Hanbeli) ve ev içi temizlik hassasiyeti nedeniyle zorunluluk olmadan ev içinde beslemek uygun görülmemiştir.\n'
          '• **Müzik:** Haram ve fuhşa teşvik etmeyen, ibadetleri aksatmayan güzel sözlü müzik ve ilahiler dinlemek Diyanet\'e göre caizdir.\n'
          '• **Alkol ve Domuz:** Katkılı alkol ve domuz türevli (domuz jelatini vb.) gıdalar haramdır.',
    ),
    IslamicTopicResponse(
      keywords: ['nazar', 'nazar duası', 'şifa duası', 'büyü', 'muska', 'felak', 'nas'],
      title: 'Nazar, Şifa Duaları ve Korunma',
      answer: '🛡️ **Nazar ve Şifa Duaları:**\n\n'
          '• **Korunma:** Ayet-el Kürsi ile **İhlas, Felak ve Nas** surelerini sabah-akşam ve yatarken okumak en güçlü manevi kalkandır.\n'
          '• **Nazar Duası:** *"Eûzü bikelimâtillâhi\'t-tâmmeti min külli şeytânin ve hâmmetin ve min külli aynin lâmmeh."* (Her şeytandan, zararlıdan ve kem gözden Allah\'ın eksiksiz kelimelerine sığınırım.)\n'
          '• **Şifa Duası:** *"Ezhibi\'l-be\'se Rabbe\'n-nâs, işfi ve ente\'ş-şâfî, lâ şifâe illâ şifâuk, şifâen lâ yuğâdiru sekamâ."*\n'
          '• Büyü yaptırmak ve fal baktırmak kesinlikle haramdır.',
    ),
    IslamicTopicResponse(
      keywords: ['vefat eden', 'ölmüşler için', 'kabir ziyareti', 'sadaka-i cariye', 'hatim bağışlama'],
      title: 'Vefat Eden Yakınlarımız İçin Neler Yapabiliriz?',
      answer: '🤲 **Vefat Edenler İçin Yapılabilecek Ameller:**\n\n'
          'Peygamber Efendimiz (s.a.v.) kişinin vefatından sonra amel defterinin 3 şeyle açık kaldığını bildirmiştir:\n'
          '1. **Sadaka-i Cariye:** Çeşme, cami, okul, fidan dikimi veya ihtiyaç sahiplerine sürekli fayda sağlayan hayırlar yaptırmak.\n'
          '2. **Faydalı İlim:** Arkasında hayırlı eser veya öğrenci bırakmak.\n'
          '3. **Hayırlı Evladın Duası:** Okunan Kur\'an, hatim, Yasin ve yapılan duaların sevabını bağışlamak.\n\n'
          '• Kabir ziyaretinde *"Esselâmü aleyküm ehle\'d-diyâr..."* diye selam verilir ve dua edilir.',
    ),

    // ════════════════════ 6. İMAN, SİYER, MEZHEPLER & DUALAR ══════════════════
    IslamicTopicResponse(
      keywords: ['islamın şartları', 'imanın şartları', 'amentü', 'kelime-i şehadet'],
      title: 'İslam\'ın 5 ve İmanın 6 Şartı',
      answer: '🌟 **İslam\'ın 5 Şartı:**\n'
          '1. Kelime-i Şehadet getirmek (*Eşhedü en lâ ilâhe illallâh ve eşhedü enne Muhammeden abdühû ve resûlüh*)\n'
          '2. Namaz kılmak\n'
          '3. Oruç tutmak\n'
          '4. Zekat vermek\n'
          '5. Hacca gitmek\n\n'
          '✨ **İmanın 6 Şartı (Âmentü):**\n'
          'Allah\'a, meleklerine, kitaplarına, peygamberlerine, ahiret gününe ve kadere (hayır ve şerrin Allah\'tan olduğuna) inanmak.',
    ),
    IslamicTopicResponse(
      keywords: ['kader', 'kaza ve kader', 'tevekkül', 'cüzi irade'],
      title: 'Kaza, Kader ve Tevekkül',
      answer: '🌌 **Kader, Kaza ve Tevekkül:**\n\n'
          '• **Kader:** Allah\'ın ezelden ebede olacak her şeyi ilmiyle bilip takdir etmesidir.\n'
          '• **Kaza:** Takdir edilen şeylerin zamanı gelince Allah tarafından yaratılmasıdır.\n'
          '• **İrade ve Sorumluluk:** İnsan **cüz\'î iradesiyle** iyiyi veya kötüyü tercih eder; Allah da kulun seçimine göre yaratır. Bu yüzden insan yaptıklarından sorumludur.\n'
          '• **Tevekkül:** Önce elden gelen bütün tedbirleri alıp çalışmak (*"Önce deveni bağla, sonra Allah\'a tevekkül et"*), ardından sonucu Allah\'a bırakmaktır.',
    ),
    IslamicTopicResponse(
      keywords: [
        'tövbe',
        'tevbe',
        'tövbe nasıl edilir',
        'nasıl tövbe edilir',
        'istiğfar',
        'seyyidül istiğfar',
        'günahlar affolur mu',
      ],
      title: 'Tövbe Nasıl Edilir? (Tevbe-i Nasuh ve Seyyidül İstiğfar)',
      answer: '🕊️ **Tövbe Nasıl Edilir? (4 Adımda Samimi Tövbe):**\n\n'
          '1. İşlenen günahtan o anda **vazgeçmek** (mümkünse abdest alıp 2 rekat tövbe namazı kılmak).\n'
          '2. Yapılan günaha kalpten **pişmanlık duymak**.\n'
          '3. Bir daha o günaha dönmemeye **kesin azmetmek**.\n'
          '4. Kul hakkı varsa hak sahibiyle **helalleşmek**.\n\n'
          '👑 **Seyyidü\'l-İstiğfar:**\n'
          '*"Allâhümme ente Rabbî lâ ilâhe illâ ente halaktenî ve ene abdüke ve ene alâ ahdike ve va\'dike mesteta\'tü. Eûzü bike min şerri mâ sana\'tü, ebû\'ü leke bi-ni\'metike aleyye ve ebû\'ü bi-zenbî fağfirlî fe-innehû lâ yağfiru\'z-zünûbe illâ ente."*',
    ),
    IslamicTopicResponse(
      keywords: [
        'dua nasıl edilir',
        'nasıl dua edilir',
        'dua adabı',
        'duanın kabul olması',
      ],
      title: 'Dua Nasıl Edilir? (Dua Adabı)',
      answer: '🤲 **Dua Nasıl Edilir? (Adım Adım Dua Adabı):**\n\n'
          '1. **Hazırlık:** Mümkünse abdestli olup Kıbleye dönülür ve eller göğüs hizasında semaya doğru açılır.\n'
          '2. **Hamd ve Salavat:** Duaya *"Elhamdülillâhi Rabbil-âlemîn"* diyerek Allah\'a hamd ve Peygamberimize (s.a.v.) **salavat** (*"Allâhümme salli alâ Muhammed"*) getirerek başlanır.\n'
          '3. **İhlâs ve Yakarış:** Allah\'ın güzel isimleriyle (Esmaül Hüsna) içten, acele etmeden, kabul olacağına inanarak hem dünya hem ahiret hayrı istenir; mümin kardeşler de duaya katılır.\n'
          '4. **Bitiriş:** Tekrar salavat ve *"Âmîn, velhamdülillâhi Rabbil-âlemîn"* denerek eller yüze sürülür.',
    ),
    IslamicTopicResponse(
      keywords: [
        'tesbihat nasıl yapılır',
        'zikir nasıl çekilir',
        'namazdan sonra tesbihat',
        '33 sübhanallah',
        'namaz tesbihatı',
      ],
      title: 'Namaz Tesbihatı ve Zikir Nasıl Çekilir?',
      answer: '📿 **Namaz Tesbihatı Nasıl Yapılır? (Adım Adım):**\n\n'
          'Farz namazdan selam verildikten sonra:\n'
          '1. **"Allâhümme ente\'s-selâmü ve minke\'s-selâm, tebârekte yâ ze\'l-celâli ve\'l-ikrâm"** denir.\n'
          '2. *"Alâ Resûlinâ salavât"* denerek salavat getirilir, ardından **Sübhânallâhi velhamdülillâhi velâ ilâhe illallâhu vallâhu ekber** okunur.\n'
          '3. **Ayet-el Kürsî** okunur.\n'
          '4. **Tesbihat:**\n'
          '• **33 defa** *"Sübhânallâh"*\n'
          '• **33 defa** *"Elhamdülillâh"*\n'
          '• **33 defa** *"Allâhu Ekber"*\n'
          '5. Sonunda **"Lâ ilâhe illallâhu vahdehû lâ şerîke leh, lehü\'l-mülkü ve lehü\'l-hamdü ve hüve alâ külli şey\'in kadîr"** denerek eller açılıp dua edilir.\n\n'
          'Ezanım\'daki **Zikirmatik** ile günlük zikirlerinizi de kolayca takip edebilirsiniz.',
      actionTitle: 'Zikirmatiğe Git',
      actionType: 'dhikr',
      actionIcon: Icons.touch_app_rounded,
    ),
    IslamicTopicResponse(
      keywords: ['4 büyük melek', 'dört büyük melek', 'cebrail', 'mikail', 'israfil', 'azrail', '4 büyük kitap'],
      title: '4 Büyük Melek ve 4 Büyük Kitap',
      answer: '✨ **4 Büyük Melek:**\n'
          '• **Cebrâil (a.s.):** Peygamberlere vahiy getirmekle görevlidir.\n'
          '• **Mîkâil (a.s.):** Tabiat olayları, yağmur ve rızıkların dağıtımıyla görevlidir.\n'
          '• **İsrâfîl (a.s.):** Kıyamet ve diriliş için Sûr\'a üflemekle görevlidir.\n'
          '• **Azrâil (a.s.):** Eceli gelenlerin ruhunu almakla görevlidir.\n\n'
          '📖 **4 Büyük İlahi Kitap:**\n'
          '• **Tevrat** (Hz. Mûsâ), **Zebur** (Hz. Dâvûd), **İncil** (Hz. Îsâ), **Kur\'an-ı Kerim** (Hz. Muhammed s.a.v. — bozulmamış son ilahi kitap).',
    ),
    IslamicTopicResponse(
      keywords: ['4 halife', 'dört halife', 'ebu bekir', 'hz ömer', 'hz osman', 'hz ali'],
      title: 'Dört Büyük Halife (Hulefâ-yi Râşidîn)',
      answer: '🕌 **Dört Büyük Halife:**\n\n'
          '1. **Hz. Ebû Bekir (r.a.):** İlk halife, Sıddîk; zekat vermeyenlerle mücadele etti ve Kur\'an sayfalarını ilk kez bir araya (**Mushaf**) toplattı.\n'
          '2. **Hz. Ömer (r.a.):** Fârûk; adaletiyle meşhurdur, Hicri takvimi başlattı, divan teşkilatını kurdu.\n'
          '3. **Hz. Osman (r.a.):** Zinnûreyn; Kur\'an-ı Kerim\'i çoğaltıp başlıca İslam merkezlerine gönderdi.\n'
          '4. **Hz. Ali (r.a.):** İlim şehrinin kapısı, Peygamberimizin amcasının oğlu ve damadıdır.',
    ),
    IslamicTopicResponse(
      keywords: [
        'peygamberimiz',
        'hz muhammed',
        'siyer',
        'hicret',
        'bedir',
        'uhud',
        'hendek',
        'veda hutbesi',
      ],
      title: 'Peygamber Efendimiz (s.a.v.) Hayatı ve Dönüm Noktaları',
      answer: '🌹 **Hz. Muhammed Mustafa (s.a.v.) Siyer Özeti:**\n\n'
          '• **Doğumu:** 571 yılı Rebiülevvel ayının 12. gecesi Mekke\'de doğdu (Babası Abdullah, annesi Âmine).\n'
          '• **İlk Vahiy (610):** Hira Mağarası\'nda Alak Suresi\'nin ilk 5 ayeti (*"Oku!"*) ile peygamberlik verildi.\n'
          '• **Hicret (622):** Mekke\'den Medine\'ye göç edildi ve ilk İslam toplumu kuruldu.\n'
          '• **Başlıca Gazveler:** Bedir (624 - İlk zafer), Uhud (625 - Hz. Hamza şehit oldu), Hendek (627), Mekke\'nin Fethi (630).\n'
          '• **Veda Hutbesi ve Vefatı (632):** İnsan hakları, eşitlik, kul hakkı ve Kur\'an ile Sünnete sarılmayı vasiyet ederek 63 yaşında Medine\'de vefat etti.',
    ),
    IslamicTopicResponse(
      keywords: ['4 mezhep', 'dört mezhep', 'hanefi', 'şafii', 'maliki', 'hanbeli', 'mezhep nedir'],
      title: 'Ehl-i Sünnetin 4 Hak Ameli Mezhebi',
      answer: '📚 **4 Hak Fıkıh Mezhebi:**\n\n'
          '1. **Hanefî Mezhebi:** İmam-ı Âzam Ebû Hanîfe (Türkiye, Orta Asya ve Balkanlar\'da yaygındır).\n'
          '2. **Şâfiî Mezhebi:** İmam Muhammed bin İdris eş-Şâfiî (Doğu/Güneydoğu Anadolu, Mısır ve Endonezya\'da yaygındır).\n'
          '3. **Mâlikî Mezhebi:** İmam Mâlik bin Enes (Kuzey Afrika\'da yaygındır).\n'
          '4. **Hanbelî Mezhebi:** İmam Ahmed bin Hanbel (Arap Yarımadası\'nda yaygındır).\n\n'
          '• İtikatta (inançta) ise **Mâtürîdî** ve **Eş\'arî** mezhepleri Ehl-i Sünnet çizgisindedir.',
    ),
    IslamicTopicResponse(
      keywords: [
        'namaz duaları',
        'sübhaneke',
        'ettehiyyatü',
        'tahiyyat',
        'salli barik',
        'rabbena',
      ],
      title: 'Namaz Duaları ve Anlamları',
      answer: '🤲 **Başlıca Namaz Duaları:**\n\n'
          '• **Sübhaneke:** *"Sübhânekellâhümme ve bihamdik ve tebârekesmük ve teâlâ ceddük (ve celle senâük) velâ ilâhe ğayrük."* (Allah\'ım! Sen eksik sıfatlardan münezzehsin, Sana hamdederim.)\n'
          '• **Ettehiyyâtü:** Miraç\'ta Allah Teâlâ ile Peygamberimiz arasındaki selamlaşmayı içerir.\n'
          '• **Salli - Bârik:** Peygamber Efendimize ve Hz. İbrahim\'e salavat ve bereket duasıdır.\n'
          '• **Rabbenâ Âtinâ / Rabbenâğfirlî:** Dünya ve ahiret iyiliği ile anne-baba ve müminler için bağışlanma duasıdır.',
    ),
    IslamicTopicResponse(
      keywords: [
        'sınav duası',
        'rızık duası',
        'borç duası',
        'sıkıntı duası',
        'uyku duası',
        'yemek duası',
        'yolculuk duası',
      ],
      title: 'Günlük Hayatta Okunacak Dualar',
      answer: '🌿 **Günlük İhtiyaçlara Göre Peygamberimizin Duaları:**\n\n'
          '• **Zor İş / Sınav Duası:** *"Rabbi yessir velâ tuassir, Rabbi temmim bil-hayr."* (Rabbim kolaylaştır, zorlaştırma; hayırla tamamlat.) Ayrıca Tâhâ 25-28: *"Rabbişrah lî sadrî ve yessir lî emrî..."*\n'
          '• **Rızık ve Borçtan Kurtulma Duası:** *"Allâhümme\'kfini bi-halâlike an harâmike ve ağninî bi-fadlike ammen sivâk."*\n'
          '• **Sıkıntı ve Üzüntü Duası (Hz. Yunus Duası):** *"Lâ ilâhe illâ ente sübhâneke innî küntü mine\'z-zâlimîn."*\n'
          '• **Yemekten Sonra:** *"Elhamdülillâhillezî et\'amenâ ve sekânâ ve cealenâ müslimîn."*',
    ),
    IslamicTopicResponse(
      keywords: ['ayetel kürsi', 'ayet-el kürsi', 'ayet el kürsi', 'ayetelkürsi', 'bakara 255'],
      title: 'Ayet-el Kürsi (Bakara Suresi 255. Ayet)',
      answer: '👑 **Ayet-el Kürsi (Ayetlerin Efendisi):**\n\n'
          'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ...\n\n'
          '📖 **Meali (Bakara, 255):**\n'
          '"Allah, O\'ndan başka ilah yoktur; O, Hayy\'dır (diridir), Kayyûm\'dur (bütün varlığı ayakta tutandır). O\'nu ne bir uyuklama tutabilir ne de uyku. Göklerde ve yerde ne varsa hepsi O\'nundur. İzni olmaksızın O\'nun huzurunda şefaat edecek kimdir? O, kullarının önlerindekini de arkalarındakini de bilir. Onlar O\'nun ilminden, kendisinin dilediği kadarından başka hiçbir şeyi kavrayamazlar. O\'nun kürsüsü bütün gökleri ve yeri kaplayıp kuşatmıştır. Onları koruyup gözetmek O\'na güç gelmez. O, yücedir, büyüktür."\n\n'
          '🤲 **Fazileti:** Her farz namazın ardından Ayet-el Kürsi okuyanın cennete girmesine ölümden başka engel olmadığı müjdelenmiştir.',
    ),
    IslamicTopicResponse(
      keywords: ['ahiret', 'kabir azabı', 'sırat köprüsü', 'mizan', 'şefaat', 'kıyamet'],
      title: 'Ahiret İnancı, Kabir, Mizan ve Sırat',
      answer: '🌌 **Ahiret Hayatının Aşamaları:**\n\n'
          '• **Kabir (Berzah) Alemi:** Ölümden kıyamete kadar olan ara alemdir; Münker ve Nekir meleklerinin *"Rabbin kim, dinin ne, peygamberin kim?"* sorularıyla imtihan başlar.\n'
          '• **Ba\'s ve Haşir:** İsrâfil\'in (a.s.) ikinci defa Sûr\'a üflemesiyle bütün insanların diriltilip Mahşer meydanında toplanmasıdır.\n'
          '• **Mîzan:** Amel defterlerinin ve iyilik-kötülüklerin tartıldığı ilahi adalet terazisidir.\n'
          '• **Sırat:** Cehennemin üzerine kurulu, müminlerin iman ve amellerinin nuruna göre geçeceği köprüdür.',
    ),
    IslamicTopicResponse(
      keywords: ['regaip', 'miraç', 'berat', 'mevlid', 'üç aylar', 'kandil geceleri'],
      title: 'Üç Aylar ve Mübarek Kandil Geceleri',
      answer: '🕯️ **Mübarek Geceler ve Anlamları:**\n\n'
          '• **Regaip Gecesi:** Receb ayının ilk cuma gecesidir; rahmet ve mağfiret gecesidir.\n'
          '• **Miraç Gecesi:** Receb ayının 27. gecesidir; Peygamberimize (s.a.v.) **5 vakit namaz**, Bakara suresinin son iki ayeti (Âmenerrasûlü) ve şirk koşmayanların bağışlanacağı müjdeleri verilmiştir.\n'
          '• **Berat Gecesi:** Şaban ayının 15. gecesidir; günahlardan arınma ve af gecesidir.\n'
          '• **Kadir Gecesi:** Ramazan\'ın 27. gecesi olarak ihya edilir; bin aydan hayırlıdır.\n'
          '• **Mevlid Gecesi:** Rebiülevvel ayının 12. gecesi, Peygamberimizin (s.a.v.) dünyayı teşrif gecesidir.',
    ),
  ];

  // ── NON-RELIGIOUS DETECTION KEYWORDS ──────────────────────────────────────
  static const List<String> nonReligiousKeywords = [
    'futbol',
    'basketbol',
    'maç sonucu',
    'maçı kaçta',
    'lig puan durumu',
    'galatasaray',
    'fenerbahçe',
    'beşiktaş',
    'şampiyonlar ligi',
    'transfer',
    'iddaa',
    'yemek tarifi',
    'pasta tarifi',
    'kek nasıl yapılır',
    'makarna sosu',
    'film öner',
    'dizi öner',
    'sinema',
    'netflix',
    'youtube videosu',
    'şarkı sözü',
    'müzik albümü',
    'hava durumu kaç derece',
    'yağmur yağacak mı',
    'rüzgar hızı',
    'python kodu',
    'flutter kodu',
    'javascript',
    'html css',
    'yazılım yaz',
    'sql tablosu',
    'hata ayıkla',
    'dolar kaç tl',
    'euro ne kadar',
    'borsa istanbul',
    'altın tahmini',
    'araba fiyatı',
    'telefon tavsiyesi',
    'laptop önerisi',
    'hangi arabayı alayım',
    'siyaset',
    'seçim anketi',
    'parti',
    'cumhurbaşkanı',
    'milletvekili',
    'hükümet',
    'fıkra anlat',
    'espri yap',
    'komik söz söyle',
    'dedikodu',
    'matematik çöz',
    'türev',
    'integral',
    'fizik formülü',
    'kimya denklemi',
  ];

  static const String nonReligiousRejectionMessage =
      '🌙 **Ezanım İslami Rehber Bildirimi:**\n\n'
      'Ben sadece **İslam dini** (namaz, oruç, abdest, Kur\'an-ı Kerim, fıkıh, dualar, sünnet) ve **Ezanım uygulaması** hakkındaki sorulara cevap vermek için hazırlandım.\n\n'
      'Dini olmayan, gündelik veya dünyevi konulardaki sorulara cevap veremiyorum.\n\n'
      'İbadetleriniz, dini hükümler, Kur\'an mealleri veya uygulamadaki modüller (Zikirmatik, Kıble, İmsakiye, Kaza Takibi vb.) hakkında dilediğiniz soruyu sorabilirsiniz.';
}
