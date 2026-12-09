import 'package:fakahani/features/home/presentation/views/widgets/general_settings_list.dart';
import 'package:flutter/material.dart';

class GeneralSettingListView extends StatelessWidget {
  const GeneralSettingListView({super.key});

  @override
  Widget build(BuildContext context) {
    final items = generalSettingsList(context);
    return SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => items[index],
    );
  }
}
