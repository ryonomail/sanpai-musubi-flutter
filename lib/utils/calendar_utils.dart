// 六曜・二十四節気の計算ユーティリティ

enum Rokuyo {
  sensho("先勝", "午前中が吉。早めの参拝がおすすめ"),
  tomobiki("友引", "友を引く日。縁結びや人間関係の願いに向いています"),
  senbu("先負", "午後が吉。ゆっくりとしたお参りを"),
  butsumetsu("仏滅", "万事凶とされる日。心静かにお参りを"),
  taian("大安", "最も縁起の良い日。参拝に最適です"),
  shakku("赤口", "正午のみ吉。午前・午後は凶とされます");

  final String label;
  final String description;
  const Rokuyo(this.label, this.description);
}

enum Season { spring, summer, autumn, winter }

class SekkiInfo {
  final String name;
  final String emoji;
  final Season season;
  final String description;

  const SekkiInfo({
    required this.name,
    required this.emoji,
    required this.season,
    required this.description,
  });
}

class CalendarUtils {
  // 二十四節気リスト（月・日・節気情報）
  static const List<Map<String, dynamic>> sekkiList = [
    {'month': 1, 'day': 6,  'name': '小寒', 'emoji': '🥶', 'season': Season.winter, 'desc': '寒さが厳しくなり始める頃'},
    {'month': 1, 'day': 20, 'name': '大寒', 'emoji': '🌬', 'season': Season.winter, 'desc': '一年で最も寒い頃'},
    {'month': 2, 'day': 4,  'name': '立春', 'emoji': '🌸', 'season': Season.spring, 'desc': '春の始まり。梅の花が咲き始める頃'},
    {'month': 2, 'day': 19, 'name': '雨水', 'emoji': '🌧', 'season': Season.spring, 'desc': '雪が雨に変わり、氷が溶け始める頃'},
    {'month': 3, 'day': 6,  'name': '啓蟄', 'emoji': '🐛', 'season': Season.spring, 'desc': '冬ごもりの虫が地上に出てくる頃'},
    {'month': 3, 'day': 21, 'name': '春分', 'emoji': '🌼', 'season': Season.spring, 'desc': '昼と夜の長さが等しくなる日'},
    {'month': 4, 'day': 5,  'name': '清明', 'emoji': '🌿', 'season': Season.spring, 'desc': '万物が清らかで生き生きとする頃'},
    {'month': 4, 'day': 20, 'name': '穀雨', 'emoji': '🌱', 'season': Season.spring, 'desc': '穀物を育てる雨が降る頃'},
    {'month': 5, 'day': 6,  'name': '立夏', 'emoji': '🍃', 'season': Season.summer, 'desc': '夏の始まり。新緑が眩しい頃'},
    {'month': 5, 'day': 21, 'name': '小満', 'emoji': '☀️', 'season': Season.summer, 'desc': '万物が成長し、満ちてくる頃'},
    {'month': 6, 'day': 6,  'name': '芒種', 'emoji': '🌾', 'season': Season.summer, 'desc': '稲などの種をまく頃'},
    {'month': 6, 'day': 21, 'name': '夏至', 'emoji': '🌞', 'season': Season.summer, 'desc': '一年で最も昼が長い日'},
    {'month': 7, 'day': 7,  'name': '小暑', 'emoji': '🌻', 'season': Season.summer, 'desc': '梅雨が明け、暑さが本格的になる頃'},
    {'month': 7, 'day': 23, 'name': '大暑', 'emoji': '🔥', 'season': Season.summer, 'desc': '一年で最も暑い頃'},
    {'month': 8, 'day': 7,  'name': '立秋', 'emoji': '🍂', 'season': Season.autumn, 'desc': '秋の始まり。朝夕に涼しさを感じる頃'},
    {'month': 8, 'day': 23, 'name': '処暑', 'emoji': '🌤', 'season': Season.autumn, 'desc': '暑さが和らぎ始める頃'},
    {'month': 9, 'day': 8,  'name': '白露', 'emoji': '💧', 'season': Season.autumn, 'desc': '草の葉に白露が宿る頃'},
    {'month': 9, 'day': 23, 'name': '秋分', 'emoji': '🍁', 'season': Season.autumn, 'desc': '昼と夜の長さが等しくなる日'},
    {'month': 10, 'day': 8, 'name': '寒露', 'emoji': '🍂', 'season': Season.autumn, 'desc': '冷たい露が草木に宿る頃'},
    {'month': 10, 'day': 23,'name': '霜降', 'emoji': '🌫', 'season': Season.autumn, 'desc': '霜が降り始める頃'},
    {'month': 11, 'day': 7, 'name': '立冬', 'emoji': '❄️', 'season': Season.winter, 'desc': '冬の始まり。冷え込みが厳しくなる頃'},
    {'month': 11, 'day': 22,'name': '小雪', 'emoji': '🌨', 'season': Season.winter, 'desc': '雪が降り始める頃'},
    {'month': 12, 'day': 7, 'name': '大雪', 'emoji': '❄️', 'season': Season.winter, 'desc': '雪が本格的に降る頃'},
    {'month': 12, 'day': 22,'name': '冬至', 'emoji': '🌙', 'season': Season.winter, 'desc': '一年で最も夜が長い日'},
  ];

  // 今日の二十四節気を取得
  static SekkiInfo getCurrentSekki(DateTime date) {
    final month = date.month;
    final day = date.day;
    final current = month * 100 + day;

    Map<String, dynamic> currentEntry = sekkiList.last;
    for (final entry in sekkiList) {
      final entryVal = (entry['month'] as int) * 100 + (entry['day'] as int);
      if (entryVal <= current) {
        currentEntry = entry;
      }
    }

    return SekkiInfo(
      name: currentEntry['name'] as String,
      emoji: currentEntry['emoji'] as String,
      season: currentEntry['season'] as Season,
      description: currentEntry['desc'] as String,
    );
  }

  // 旧暦の月・日を簡易計算（天保暦近似）
  static Map<String, int> toLunarMonthDay(DateTime date) {
    final base = DateTime(1900, 1, 31);
    final diffDays = date.difference(base).inDays;
    const lunarMonth = 29.53059;
    final totalMonths = diffDays / lunarMonth;
    final monthIndex = totalMonths.floor();
    final dayInMonth = ((totalMonths - monthIndex) * lunarMonth).floor() + 1;
    final lunarMonthNum = ((monthIndex % 12) + 12) % 12 + 1;
    return {'month': lunarMonthNum, 'day': dayInMonth};
  }

  // 六曜の計算
  static Rokuyo getRokuyo(DateTime date) {
    final lunar = toLunarMonthDay(date);
    final index = (lunar['month']! + lunar['day']!) % 6;
    return Rokuyo.values[index];
  }

  // 六曜の色
  static int getRokuyoColorValue(Rokuyo rokuyo) {
    switch (rokuyo) {
      case Rokuyo.taian:    return 0xFFC0392B;
      case Rokuyo.shakku:   return 0xFFE74C3C;
      case Rokuyo.sensho:   return 0xFF2980B9;
      case Rokuyo.tomobiki: return 0xFF27AE60;
      case Rokuyo.senbu:    return 0xFF8E44AD;
      case Rokuyo.butsumetsu: return 0xFF7F8C8D;
    }
  }

  // 今日の参拝提案
  static String getDailySuggestion(Rokuyo rokuyo, SekkiInfo sekki) {
    if (rokuyo == Rokuyo.taian) return '今日は大安。どんな願い事も叶いやすい吉日です';
    if (rokuyo == Rokuyo.tomobiki) return '友引の日は縁結びや人間関係の願いが向いています';
    switch (sekki.season) {
      case Season.spring: return '芽吹きの季節。新しいことへの挑戦や仕事運アップに';
      case Season.summer: return 'エネルギー旺盛な夏。健康や仕事の飛躍を願うのに最適';
      case Season.autumn: return '実りの秋。金運や学業の成就を願う参拝がおすすめ';
      case Season.winter: return '静かな冬。家族の健康や厄除けのお参りに向いています';
    }
  }

  // 和暦フォーマット
  static String toJapaneseEra(DateTime date) {
    final year = date.year;
    if (year >= 2019 && (year > 2019 || date.month >= 5)) {
      return '令和${year - 2018}年';
    } else if (year >= 1989) {
      return '平成${year - 1988}年';
    }
    return '$year年';
  }

  // 曜日
  static String getWeekday(DateTime date) {
    const weekdays = ['日', '月', '火', '水', '木', '金', '土'];
    return weekdays[date.weekday % 7];
  }
}
