/// Seed data copied from the original December 2026 HTML tracker
/// (متابِع التغذية الاقتصادي). All text is stored in Arabic and English.

import '../models.dart';

/// One alternative for a meal.
class MealOption {
  const MealOption({required this.name, required this.macros});
  final Map<String, String> name;
  final Map<String, String> macros;

  String text(String lang) => name[lang] ?? name['ar']!;
  String macroText(String lang) => macros[lang] ?? macros['ar']!;
}

/// One of the four daily meals.
class MealTemplate {
  const MealTemplate({
    required this.id,
    required this.title,
    required this.time,
    required this.options,
  });

  final String id;
  final Map<String, String> title;
  final Map<String, String> time;
  final List<MealOption> options;

  String titleText(String lang) => title[lang] ?? title['ar']!;
  String timeText(String lang) => time[lang] ?? time['ar']!;
}

const List<MealTemplate> mealTemplates = [
  MealTemplate(
    id: 'preworkout',
    title: {
      'ar': '1️⃣ بداية اليوم / قبل التمرين',
      'en': '1️⃣ Start of the day / pre-workout',
    },
    time: {
      'ar': 'صباحاً أو قبل النشاط بـ 45 دقيقة',
      'en': 'Morning, or 45 minutes before activity',
    },
    options: [
      MealOption(
        name: {
          'ar': 'ثمرة موز متوسطة + كوب قهوة أو شاي بدون سكر',
          'en': 'A medium banana + a cup of coffee or tea with no sugar',
        },
        macros: {
          'ar': 'كارب سريع طبيعي (~25 جم) لطاقة التمرين',
          'en': 'Fast natural carbs (~25 g) for workout energy',
        },
      ),
      MealOption(
        name: {
          'ar': '2 ثمرة يوسفي أو برتقالة + كوب شاي أخضر/قهوة',
          'en': '2 mandarins or an orange + a cup of green tea / coffee',
        },
        macros: {
          'ar': 'كارب طبيعي + فيتامين C ومنعش اقتصادي',
          'en': 'Natural carbs + vitamin C, refreshing and cheap',
        },
      ),
      MealOption(
        name: {
          'ar': '3 تمرات + كوب ماء أو قهوة سادة',
          'en': '3 dates + a cup of water or plain coffee',
        },
        macros: {
          'ar': 'طاقة سريعة وممتازة قبل المجهود البدني',
          'en': 'Quick energy, excellent before physical effort',
        },
      ),
    ],
  ),
  MealTemplate(
    id: 'breakfast',
    title: {
      'ar': '2️⃣ وجبة الفطور (مشبعة واقتصادية)',
      'en': '2️⃣ Breakfast (filling and budget-friendly)',
    },
    time: {
      'ar': 'بعد التمرين أو صباحاً',
      'en': 'After the workout, or in the morning',
    },
    options: [
      MealOption(
        name: {
          'ar':
              '2-3 بيضات (مسلوقة أو مقلية بنقطة سمن بلدي) + 5 ملاعق فول بالليمون + سلطة + نصف رغيف بلدي',
          'en':
              '2–3 eggs (boiled or fried in a drop of baladi ghee) + 5 spoons of foul with lemon + salad + half a baladi bread',
        },
        macros: {
          'ar': 'بروتين ~28 جم | دهون طبيعية | كارب مشبع',
          'en': 'Protein ~28 g | natural fats | filling carbs',
        },
      ),
      MealOption(
        name: {
          'ar':
              '150 جم جبن قريش بزيت زيتون أو نقطة سمن + 2 بيضة مسلوقة + خيار وطماطم + حبة بطاطس مسلوقة',
          'en':
              '150 g cottage cheese with olive oil or a drop of ghee + 2 boiled eggs + cucumber and tomato + a boiled potato',
        },
        macros: {
          'ar': 'بروتين ~32 جم | كالسيوم عالي | تكلفة منخفضة',
          'en': 'Protein ~32 g | high calcium | low cost',
        },
      ),
      MealOption(
        name: {
          'ar':
              'عجة بيض (3 بيضات مع خضار وبقدونس وسمن بلدي) + نصف رغيف بلدي + كوب زبادي',
          'en':
              'Egg omelette (3 eggs with vegetables, parsley and baladi ghee) + half a baladi bread + a cup of yogurt',
        },
        macros: {
          'ar': 'بروتين ~26 جم | وجبة متكاملة وسريعة',
          'en': 'Protein ~26 g | a complete, quick meal',
        },
      ),
    ],
  ),
  MealTemplate(
    id: 'lunch',
    title: {
      'ar': '3️⃣ وجبة الغداء (الوجبة الرئيسية)',
      'en': '3️⃣ Lunch (the main meal)',
    },
    time: {
      'ar': 'منتصف اليوم',
      'en': 'Midday',
    },
    options: [
      MealOption(
        name: {
          'ar':
              'ربع فرخة (صدر أو ورك مشوي/مسلوق) + 6-8 ملاعق أرز أو بطاطس مطبوخة بملعقة سمن بلدي + طبق سلطة كبير',
          'en':
              'A quarter chicken (grilled/boiled breast or thigh) + 6–8 spoons of rice or potatoes cooked with a spoon of baladi ghee + a big salad',
        },
        macros: {
          'ar': 'بروتين ~45-55 جم | كارب ~50 جم',
          'en': 'Protein ~45–55 g | carbs ~50 g',
        },
      ),
      MealOption(
        name: {
          'ar':
              '200 جم كبدة (دجاج أو بلدي) مشوحة بسمن بلدي وثوم + حبة بطاطس/بطاطا كبيرة + سلطة خضراء',
          'en':
              '200 g liver (chicken or baladi) sautéed in baladi ghee and garlic + a large potato / sweet potato + green salad',
        },
        macros: {
          'ar': 'بروتين ~42 جم | غنية بالحديد وفيتامين B12 واقتصادية',
          'en': 'Protein ~42 g | rich in iron and vitamin B12, budget-friendly',
        },
      ),
      MealOption(
        name: {
          'ar':
              'سمك مشوي (بلطي أو ماكريل 250-300 جم) + 6 ملاعق أرز + سلطة طحينة خفيفة وخضار',
          'en':
              'Grilled fish (tilapia or mackerel, 250–300 g) + 6 spoons of rice + light tahini salad and vegetables',
        },
        macros: {
          'ar': 'بروتين ~45 جم | أوميجا 3 ودهون صحية',
          'en': 'Protein ~45 g | omega-3 and healthy fats',
        },
      ),
      MealOption(
        name: {
          'ar': 'بديل اقتصادي جداً: طبق عدس أصفر أو كشري عدس مع 2 بيضة مسلوقة وسلطة',
          'en':
              'Very budget-friendly: a plate of yellow lentils or lentil koshari with 2 boiled eggs and salad',
        },
        macros: {
          'ar': 'بروتين ~30 جم | ألياف عالية وتكلفة بسيطة جداً',
          'en': 'Protein ~30 g | high fibre and very low cost',
        },
      ),
    ],
  ),
  MealTemplate(
    id: 'dinner',
    title: {
      'ar': '4️⃣ وجبة العشاء (خفيفة ومغذية)',
      'en': '4️⃣ Dinner (light and nutritious)',
    },
    time: {
      'ar': 'مساءً قبل النوم بـ 2-3 ساعات',
      'en': 'In the evening, 2–3 hours before bed',
    },
    options: [
      MealOption(
        name: {
          'ar': 'حبة بطاطا حلوة مشوية (200-250 جم) مدهونة بنصف ملعقة صغيرة سمن بلدي أو زبدة',
          'en':
              'A roasted sweet potato (200–250 g) brushed with half a small spoon of baladi ghee or butter',
        },
        macros: {
          'ar': 'كارب طبيعي مريح للمعدة + دهون طبيعية للشبع',
          'en': 'Natural carbs, gentle on the stomach + natural fats for fullness',
        },
      ),
      MealOption(
        name: {
          'ar': 'علبة زبادي بلدي أو كوب لبن رايب + 100 جم جبن قريش + خيار',
          'en': 'A cup of baladi yogurt or raib milk + 100 g cottage cheese + cucumber',
        },
        macros: {
          'ar': 'بروتين بطيء الامتصاص (~22 جم) مناسب لليل',
          'en': 'Slow-digesting protein (~22 g), good for the night',
        },
      ),
      MealOption(
        name: {
          'ar': 'ثمرة فاكهة موسمية (جوافة أو تفاح أو موز) + كوب زبادي أو 2 بيضة مسلوقة',
          'en':
              'A seasonal fruit (guava, apple or banana) + a cup of yogurt or 2 boiled eggs',
        },
        macros: {
          'ar': 'خفيف، اقتصادي، ويمنع جوع آخر الليل',
          'en': 'Light, cheap, and prevents late-night hunger',
        },
      ),
    ],
  ),
];

/// One item of the economic-alternatives guide.
class GuideItem {
  const GuideItem({
    required this.category,
    required this.title,
    required this.priceTag,
    required this.portion,
    required this.value,
    required this.tip,
  });

  /// 'protein' | 'carb' | 'fat'
  final String category;
  final Map<String, String> title;
  final Map<String, String> priceTag;
  final Map<String, String> portion;
  final Map<String, String> value;
  final Map<String, String> tip;

  String text(Map<String, String> m, String lang) => m[lang] ?? m['ar']!;
}

const List<GuideItem> guideItems = [
  GuideItem(
    category: 'protein',
    title: {'ar': 'البيض الكامل (بلدي أو أحمر)', 'en': 'Whole eggs (baladi or brown)'},
    priceTag: {'ar': 'أفضل قيمة مقابل السعر', 'en': 'Best value for money'},
    portion: {'ar': '3 بيضات متوسطة', 'en': '3 medium eggs'},
    value: {'ar': '≈ 19 جم بروتين + 15 جم دهون طبيعية', 'en': '≈ 19 g protein + 15 g natural fat'},
    tip: {
      'ar': 'الصفار غني بالفيتامينات والدهون المفيدة للهرمونات؛ لا ترمِ الصفار.',
      'en': 'The yolk is rich in vitamins and fats that are good for hormones; don’t throw it away.',
    },
  ),
  GuideItem(
    category: 'protein',
    title: {'ar': 'الجبن القريش', 'en': 'Cottage cheese'},
    priceTag: {'ar': 'اقتصادي جداً', 'en': 'Very cheap'},
    portion: {'ar': '150 - 200 جم (قطعة متوسطة)', 'en': '150–200 g (a medium piece)'},
    value: {'ar': '≈ 18 - 24 جم بروتين صافي', 'en': '≈ 18–24 g net protein'},
    tip: {
      'ar': 'أرخص مصدر بروتين حيواني صافي، أضف له طماطم وكمون ونقطة سمن أو زيت زيتون.',
      'en': 'The cheapest source of pure animal protein; add tomato, cumin and a drop of ghee or olive oil.',
    },
  ),
  GuideItem(
    category: 'protein',
    title: {'ar': 'الفول المدمس والعدس', 'en': 'Foul beans and lentils'},
    priceTag: {'ar': 'توفير أقصى', 'en': 'Maximum saving'},
    portion: {'ar': 'طبق متوسط (150 جم مطبوخ)', 'en': 'A medium plate (150 g cooked)'},
    value: {'ar': '≈ 12 - 15 جم بروتين + ألياف مشبعة', 'en': '≈ 12–15 g protein + filling fibre'},
    tip: {
      'ar': 'دمج البقوليات مع البيض يرفع القيمة الحيوية للبروتين بأقل تكلفة.',
      'en': 'Combining legumes with eggs raises the protein quality at the lowest cost.',
    },
  ),
  GuideItem(
    category: 'protein',
    title: {'ar': 'كبدة الدجاج أو الكبدة البلدي', 'en': 'Chicken liver or baladi liver'},
    priceTag: {'ar': 'اقتصادي وغني بالمعادن', 'en': 'Cheap and rich in minerals'},
    portion: {'ar': '200 جم قبل الطهي', 'en': '200 g before cooking'},
    value: {'ar': '≈ 40 - 44 جم بروتين + حديد وB12', 'en': '≈ 40–44 g protein + iron and B12'},
    tip: {
      'ar': 'ممتازة مرة أو مرتين أسبوعياً لتعويض اللحوم الحمراء الغالية.',
      'en': 'Excellent once or twice a week to replace expensive red meat.',
    },
  ),
  GuideItem(
    category: 'protein',
    title: {'ar': 'الدجاج (صدور أو أوراك) والأسماك', 'en': 'Chicken (breast or thighs) and fish'},
    priceTag: {'ar': 'متوسط التكلفة', 'en': 'Medium cost'},
    portion: {'ar': 'ربع فرخة أو سمكة بلطي كبيرة', 'en': 'A quarter chicken or a large tilapia'},
    value: {'ar': '≈ 45 - 55 جم بروتين', 'en': '≈ 45–55 g protein'},
    tip: {
      'ar': 'الأوراك تحتوي على دهون طبيعية أكثر وتشبع لفترة أطول، والصدور بروتين أعلى.',
      'en': 'Thighs have more natural fat and keep you full longer; breasts have more protein.',
    },
  ),
  GuideItem(
    category: 'carb',
    title: {'ar': 'البطاطا الحلوة والبطاطس', 'en': 'Sweet potato and potato'},
    priceTag: {'ar': 'رخيصة ومشبعة جداً', 'en': 'Cheap and very filling'},
    portion: {'ar': 'حبة متوسطة (200 - 250 جم)', 'en': 'A medium piece (200–250 g)'},
    value: {'ar': '≈ 40 - 45 جم كارب طبيعي + بوتاسيوم', 'en': '≈ 40–45 g natural carbs + potassium'},
    tip: {
      'ar': 'أعلى الأطعمة في مؤشر الشبع وأقلها تكلفة، مثالية مشوية أو مسلوقة.',
      'en': 'Among the most filling and cheapest foods; best roasted or boiled.',
    },
  ),
  GuideItem(
    category: 'carb',
    title: {'ar': 'الأرز الأبيض أو البسمتي', 'en': 'White or basmati rice'},
    priceTag: {'ar': 'أساسي واقتصادي', 'en': 'A staple, budget-friendly'},
    portion: {'ar': '6 إلى 8 ملاعق كبيرة مطبوخة', 'en': '6–8 large cooked spoons'},
    value: {'ar': '≈ 40 - 50 جم كارب نظيف', 'en': '≈ 40–50 g clean carbs'},
    tip: {
      'ar': 'سهل الهضم ومناسب جداً بعد التمرين أو مع الغداء.',
      'en': 'Easy to digest and great after a workout or with lunch.',
    },
  ),
  GuideItem(
    category: 'carb',
    title: {'ar': 'الفاكهة الموسمية (موز، يوسفي، جوافة)', 'en': 'Seasonal fruit (banana, mandarin, guava)'},
    priceTag: {'ar': 'حسب الموسم', 'en': 'Depends on the season'},
    portion: {'ar': '1 موزة كبيرة أو 2 يوسفي/جوافة', 'en': '1 large banana or 2 mandarins / guavas'},
    value: {'ar': '≈ 20 - 25 جم كارب سريع + فيتامينات', 'en': '≈ 20–25 g fast carbs + vitamins'},
    tip: {
      'ar': 'اختر الفاكهة المتوفرة بكثرة في الموسم لأنها الأرخص والأكثر فائدة.',
      'en': 'Pick the fruit that is most available in season — it is the cheapest and most useful.',
    },
  ),
  GuideItem(
    category: 'fat',
    title: {'ar': 'السمن البلدي أو الزبدة الطبيعية', 'en': 'Baladi ghee or natural butter'},
    priceTag: {'ar': 'كمية صغيرة تكفي', 'en': 'A small amount is enough'},
    portion: {'ar': '1 ملعقة صغيرة (5-7 جم)', 'en': '1 small spoon (5–7 g)'},
    value: {'ar': '≈ 5 - 7 جم دهون طبيعية مشبعة', 'en': '≈ 5–7 g natural saturated fat'},
    tip: {
      'ar': 'برطمان صغير يكفي فترة طويلة لأنك تحتاج ملعقة صغيرة فقط في الطهي لرفع الشبع.',
      'en': 'A small jar lasts a long time because you only need one small spoon in cooking to boost fullness.',
    },
  ),
];

/// The original journey from the file: Ahmed, 104 kg on 2026-07-15,
/// 94.5 kg on 2026-09-01, 83 kg on 2026-11-01 and 2026-11-29, target 76 kg.
Journey defaultAhmedJourney() => Journey(
      id: 'journey-ahmed',
      name: 'أحمد',
      startWeight: 104,
      startDate: '2026-07-15',
      targetWeight: 76,
      activity: 'moderate',
      status: 'active',
      weightEntries: [
        WeightEntry(
          date: '2026-07-15',
          weight: 104,
          waist: 112,
          energy: 'start',
          note: 'بداية دايت عجز السعرات',
        ),
        WeightEntry(
          date: '2026-09-01',
          weight: 94.5,
          waist: 103,
          energy: 'very_good',
          note: 'منتصف المرحلة الأولى',
        ),
        WeightEntry(
          date: '2026-11-01',
          weight: 83,
          waist: 93,
          energy: 'excellent',
          note: 'نهاية المرحلة الأولى (-21 كجم) وبداية فترة الاستراحة',
        ),
        WeightEntry(
          date: '2026-11-29',
          weight: 83,
          waist: 93,
          energy: 'excellent',
          note: 'الاستعداد لانطلاق خطة ديسمبر الاقتصادية',
        ),
      ],
    );
