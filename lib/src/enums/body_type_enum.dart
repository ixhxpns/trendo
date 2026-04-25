import 'package:trendo/src/resources/resources.dart';

enum BodyType {
  pear(AppIcons.pear, 'Pear', 'Slim waist, curvier hips'),
  triangle(AppIcons.triangle, 'Triangle', 'Broad shoulders, slim hips'),
  rectangle(AppIcons.rectangle, 'Rectangle', 'Straight lines, balanced proportions'),
  hourglass(AppIcons.hourglass, 'Hourglass', 'Equal shoulders and hips, slim waist'),
  apple(AppIcons.circle, 'Apple', 'Full bust, round midsection');

  const BodyType(this.icon, this.title, this.description);

  final String icon;
  final String title;
  final String description;
}
