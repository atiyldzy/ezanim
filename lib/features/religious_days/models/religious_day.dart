class ReligiousDay {
  final String title;
  final DateTime miladiDate;
  final String hijriDate;
  final String description;
  final String category; // 'kandil', 'bayram', 'mubarek_gun', 'ozel'

  ReligiousDay({
    required this.title,
    required this.miladiDate,
    required this.hijriDate,
    this.description = '',
    this.category = 'kandil',
  });

  int get remainingDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(miladiDate.year, miladiDate.month, miladiDate.day);
    return target.difference(today).inDays;
  }

  bool get isToday {
    final now = DateTime.now();
    return miladiDate.year == now.year &&
        miladiDate.month == now.month &&
        miladiDate.day == now.day;
  }

  bool get isPassed {
    return remainingDays < 0;
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'miladiDate': miladiDate.toIso8601String(),
        'hijriDate': hijriDate,
        'description': description,
        'category': category,
      };

  factory ReligiousDay.fromJson(Map<String, dynamic> json) {
    return ReligiousDay(
      title: json['title'] as String,
      miladiDate: DateTime.parse(json['miladiDate'] as String),
      hijriDate: json['hijriDate'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'kandil',
    );
  }
}

/// 100% Diyanet İşleri Başkanlığı Resmi Dini Günler ve Geceler Takvimi (2024 - 2030)
final List<ReligiousDay> officialDiyanetReligiousDays = [
  // ── 2024 (1445 - 1446 Hicri) ──────────────────────────────────────────────
  ReligiousDay(
    title: 'Regaib Kandili',
    miladiDate: DateTime(2024, 1, 11),
    hijriDate: '1 Recep 1445',
    description: 'Üç ayların başlangıcı ve rahmet gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Üç Ayların Başlangıcı',
    miladiDate: DateTime(2024, 1, 12),
    hijriDate: '2 Recep 1445',
    description: 'Recep, Şaban ve Ramazan aylarının başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Miraç Kandili',
    miladiDate: DateTime(2024, 2, 6),
    hijriDate: '26 Recep 1445',
    description: 'Peygamber Efendimiz (S.A.V)\'in göğe yükselişi ve 5 vakit namazın farz kılınışı.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Berat Kandili',
    miladiDate: DateTime(2024, 2, 24),
    hijriDate: '14 Şaban 1445',
    description: 'Günahların affedildiği kurtuluş ve mağfiret gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Başlangıcı',
    miladiDate: DateTime(2024, 3, 11),
    hijriDate: '1 Ramazan 1445',
    description: 'On bir ayın sultanı Ramazan-ı Şerif\'in ilk günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Kadir Gecesi',
    miladiDate: DateTime(2024, 4, 5),
    hijriDate: '26 Ramazan 1445',
    description: 'Bin aydan daha hayırlı olan, Kur\'an-ı Kerim\'in indirildiği gece.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı Arifesi',
    miladiDate: DateTime(2024, 4, 9),
    hijriDate: '30 Ramazan 1445',
    description: 'Ramazan Bayramı arife günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (1. Gün)',
    miladiDate: DateTime(2024, 4, 10),
    hijriDate: '1 Şevval 1445',
    description: 'Ramazan Bayramı\'nın ilk günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (1. Gün)',
    miladiDate: DateTime(2024, 6, 16),
    hijriDate: '10 Zilhicce 1445',
    description: 'Kurban Bayramı\'nın ilk günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Hicri Yılbaşı',
    miladiDate: DateTime(2024, 7, 7),
    hijriDate: '1 Muharrem 1446',
    description: 'Yeni Hicri yılın (1446) başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Aşure Günü',
    miladiDate: DateTime(2024, 7, 16),
    hijriDate: '10 Muharrem 1446',
    description: 'Peygamberlerin kurtuluş ve şükür günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Mevlid Kandili',
    miladiDate: DateTime(2024, 9, 14),
    hijriDate: '11 Rebiülevvel 1446',
    description: 'Peygamber Efendimiz Hazreti Muhammed (S.A.V)\'in dünyayı teşrifi.',
    category: 'kandil',
  ),

  // ── 2025 (1446 - 1447 Hicri) ──────────────────────────────────────────────
  ReligiousDay(
    title: 'Üç Ayların Başlangıcı',
    miladiDate: DateTime(2025, 1, 1),
    hijriDate: '1 Recep 1446',
    description: 'Mübarek Üç Ayların manevi ikliminin başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Regaib Kandili',
    miladiDate: DateTime(2025, 1, 2),
    hijriDate: '2 Recep 1446',
    description: 'Mübarek Üç Ayların ilk Cuma gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Miraç Kandili',
    miladiDate: DateTime(2025, 1, 26),
    hijriDate: '26 Recep 1446',
    description: 'Peygamber Efendimiz (S.A.V)\'in semaya yükseldiği kutlu gece.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Berat Kandili',
    miladiDate: DateTime(2025, 2, 13),
    hijriDate: '14 Şaban 1446',
    description: 'Günahların affedildiği kurtuluş ve berat gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Başlangıcı',
    miladiDate: DateTime(2025, 3, 1),
    hijriDate: '1 Ramazan 1446',
    description: 'On bir ayın sultanı Ramazan-ı Şerif\'in ilk oruç günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Kadir Gecesi',
    miladiDate: DateTime(2025, 3, 26),
    hijriDate: '26 Ramazan 1446',
    description: 'Bin aydan daha hayırlı Kadir Gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı Arifesi',
    miladiDate: DateTime(2025, 3, 29),
    hijriDate: '29 Ramazan 1446',
    description: 'Ramazan Bayramı arife günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (1. Gün)',
    miladiDate: DateTime(2025, 3, 30),
    hijriDate: '1 Şevval 1446',
    description: 'Ramazan Bayramı\'nın ilk günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (2. Gün)',
    miladiDate: DateTime(2025, 3, 31),
    hijriDate: '2 Şevval 1446',
    description: 'Ramazan Bayramı\'nın ikinci günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (3. Gün)',
    miladiDate: DateTime(2025, 4, 1),
    hijriDate: '3 Şevval 1446',
    description: 'Ramazan Bayramı\'nın üçüncü günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı Arifesi',
    miladiDate: DateTime(2025, 6, 5),
    hijriDate: '9 Zilhicce 1446',
    description: 'Kurban Bayramı arife günü ve Arefe duaları.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (1. Gün)',
    miladiDate: DateTime(2025, 6, 6),
    hijriDate: '10 Zilhicce 1446',
    description: 'Kurban Bayramı\'nın ilk günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (2. Gün)',
    miladiDate: DateTime(2025, 6, 7),
    hijriDate: '11 Zilhicce 1446',
    description: 'Kurban Bayramı\'nın ikinci günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (3. Gün)',
    miladiDate: DateTime(2025, 6, 8),
    hijriDate: '12 Zilhicce 1446',
    description: 'Kurban Bayramı\'nın üçüncü günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (4. Gün)',
    miladiDate: DateTime(2025, 6, 9),
    hijriDate: '13 Zilhicce 1446',
    description: 'Kurban Bayramı\'nın dördüncü günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Hicri Yılbaşı',
    miladiDate: DateTime(2025, 6, 26),
    hijriDate: '1 Muharrem 1447',
    description: 'Hicri 1447 yılının ilk günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Aşure Günü',
    miladiDate: DateTime(2025, 7, 5),
    hijriDate: '10 Muharrem 1447',
    description: 'Muharrem ayının 10. günü, Aşure günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Mevlid Kandili',
    miladiDate: DateTime(2025, 9, 3),
    hijriDate: '11 Rebiülevvel 1447',
    description: 'Peygamber Efendimiz (S.A.V)\'in dünyayı teşrif ettiği gece.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Üç Ayların Başlangıcı',
    miladiDate: DateTime(2025, 12, 21),
    hijriDate: '1 Recep 1447',
    description: '1447 Hicri yılı Üç Ayların başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Regaib Kandili',
    miladiDate: DateTime(2025, 12, 25),
    hijriDate: '5 Recep 1447',
    description: '1447 Hicri yılı Regaib Kandili.',
    category: 'kandil',
  ),

  // ── 2026 (1447 - 1448 Hicri) ──────────────────────────────────────────────
  ReligiousDay(
    title: 'Miraç Kandili',
    miladiDate: DateTime(2026, 1, 15),
    hijriDate: '26 Recep 1447',
    description: 'Peygamber Efendimiz (S.A.V)\'in semaya yükselişi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Berat Kandili',
    miladiDate: DateTime(2026, 2, 2),
    hijriDate: '14 Şaban 1447',
    description: 'Günahların bağışlandığı mağfiret gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Başlangıcı',
    miladiDate: DateTime(2026, 2, 18),
    hijriDate: '1 Ramazan 1447',
    description: 'Mübarek Ramazan ayının ilk oruç günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Kadir Gecesi',
    miladiDate: DateTime(2026, 3, 15),
    hijriDate: '26 Ramazan 1447',
    description: 'Kur\'an-ı Kerim\'in indirildiği bin aydan hayırlı gece.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı Arifesi',
    miladiDate: DateTime(2026, 3, 19),
    hijriDate: '29 Ramazan 1447',
    description: 'Ramazan Bayramı arife günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (1. Gün)',
    miladiDate: DateTime(2026, 3, 20),
    hijriDate: '1 Şevval 1447',
    description: 'Ramazan Bayramı\'nın 1. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (2. Gün)',
    miladiDate: DateTime(2026, 3, 21),
    hijriDate: '2 Şevval 1447',
    description: 'Ramazan Bayramı\'nın 2. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (3. Gün)',
    miladiDate: DateTime(2026, 3, 22),
    hijriDate: '3 Şevval 1447',
    description: 'Ramazan Bayramı\'nın 3. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı Arifesi',
    miladiDate: DateTime(2026, 5, 26),
    hijriDate: '9 Zilhicce 1447',
    description: 'Kurban Bayramı arife günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (1. Gün)',
    miladiDate: DateTime(2026, 5, 27),
    hijriDate: '10 Zilhicce 1447',
    description: 'Kurban Bayramı\'nın 1. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (2. Gün)',
    miladiDate: DateTime(2026, 5, 28),
    hijriDate: '11 Zilhicce 1447',
    description: 'Kurban Bayramı\'nın 2. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (3. Gün)',
    miladiDate: DateTime(2026, 5, 29),
    hijriDate: '12 Zilhicce 1447',
    description: 'Kurban Bayramı\'nın 3. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (4. Gün)',
    miladiDate: DateTime(2026, 5, 30),
    hijriDate: '13 Zilhicce 1447',
    description: 'Kurban Bayramı\'nın 4. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Hicri Yılbaşı',
    miladiDate: DateTime(2026, 6, 16),
    hijriDate: '1 Muharrem 1448',
    description: 'Yeni Hicri 1448 yılının başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Aşure Günü',
    miladiDate: DateTime(2026, 6, 25),
    hijriDate: '10 Muharrem 1448',
    description: 'Peygamberlerin kurtuluş ve ibadet günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Mevlid Kandili',
    miladiDate: DateTime(2026, 8, 24),
    hijriDate: '11 Rebiülevvel 1448',
    description: 'Alemlere rahmet Peygamber Efendimiz (S.A.V)\'in dünyayı şereflendirdiği gece.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Üç Ayların Başlangıcı',
    miladiDate: DateTime(2026, 12, 10),
    hijriDate: '1 Recep 1448',
    description: '1448 Hicri yılı Üç Ayların manevi başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Regaib Kandili',
    miladiDate: DateTime(2026, 12, 17),
    hijriDate: '8 Recep 1448',
    description: '1448 Hicri yılı Regaib Kandili gecesi.',
    category: 'kandil',
  ),

  // ── 2027 (1448 - 1449 Hicri) ──────────────────────────────────────────────
  ReligiousDay(
    title: 'Miraç Kandili',
    miladiDate: DateTime(2027, 1, 4),
    hijriDate: '26 Recep 1448',
    description: 'Peygamber Efendimiz (S.A.V)\'in kutlu miracı.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Berat Kandili',
    miladiDate: DateTime(2027, 1, 22),
    hijriDate: '14 Şaban 1448',
    description: 'Kurtuluş ve bağışlanma gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Başlangıcı',
    miladiDate: DateTime(2027, 2, 8),
    hijriDate: '1 Ramazan 1448',
    description: 'Ramazan-ı Şerif\'in ilk oruç günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Kadir Gecesi',
    miladiDate: DateTime(2027, 3, 5),
    hijriDate: '26 Ramazan 1448',
    description: 'Bin aydan daha faziletli Kadir Gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı Arifesi',
    miladiDate: DateTime(2027, 3, 8),
    hijriDate: '29 Ramazan 1448',
    description: 'Ramazan Bayramı arife günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (1. Gün)',
    miladiDate: DateTime(2027, 3, 9),
    hijriDate: '1 Şevval 1448',
    description: 'Ramazan Bayramı\'nın 1. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (1. Gün)',
    miladiDate: DateTime(2027, 5, 16),
    hijriDate: '10 Zilhicce 1448',
    description: 'Kurban Bayramı\'nın 1. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Hicri Yılbaşı',
    miladiDate: DateTime(2027, 6, 6),
    hijriDate: '1 Muharrem 1449',
    description: 'Yeni Hicri 1449 yılının ilk günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Aşure Günü',
    miladiDate: DateTime(2027, 6, 15),
    hijriDate: '10 Muharrem 1449',
    description: 'Muharrem ayı Aşure günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Mevlid Kandili',
    miladiDate: DateTime(2027, 8, 14),
    hijriDate: '11 Rebiülevvel 1449',
    description: 'Peygamberimiz (S.A.V)\'in doğum günü.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Üç Ayların Başlangıcı',
    miladiDate: DateTime(2027, 11, 30),
    hijriDate: '1 Recep 1449',
    description: 'Üç Ayların başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Regaib Kandili',
    miladiDate: DateTime(2027, 12, 2),
    hijriDate: '3 Recep 1449',
    description: '1449 Hicri yılı Regaib Kandili.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Miraç Kandili',
    miladiDate: DateTime(2027, 12, 25),
    hijriDate: '26 Recep 1449',
    description: '1449 Hicri yılı Miraç Kandili.',
    category: 'kandil',
  ),

  // ── 2028 (1449 - 1450 Hicri) ──────────────────────────────────────────────
  ReligiousDay(
    title: 'Berat Kandili',
    miladiDate: DateTime(2028, 1, 11),
    hijriDate: '14 Şaban 1449',
    description: 'Berat Gecesi ve affedilme müjdesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Başlangıcı',
    miladiDate: DateTime(2028, 1, 28),
    hijriDate: '1 Ramazan 1449',
    description: 'Ramazan ayının ilk günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Kadir Gecesi',
    miladiDate: DateTime(2028, 2, 23),
    hijriDate: '26 Ramazan 1449',
    description: 'Bin aydan daha hayırlı Kadir Gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (1. Gün)',
    miladiDate: DateTime(2028, 2, 27),
    hijriDate: '1 Şevval 1449',
    description: 'Ramazan Bayramı\'nın 1. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (1. Gün)',
    miladiDate: DateTime(2028, 5, 5),
    hijriDate: '10 Zilhicce 1449',
    description: 'Kurban Bayramı\'nın 1. günü.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Hicri Yılbaşı',
    miladiDate: DateTime(2028, 5, 25),
    hijriDate: '1 Muharrem 1450',
    description: 'Yeni Hicri 1450 yılı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Aşure Günü',
    miladiDate: DateTime(2028, 6, 3),
    hijriDate: '10 Muharrem 1450',
    description: 'Aşure Günü.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Mevlid Kandili',
    miladiDate: DateTime(2028, 8, 3),
    hijriDate: '11 Rebiülevvel 1450',
    description: 'Mevlid Kandili gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Üç Ayların Başlangıcı',
    miladiDate: DateTime(2028, 11, 18),
    hijriDate: '1 Recep 1450',
    description: 'Üç Ayların başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Regaib Kandili',
    miladiDate: DateTime(2028, 11, 23),
    hijriDate: '6 Recep 1450',
    description: 'Regaib Kandili.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Miraç Kandili',
    miladiDate: DateTime(2028, 12, 14),
    hijriDate: '27 Recep 1450',
    description: 'Miraç Kandili.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Berat Kandili',
    miladiDate: DateTime(2028, 12, 31),
    hijriDate: '14 Şaban 1450',
    description: 'Berat Kandili.',
    category: 'kandil',
  ),

  // ── 2029 - 2030 (1450 - 1452 Hicri) ─────────────────────────────────────────
  ReligiousDay(
    title: 'Ramazan Başlangıcı',
    miladiDate: DateTime(2029, 1, 16),
    hijriDate: '1 Ramazan 1450',
    description: 'Ramazan-ı Şerif başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Kadir Gecesi',
    miladiDate: DateTime(2029, 2, 10),
    hijriDate: '26 Ramazan 1450',
    description: 'Kadir Gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (1. Gün)',
    miladiDate: DateTime(2029, 2, 14),
    hijriDate: '1 Şevval 1450',
    description: 'Ramazan Bayramı 1. Gün.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (1. Gün)',
    miladiDate: DateTime(2029, 4, 23),
    hijriDate: '10 Zilhicce 1450',
    description: 'Kurban Bayramı 1. Gün.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Mevlid Kandili',
    miladiDate: DateTime(2029, 7, 23),
    hijriDate: '11 Rebiülevvel 1451',
    description: 'Mevlid Kandili.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Regaib Kandili',
    miladiDate: DateTime(2029, 11, 12),
    hijriDate: '6 Recep 1451',
    description: 'Regaib Kandili.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Miraç Kandili',
    miladiDate: DateTime(2029, 12, 3),
    hijriDate: '27 Recep 1451',
    description: 'Miraç Kandili.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Başlangıcı',
    miladiDate: DateTime(2030, 1, 5),
    hijriDate: '1 Ramazan 1451',
    description: 'Ramazan-ı Şerif başlangıcı.',
    category: 'mubarek_gun',
  ),
  ReligiousDay(
    title: 'Kadir Gecesi',
    miladiDate: DateTime(2030, 1, 30),
    hijriDate: '26 Ramazan 1451',
    description: 'Kadir Gecesi.',
    category: 'kandil',
  ),
  ReligiousDay(
    title: 'Ramazan Bayramı (1. Gün)',
    miladiDate: DateTime(2030, 2, 4),
    hijriDate: '1 Şevval 1451',
    description: 'Ramazan Bayramı 1. Gün.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Kurban Bayramı (1. Gün)',
    miladiDate: DateTime(2030, 4, 13),
    hijriDate: '10 Zilhicce 1451',
    description: 'Kurban Bayramı 1. Gün.',
    category: 'bayram',
  ),
  ReligiousDay(
    title: 'Mevlid Kandili',
    miladiDate: DateTime(2030, 7, 13),
    hijriDate: '11 Rebiülevvel 1452',
    description: 'Mevlid Kandili.',
    category: 'kandil',
  ),
];

// Backwards compatibility alias
final List<ReligiousDay> religiousDays2026_2027 = officialDiyanetReligiousDays;
