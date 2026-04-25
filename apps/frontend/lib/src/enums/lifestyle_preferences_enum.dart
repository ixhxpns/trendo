import 'package:trendo/src/resources/resources.dart';

enum LifestylePreferences {
  work(AppIcons.laptop, 'Work / office'),
  everyday(AppIcons.sunOutlined, 'Everyday wear'),
  sport(AppIcons.sneakerMove, 'Sports / active'),
  travel(AppIcons.suitcase, 'Travel'),
  parties(AppIcons.cheers, 'Parties / events');

  const LifestylePreferences(this.icon, this.name);

  final String icon;
  final String name;
}
