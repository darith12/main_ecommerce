class AppCategory {
  final String name;

  const AppCategory(this.name);

  static const explore = AppCategory("Explore");
  static const shirt = AppCategory("Shirt");
  static const pant = AppCategory("Pant");
  static const shoes = AppCategory("Shoes");
  static const accessories = AppCategory("Accessories");

  static const all = <AppCategory>[
    explore,
    shirt,
    pant,
    shoes,
    accessories,
  ];

  static const productOnly = <AppCategory>[
    shirt,
    pant,
    shoes,
    accessories,
  ];
}
