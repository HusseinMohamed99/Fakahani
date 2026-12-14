/// Transparent-background cutouts for the seeded catalog.
/// Known fruit photos render from bundled assets so no photo
/// rectangle/background ever shows; admin-added products with
/// other URLs keep the network fallback.
class FruitImageAssets {
  const FruitImageAssets._();

  static String? forCode(String? code) => _byCode[code?.trim().toUpperCase()];

  static String? forUrl(String? url) => _byUrl[url?.trim()];

  static String? forCategory(String? categoryId) =>
      _byCategory[categoryId?.trim()];

  static const Map<String, String> _byCode = {
    'FAK-001': 'assets/images/fruit/fak-001.webp',
    'FAK-002': 'assets/images/fruit/fak-002.webp',
    'FAK-003': 'assets/images/fruit/fak-003.webp',
    'FAK-004': 'assets/images/fruit/fak-004.webp',
    'FAK-005': 'assets/images/fruit/fak-005.webp',
    'FAK-006': 'assets/images/fruit/fak-006.webp',
    'FAK-007': 'assets/images/fruit/fak-007.webp',
    'FAK-008': 'assets/images/fruit/fak-008.webp',
    'FAK-009': 'assets/images/fruit/fak-009.webp',
    'FAK-010': 'assets/images/fruit/fak-010.webp',
    'FAK-011': 'assets/images/fruit/fak-011.webp',
    'FAK-012': 'assets/images/fruit/fak-012.webp',
    'FAK-013': 'assets/images/fruit/fak-013.webp',
    'FAK-014': 'assets/images/fruit/fak-014.webp',
    'FAK-015': 'assets/images/fruit/fak-015.webp',
    'FAK-016': 'assets/images/fruit/fak-016.webp',
    'FAK-017': 'assets/images/fruit/fak-017.webp',
    'FAK-018': 'assets/images/fruit/fak-018.webp',
    'FAK-019': 'assets/images/fruit/fak-019.webp',
    'FAK-020': 'assets/images/fruit/fak-020.webp',
    'FAK-021': 'assets/images/fruit/fak-021.webp',
    'FAK-022': 'assets/images/fruit/fak-022.webp',
    'FAK-023': 'assets/images/fruit/fak-023.webp',
    'FAK-024': 'assets/images/fruit/fak-024.webp',
  };

  static const Map<String, String> _byCategory = {
    'citrus': 'assets/images/fruit/fak-001.webp',
    'berries': 'assets/images/fruit/fak-004.webp',
    'stone-fruit': 'assets/images/fruit/fak-007.webp',
    'tropical': 'assets/images/fruit/fak-010.webp',
    'melons': 'assets/images/fruit/fak-013.webp',
    'grapes': 'assets/images/fruit/fak-016.webp',
    'apples-pears': 'assets/images/fruit/fak-019.webp',
    'dried-fruit': 'assets/images/fruit/fak-022.webp',
  };

  static const Map<String, String> _byUrl = {
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/43/Ambersweet_oranges.jpg/960px-Ambersweet_oranges.jpg':
        'assets/images/fruit/fak-001.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/22/2023_Mandarynki.jpg/960px-2023_Mandarynki.jpg':
        'assets/images/fruit/fak-002.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e4/Lemon.jpg/960px-Lemon.jpg':
        'assets/images/fruit/fak-003.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/c/ce/Bowl_of_Strawberries.jpg/960px-Bowl_of_Strawberries.jpg':
        'assets/images/fruit/fak-004.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0b/Blueberries-In-Pack.jpg/960px-Blueberries-In-Pack.jpg':
        'assets/images/fruit/fak-005.webp',
    'https://upload.wikimedia.org/wikipedia/commons/a/a2/Raspberries_%28Rubus_Idaeus%29.jpg':
        'assets/images/fruit/fak-006.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9e/Autumn_Red_peaches.jpg/960px-Autumn_Red_peaches.jpg':
        'assets/images/fruit/fak-007.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ea/Plum_-_fruit_x1.jpg/960px-Plum_-_fruit_x1.jpg':
        'assets/images/fruit/fak-008.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/Apricot_and_cross_section.jpg/960px-Apricot_and_cross_section.jpg':
        'assets/images/fruit/fak-009.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/af/Mango_fruit_Nam_Dok_Mai.jpg/960px-Mango_fruit_Nam_Dok_Mai.jpg':
        'assets/images/fruit/fak-010.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/98/Bananas_on_black_background_02.jpg/960px-Bananas_on_black_background_02.jpg':
        'assets/images/fruit/fak-011.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5b/Ananas_comosus_fruit.jpg/960px-Ananas_comosus_fruit.jpg':
        'assets/images/fruit/fak-012.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/47/Taiwan_2009_Tainan_City_Organic_Farm_Watermelon_FRD_7962.jpg/960px-Taiwan_2009_Tainan_City_Organic_Farm_Watermelon_FRD_7962.jpg':
        'assets/images/fruit/fak-013.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b1/Canteloupe_and_cross_section.jpg/960px-Canteloupe_and_cross_section.jpg':
        'assets/images/fruit/fak-014.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f5/Honeydew.jpg/960px-Honeydew.jpg':
        'assets/images/fruit/fak-015.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a4/Green_grapes_in_Tashkent_Region.jpg/960px-Green_grapes_in_Tashkent_Region.jpg':
        'assets/images/fruit/fak-016.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/2021-07-11_13_07_30_Red_table_grapes_in_the_Franklin_Farm_section_of_Oak_Hill%2C_Fairfax_County%2C_Virginia.jpg/960px-2021-07-11_13_07_30_Red_table_grapes_in_the_Franklin_Farm_section_of_Oak_Hill%2C_Fairfax_County%2C_Virginia.jpg':
        'assets/images/fruit/fak-017.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Grapes%2C_Dry_Creek_Valley-7705.jpg/960px-Grapes%2C_Dry_Creek_Valley-7705.jpg':
        'assets/images/fruit/fak-018.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/15/Red_Apple.jpg/960px-Red_Apple.jpg':
        'assets/images/fruit/fak-019.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ed/Granny_Smith_Apples.jpg/960px-Granny_Smith_Apples.jpg':
        'assets/images/fruit/fak-020.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0b/D%27anjou_pear.jpg/960px-D%27anjou_pear.jpg':
        'assets/images/fruit/fak-021.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/20/Dates_10-8-09-101309_copy.jpg/960px-Dates_10-8-09-101309_copy.jpg':
        'assets/images/fruit/fak-022.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/7d/Raisins_01.jpg/960px-Raisins_01.jpg':
        'assets/images/fruit/fak-023.webp',
    'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ac/Dried_apricot%2C_Malatya_01.jpg/960px-Dried_apricot%2C_Malatya_01.jpg':
        'assets/images/fruit/fak-024.webp',
  };
}
