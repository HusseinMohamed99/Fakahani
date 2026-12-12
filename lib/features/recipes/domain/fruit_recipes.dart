import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';

/// Quick recipes matched to the fruit already in the cart
/// (Stage 5). A small curated set of real, simple recipes —
/// no invented nutrition claims, no external service. A
/// recipe surfaces only when the cart actually contains at
/// least one of its key fruits; matches with more of the
/// recipe's fruits rank first.
class FruitRecipe {
  const FruitRecipe({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.minutes,
    required this.fruitKeys,
    required this.ingredientsAr,
    required this.ingredientsEn,
    required this.stepsAr,
    required this.stepsEn,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final int minutes;

  /// Normalized fruit keys matched against cart product
  /// names/codes/categories (Arabic or English).
  final List<String> fruitKeys;
  final List<String> ingredientsAr;
  final List<String> ingredientsEn;
  final List<String> stepsAr;
  final List<String> stepsEn;

  String titleFor({required bool isArabic}) => isArabic ? titleAr : titleEn;
  List<String> ingredientsFor({required bool isArabic}) =>
      isArabic ? ingredientsAr : ingredientsEn;
  List<String> stepsFor({required bool isArabic}) =>
      isArabic ? stepsAr : stepsEn;
}

/// Curated recipes for the seeded catalog fruits.
const List<FruitRecipe> fruitRecipes = <FruitRecipe>[
  FruitRecipe(
    id: 'strawberry_smoothie',
    titleAr: 'سموذي فراولة وموز',
    titleEn: 'Strawberry banana smoothie',
    minutes: 5,
    fruitKeys: <String>['فراولة', 'strawberry', 'موز', 'banana'],
    ingredientsAr: <String>[
      'كوب فراولة',
      'موزة',
      'كوب لبن أو زبادي',
      'معلقة عسل',
    ],
    ingredientsEn: <String>[
      '1 cup strawberries',
      '1 banana',
      '1 cup milk or yogurt',
      '1 tbsp honey',
    ],
    stepsAr: <String>[
      'حط كل حاجة في الخلاط',
      'اضرب دقيقة لحد ما يبقى ناعم',
      'صب وقدمه ساقع',
    ],
    stepsEn: <String>[
      'Add everything to a blender',
      'Blend 1 minute until smooth',
      'Pour and serve cold',
    ],
  ),
  FruitRecipe(
    id: 'mango_juice',
    titleAr: 'عصير مانجو فريش',
    titleEn: 'Fresh mango juice',
    minutes: 7,
    fruitKeys: <String>['مانجو', 'mango'],
    ingredientsAr: <String>[
      '٢ مانجو ناضجة',
      'كوب مية ساقعة',
      'سكر حسب الرغبة',
      'عصرة ليمون',
    ],
    ingredientsEn: <String>[
      '2 ripe mangoes',
      '1 cup cold water',
      'Sugar to taste',
      'Squeeze of lemon',
    ],
    stepsAr: <String>[
      'قشر المانجو وقطعها',
      'اضربها مع المية والسكر',
      'ضيف الليمون وقدمه بتلج',
    ],
    stepsEn: <String>[
      'Peel and cube the mangoes',
      'Blend with water and sugar',
      'Add lemon, serve over ice',
    ],
  ),
  FruitRecipe(
    id: 'fruit_salad',
    titleAr: 'سلطة فواكه',
    titleEn: 'Fruit salad',
    minutes: 10,
    fruitKeys: <String>[
      'تفاح',
      'apple',
      'عنب',
      'grape',
      'برتقال',
      'orange',
      'كمثرى',
      'pear',
      'خوخ',
      'peach',
    ],
    ingredientsAr: <String>[
      'فواكه مشكلة من سلتك',
      'عصير برتقالة',
      'معلقة عسل',
      'نعناع فريش',
    ],
    ingredientsEn: <String>[
      'Mixed fruit from your cart',
      'Juice of 1 orange',
      '1 tbsp honey',
      'Fresh mint',
    ],
    stepsAr: <String>[
      'قطع الفواكه مكعبات صغيرة',
      'قلبها مع العصير والعسل',
      'سيبها في التلاجة ربع ساعة وقدمها',
    ],
    stepsEn: <String>[
      'Dice the fruit into small cubes',
      'Toss with juice and honey',
      'Chill 15 minutes and serve',
    ],
  ),
  FruitRecipe(
    id: 'orange_lemon_juice',
    titleAr: 'عصير برتقال وليمون',
    titleEn: 'Orange lemon juice',
    minutes: 6,
    fruitKeys: <String>[
      'برتقال',
      'orange',
      'ليمون',
      'lemon',
      'يوسفي',
      'mandarin',
    ],
    ingredientsAr: <String>['٤ برتقالات', 'ليمونة', 'سكر حسب الرغبة'],
    ingredientsEn: <String>['4 oranges', '1 lemon', 'Sugar to taste'],
    stepsAr: <String>[
      'اعصر البرتقال والليمون',
      'حلي حسب الرغبة',
      'قدمه ساقع على طول',
    ],
    stepsEn: <String>[
      'Juice the oranges and lemon',
      'Sweeten to taste',
      'Serve cold right away',
    ],
  ),
  FruitRecipe(
    id: 'watermelon_mint',
    titleAr: 'عصير بطيخ بالنعناع',
    titleEn: 'Watermelon mint juice',
    minutes: 5,
    fruitKeys: <String>['بطيخ', 'watermelon'],
    ingredientsAr: <String>['٣ كوب بطيخ من غير بذر', 'ورق نعناع', 'عصرة ليمون'],
    ingredientsEn: <String>[
      '3 cups seedless watermelon',
      'Mint leaves',
      'Squeeze of lemon',
    ],
    stepsAr: <String>[
      'اضرب البطيخ مع النعناع',
      'صفيه لو تحب',
      'ضيف الليمون وقدمه بتلج',
    ],
    stepsEn: <String>[
      'Blend watermelon with mint',
      'Strain if you like',
      'Add lemon, serve over ice',
    ],
  ),
  FruitRecipe(
    id: 'banana_dates_shake',
    titleAr: 'ميلك شيك موز وتمر',
    titleEn: 'Banana date shake',
    minutes: 5,
    fruitKeys: <String>['موز', 'banana', 'تمر', 'dates'],
    ingredientsAr: <String>[
      'موزة',
      '٥ تمرات من غير نوى',
      'كوب لبن',
      'رشة قرفة',
    ],
    ingredientsEn: <String>[
      '1 banana',
      '5 pitted dates',
      '1 cup milk',
      'Pinch of cinnamon',
    ],
    stepsAr: <String>[
      'انقع التمر في اللبن ٥ دقايق',
      'اضرب الكل مع الموز',
      'رش القرفة وقدمه',
    ],
    stepsEn: <String>[
      'Soak dates in milk 5 minutes',
      'Blend everything with the banana',
      'Dust with cinnamon and serve',
    ],
  ),
  FruitRecipe(
    id: 'apple_cinnamon',
    titleAr: 'تفاح مخبوز بالقرفة',
    titleEn: 'Baked cinnamon apples',
    minutes: 25,
    fruitKeys: <String>['تفاح', 'apple'],
    ingredientsAr: <String>[
      '٤ تفاحات',
      'معلقتين سكر بني',
      'معلقة قرفة',
      'معلقة زبدة',
    ],
    ingredientsEn: <String>[
      '4 apples',
      '2 tbsp brown sugar',
      '1 tsp cinnamon',
      '1 tbsp butter',
    ],
    stepsAr: <String>[
      'فرغ قلب التفاح من فوق',
      'احشيه سكر وقرفة وزبدة',
      'اخبزه ٢٠ دقيقة على ١٨٠ درجة',
    ],
    stepsEn: <String>[
      'Core the apples from the top',
      'Fill with sugar, cinnamon, butter',
      'Bake 20 minutes at 180°C',
    ],
  ),
  FruitRecipe(
    id: 'grape_juice',
    titleAr: 'عصير عنب',
    titleEn: 'Grape juice',
    minutes: 8,
    fruitKeys: <String>['عنب', 'grape'],
    ingredientsAr: <String>['نص كيلو عنب', 'نص كوب مية', 'عصرة ليمون'],
    ingredientsEn: <String>[
      '500 g grapes',
      '1/2 cup water',
      'Squeeze of lemon',
    ],
    stepsAr: <String>[
      'اغسل العنب واضربه مع المية',
      'صفيه كويس',
      'ضيف الليمون وقدمه ساقع',
    ],
    stepsEn: <String>[
      'Wash and blend grapes with water',
      'Strain well',
      'Add lemon, serve cold',
    ],
  ),
];

/// Normalizes Arabic/English text for fruit matching
/// (diacritics and ة/ه, ي/ى variants folded).
String normalizeFruitText(String input) {
  var text = input.toLowerCase().trim();
  text = text.replaceAll(RegExp(r'[\u064B-\u0652\u0640]'), '');
  text = text
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('إ', 'ا')
      .replaceAll('أ', 'ا')
      .replaceAll('آ', 'ا');
  return text;
}

/// Recipes whose key fruits appear in [cartItems], best
/// match (most distinct key fruits present) first, then
/// quickest. Empty cart / no match → empty list, honestly.
List<FruitRecipe> recipesForCart(
  List<CartItemEntity> cartItems, {
  int limit = 4,
}) {
  if (cartItems.isEmpty) return const <FruitRecipe>[];
  final haystack = cartItems
      .map(
        (item) => normalizeFruitText(
          '${item.productEntity.name} ${item.productEntity.nameAr ?? ''} '
          '${item.productEntity.nameEn ?? ''} '
          '${item.productEntity.categoryId ?? ''}',
        ),
      )
      .join(' | ');
  final scored = <(FruitRecipe, int)>[];
  for (final recipe in fruitRecipes) {
    final hits = recipe.fruitKeys
        .map(normalizeFruitText)
        .toSet()
        .where((key) => haystack.contains(key))
        .length;
    if (hits > 0) scored.add((recipe, hits));
  }
  scored.sort((a, b) {
    final byHits = b.$2.compareTo(a.$2);
    return byHits != 0 ? byHits : a.$1.minutes.compareTo(b.$1.minutes);
  });
  return scored.take(limit).map((entry) => entry.$1).toList();
}
