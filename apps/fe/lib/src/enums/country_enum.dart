enum ShoppingCountry {
  belgium('Belgium', 'be'),
  denmark('Denmark', 'dk'),
  france('France', 'fr'),
  germany('Germany', 'de'),
  ireland('Ireland', 'ie'),
  italy('Italy', 'it'),
  netherlands('Netherlands', 'nl'),
  poland('Poland', 'pl'),
  portugal('Portugal', 'pt'),
  spain('Spain', 'es'),
  sweden('Sweden', 'se'),
  unitedKingdom('United Kingdom', 'gb');

  const ShoppingCountry(this.name, this.code);

  final String name;
  final String code;
}
