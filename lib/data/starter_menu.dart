/// The original USMAN KA HOTEL menu from the Customer App. Used ONLY by the
/// "Import starter menu" button when the menu is empty. IDs match the
/// Customer App so everything stays compatible.
class StarterItem {
  final String id, name, category, description;
  final int price;
  final bool popular;
  const StarterItem(this.id, this.name, this.category, this.price, this.description, {this.popular = false});
}

const List<String> starterCategories = [
  'Burgers',
  'Pizza',
  'Chicken',
  'Rolls & Shawarma',
  'Snacks & Drinks',
];

const List<StarterItem> starterItems = [
  StarterItem('burger-chicken', 'Chicken Burger', 'Burgers', 350,
      'Juicy grilled chicken patty with fresh lettuce, tomato and our house sauce in a soft toasted bun.'),
  StarterItem('burger-zinger', 'Zinger Burger', 'Burgers', 450,
      'Crispy, spicy zinger fillet with crunchy lettuce and creamy mayo.', popular: true),
  StarterItem('burger-cheese', 'Cheese Burger', 'Burgers', 500,
      'Tender patty loaded with melted cheese, pickles and special sauce.'),
  StarterItem('burger-double-zinger', 'Double Zinger', 'Burgers', 650,
      'Two crispy zinger fillets stacked high with cheese, lettuce and mayo.', popular: true),
  StarterItem('burger-beef', 'Beef Burger', 'Burgers', 550,
      'Flame-grilled beef patty with onions, cheese and our signature sauce.'),
  StarterItem('pizza-tikka', 'Chicken Tikka Pizza', 'Pizza', 900,
      'Fresh crust topped with spicy tikka chicken, onions, capsicum and stretchy mozzarella.', popular: true),
  StarterItem('pizza-fajita', 'Fajita Pizza', 'Pizza', 1000,
      'Fajita-spiced chicken, capsicum, onions and olives with melted mozzarella.'),
  StarterItem('pizza-supreme', 'Supreme Pizza', 'Pizza', 1200,
      'Loaded with chicken, mushrooms, olives, capsicum and extra cheese.'),
  StarterItem('chicken-broast', 'Broast', 'Chicken', 450,
      'Crispy golden pressure-fried chicken pieces, served hot with ketchup and garlic sauce.', popular: true),
  StarterItem('chicken-wings', '5 Wings', 'Chicken', 400,
      'Five crunchy chicken wings tossed in our spicy seasoning.'),
  StarterItem('chicken-nuggets', '8 Nuggets', 'Chicken', 350,
      'Eight golden, crispy chicken nuggets served with dipping sauce.'),
  StarterItem('roll-chicken', 'Chicken Roll', 'Rolls & Shawarma', 250,
      'Spiced chicken wrapped in fresh paratha with chutney and salad.'),
  StarterItem('roll-zinger', 'Zinger Roll', 'Rolls & Shawarma', 350,
      'Crispy zinger strips rolled in paratha with mayo and fresh veggies.'),
  StarterItem('shawarma-chicken', 'Chicken Shawarma', 'Rolls & Shawarma', 300,
      'Tender marinated chicken, garlic sauce and pickles wrapped in warm pita bread.', popular: true),
  StarterItem('snack-fries', 'Regular Fries', 'Snacks & Drinks', 200, 'Golden, crispy salted fries.'),
  StarterItem('snack-loaded-fries', 'Loaded Fries', 'Snacks & Drinks', 400,
      'Crispy fries topped with cheese sauce, chicken and a spicy drizzle.', popular: true),
  StarterItem('drink-pepsi', 'Pepsi', 'Snacks & Drinks', 100, 'Chilled Pepsi to go with your meal.'),
  StarterItem('drink-7up', '7Up', 'Snacks & Drinks', 100, 'Chilled, refreshing lemon-lime 7Up.'),
  StarterItem('drink-water', 'Water', 'Snacks & Drinks', 60, 'Fresh bottled drinking water.'),
];
