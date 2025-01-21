import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';

class BottomNavigationBarEntity {
  BottomNavigationBarEntity(
      {required this.inActiveIcon,
      required this.activeIcon,
      required this.title});

  final String inActiveIcon, activeIcon, title;
}

List<BottomNavigationBarEntity> bottomNavBarItems(BuildContext context) => [
      BottomNavigationBarEntity(
        inActiveIcon: const $AssetsImagesGen().homeInActive,
        activeIcon: const $AssetsImagesGen().homeActive,
        title: context.localization.home,
      ),
      BottomNavigationBarEntity(
        inActiveIcon: const $AssetsImagesGen().productInActive,
        activeIcon: const $AssetsImagesGen().productActive,
        title: context.localization.products,
      ),
      BottomNavigationBarEntity(
          inActiveIcon: const $AssetsImagesGen().cartInActive,
          activeIcon: const $AssetsImagesGen().cartActive,
          title: context.localization.cart),
      BottomNavigationBarEntity(
          inActiveIcon: const $AssetsImagesGen().profileInActive,
          activeIcon: const $AssetsImagesGen().profileActive,
          title: context.localization.my_account),
    ];
