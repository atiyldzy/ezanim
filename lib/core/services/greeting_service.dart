import '../../features/religious_days/services/religious_days_service.dart';

class GreetingData {
  final String title;
  final String message;

  GreetingData(this.title, this.message);
}

class GreetingService {
  static const List<String> fridayMessagesEn = [
    "Blessed Friday. May Allah accept your prayers and deeds.",
    "May Allah enlighten our hearts and ease our tasks this blessed Friday.",
    "On this blessed day, may Allah grant the good desires of your heart.",
    "O Lord! Forgive us and have mercy on us. Blessed Friday.",
    "May our Friday, which cleanses our souls and brings peace to our hearts, be blessed.",
    "May the mercy, blessings, and forgiveness of Allah be upon you. Blessed Friday.",
    "May the blessings of Friday bring healing to your soul and peace to your family.",
    "Sending a prayer to all of you for health, happiness, and peace. Blessed Friday.",
    "O Allah! Make us among those You have forgiven in honor of this blessed Friday.",
    "My Lord! Expand our hearts and ease our affairs. Accept our prayers on this blessed Friday.",
    "May your prayers be accepted on this blessed Friday.",
    "In honor of Friday, I wish healing from Allah for all your hidden troubles. Blessed Friday.",
    "Hearts find peace only in the remembrance of Allah. Have a luminous and blessed Friday.",
    "O Allah, grant us good in this world and good in the Hereafter. Blessed Friday.",
    "Whoever does a good deed, Allah will give them tenfold. Blessed Friday.",
    "May your day be bright and your Friday blessed. May Allah give you everything according to your heart.",
    "May my Lord not separate us from the right path, good morals, and righteous deeds.",
    "On this beautiful Friday, may my Lord give us all health, peace, and abundant blessings.",
    "Friday is the holiday of believers. Blessed holiday.",
    "May your prayers rise to the skies and rain down upon you as mercy on this Friday."
  ];

  static const Map<String, String> specialDayMessagesEn = {
    'Mevlid Kandili': "Blessed Mawlid al-Nabi. May the intercession of our Prophet (PBUH) be upon you.",
    'Regaib Kandili': "Blessed Regaib. May your prayers be accepted.",
    'Miraç Kandili': "Blessed Miraj. May this night bring peace to our hearts.",
    'Berat Kandili': "Blessed Berat. May Allah forgive our sins this night.",
    'Kadir Gecesi': "Blessed Laylat al-Qadr, which is better than a thousand months.",
    'Ramazan Bayramı (1. Gün)': "Eid Mubarak! Wishing you a happy, peaceful, and blessed Eid al-Fitr.",
    'Ramazan Bayramı (2. Gün)': "Eid Mubarak! Wishing you a joyous Eid al-Fitr.",
    'Ramazan Bayramı (3. Gün)': "Eid Mubarak! Wishing you a joyous Eid al-Fitr.",
    'Kurban Bayramı (1. Gün)': "Eid Mubarak! May your sacrifices and prayers be accepted on this Eid al-Adha.",
    'Kurban Bayramı (2. Gün)': "Eid Mubarak! Wishing you a peaceful Eid al-Adha.",
    'Kurban Bayramı (3. Gün)': "Eid Mubarak! Wishing you a peaceful Eid al-Adha.",
    'Kurban Bayramı (4. Gün)': "Eid Mubarak! Wishing you a peaceful Eid al-Adha.",
    'Aşure Günü': "Blessed Ashura. May Allah accept your fasts and worship.",
    'Hicri Yılbaşı': "Happy Islamic New Year. May Allah grant peace and blessings to the entire Islamic world.",
    'Üç Ayların Başlangıcı': "May the blessed three months bring peace, health, and abundant blessings to your life.",
  };

  // Friday messages in Turkish
  static const List<String> fridayMessages = [
    "Cuma gününüz mübarek olsun. Rabbim dualarınızı kabul, amellerinizi makbul eylesin.",
    "Rabbim, bu mübarek Cuma gününde kalbimizi nurlandır, işlerimizi kolaylaştır. Hayırlı Cumalar.",
    "Duaların geri çevrilmeyeceği bu mübarek günde, Rabbim kalbinizden geçenleri hakkınızda hayırlı eylesin.",
    "Ey Rabbimiz! Bizi bağışla, bize merhamet et. Cumanız mübarek olsun.",
    "Gönüllerin pasını silen, kalplere huzur veren cuma günümüz mübarek olsun.",
    "Allah'ın rahmeti, bereketi ve mağfireti üzerinize olsun. Hayırlı Nurlu Cumalar.",
    "Cuma gününün bereketi, ruhunuza şifa, ailenize huzur getirsin. Cumamız mübarek olsun.",
    "Bir dua gönderiyorum hepinize; sağlık, mutluluk, huzur olsun diye. Hayırlı Cumalar.",
    "Allah'ım! Bizi bu mübarek cuma gününün hürmetine affettiklerinden eyle. Hayırlı Cumalar.",
    "Rabbim! Gönlümüzü genişlet, işimizi kolaylaştır. Mübarek cuma gününde dualarımızı kabul eyle.",
    "Güneşin pembeliğiyle doğan, saflığıyla süzülen bu mübarek cuma gününde dualarınız kabul olsun.",
    "Cuma günü hürmetine, gizli kalmış tüm dertlerinize Allah'tan şifa dilerim. Hayırlı Cumalar.",
    "Kalpler ancak Allah'ı anmakla huzur bulur. Cumamız nurlu ve bereketli olsun.",
    "Allah'ım, bize dünyada da iyilik ver, ahirette de iyilik ver. Hayırlı Cumalar.",
    "Kim bir iyilik yaparsa Allah ona on katını verir. Cumamız mübarek, amellerimiz salih olsun.",
    "Gününüz nurlu, cumanız mübarek olsun. Allah her şeyi gönlünüze göre versin.",
    "Rabbim bizi, doğru yoldan, güzel ahlaktan ve salih amellerden ayırmasın. Hayırlı Cumalar.",
    "Bu güzel Cuma gününde, Rabbim hepimize sağlık, huzur ve bol bereket versin.",
    "Cuma, müminlerin bayramıdır. Bayramımız mübarek olsun.",
    "Dualarınızın göklere yükselip, rahmet olarak üzerinize yağdığı bir cuma olsun."
  ];

  // Specific Kandil/Bayram Messages
  static const Map<String, String> specialDayMessages = {
    'Mevlid Kandili': "Mevlid Kandiliniz mübarek olsun. Peygamber Efendimiz (S.A.V)'in şefaati üzerinize olsun.",
    'Regaib Kandili': "Üç ayların müjdecisi Regaib Kandiliniz mübarek olsun. Dualarınız kabul, amelleriniz makbul olsun.",
    'Miraç Kandili': "Miraç Kandiliniz mübarek olsun. Bu mübarek gece kalplerimize huzur, evlerimize bereket getirsin.",
    'Berat Kandili': "Berat Kandiliniz mübarek olsun. Rabbim bu gecede günahlarımızı affeylesin, bizleri temize çıkarsın.",
    'Kadir Gecesi': "Bin aydan daha hayırlı olan Kadir Geceniz mübarek olsun. Dualarınız kabul, ibadetleriniz makbul olsun.",
    'Ramazan Başlangıcı': "Mübarek Ramazan ayı kutlu ve bereketli olsun. Tuttuğumuz oruçlar makbul olsun.",
    'Ramazan Bayramı Arifesi': "Ramazan Bayramı Arifemiz mübarek olsun. Dualarınızın kabul olduğu bir arife dileriz.",
    'Ramazan Bayramı (1. Gün)': "Ramazan Bayramınız mübarek olsun! Sevdiklerinizle mutlu, huzurlu ve bereketli bir bayram geçirmeniz dileğiyle.",
    'Ramazan Bayramı (2. Gün)': "Ramazan Bayramınız kutlu olsun! Nice huzurlu ve neşeli bayramlara.",
    'Ramazan Bayramı (3. Gün)': "Ramazan Bayramınız mübarek olsun! Sağlık ve esenlik dolu günler dileriz.",
    'Kurban Bayramı Arifesi': "Kurban Bayramı Arifemiz mübarek olsun. Dualarınız ve tevbeleriniz kabul olsun.",
    'Kurban Bayramı (1. Gün)': "Kurban Bayramınız mübarek olsun! Kestiğiniz kurbanlar kabul, dualarınız makbul olsun.",
    'Kurban Bayramı (2. Gün)': "Kurban Bayramınız mübarek olsun! Sevdiklerinizle birlikte huzur dolu bir bayram dileriz.",
    'Kurban Bayramı (3. Gün)': "Kurban Bayramınız kutlu olsun! Hanenize bereket ve afiyet dileriz.",
    'Kurban Bayramı (4. Gün)': "Kurban Bayramınız mübarek olsun!",
    'Aşure Günü': "Aşure gününüz mübarek olsun. Rabbim tutulan oruçları, yapılan ibadetleri ve ikramları kabul eylesin.",
    'Hicri Yılbaşı': "Yeni Hicri Yılınız mübarek olsun. Rabbim tüm İslam alemine huzur, barış ve selamet ihsan eylesin.",
    'Üç Ayların Başlangıcı': "Mübarek Üç Aylarımız hayırlara vesile olsun. Rabbim feyiz ve bereketinden istifade etmeyi nasip eylesin.",
  };

  static GreetingData? getDailyGreeting(String lang) {
    final now = DateTime.now();

    // 1. Check for official special religious day (EXACT Diyanet calendar match)
    final todaySpecialDay = ReligiousDaysService.getTodayReligiousDay();
    if (todaySpecialDay != null) {
      final title = todaySpecialDay.title;
      final msg = lang == 'en'
          ? (specialDayMessagesEn[title] ?? "May this blessed day bring peace and happiness.")
          : (specialDayMessages[title] ?? todaySpecialDay.description);
      return GreetingData(title, msg);
    }

    // 2. Check for Friday
    if (now.weekday == DateTime.friday) {
      final index = (now.year * 10000 + now.month * 100 + now.day) % fridayMessages.length;
      final title = lang == 'en' ? "Blessed Friday" : "Hayırlı Cumalar";
      final msg = lang == 'en' ? fridayMessagesEn[index] : fridayMessages[index];
      return GreetingData(title, msg);
    }

    return null;
  }
}
