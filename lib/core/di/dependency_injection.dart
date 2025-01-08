import 'package:fakahani/core/networking/cache_helper/caching_helper.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  await CachingHelper.init();
}
