import '../models/dish.dart';
import '../models/plan.dart';

/// Hard-coded sample data for Assignment 2 (no database yet; SQLite comes in A3).
/// Prices are per serving in rupees, based on Lahore market prices, December 2026.
class MockData {
  MockData._();

  static const userName = 'Ali';
  static const familySize = 4;
  static const weeklyBudget = 7500;
  static const weekLabel = '7 to 13 Dec';
  static const todayIndex = 3; // Thursday
  static const avoidFoods = ['Beef', 'Fish'];

  static const dishes = <Dish>[
    // Breakfast
    Dish(
      id: 'b1', name: 'Aloo paratha', side: 'chai', mealType: MealType.breakfast,
      price: 50, calories: 520, protein: 11, vegetarian: true,
      ingredients: [Ingredient('Atta', '100 g'), Ingredient('Potatoes', '1'), Ingredient('Ghee', '1 tbsp'), Ingredient('Milk', '1 cup'), Ingredient('Tea leaves', '1 tsp')],
    ),
    Dish(
      id: 'b2', name: 'Anda paratha', mealType: MealType.breakfast,
      price: 55, calories: 480, protein: 16, vegetarian: false,
      ingredients: [Ingredient('Atta', '100 g'), Ingredient('Eggs', '2'), Ingredient('Onion', '1/2'), Ingredient('Ghee', '1 tbsp')],
    ),
    Dish(
      id: 'b3', name: 'Halwa puri', mealType: MealType.breakfast,
      price: 90, calories: 650, protein: 12, vegetarian: true,
      ingredients: [Ingredient('Atta', '120 g'), Ingredient('Suji', '50 g'), Ingredient('Chickpeas', '80 g'), Ingredient('Cooking oil', '2 tbsp')],
    ),
    Dish(
      id: 'b4', name: 'Omelette', side: 'roti', mealType: MealType.breakfast,
      price: 45, calories: 390, protein: 18, vegetarian: false,
      ingredients: [Ingredient('Eggs', '2'), Ingredient('Onion', '1/2'), Ingredient('Tomatoes', '1/2'), Ingredient('Roti', '1')],
    ),
    Dish(
      id: 'b5', name: 'Daliya', side: 'milk', mealType: MealType.breakfast,
      price: 30, calories: 300, protein: 9, vegetarian: true,
      ingredients: [Ingredient('Daliya', '60 g'), Ingredient('Milk', '1 cup'), Ingredient('Sugar', '1 tsp')],
    ),
    Dish(
      id: 'b6', name: 'Chana', side: 'naan', mealType: MealType.breakfast,
      price: 70, calories: 560, protein: 17, vegetarian: true,
      ingredients: [Ingredient('Chickpeas', '100 g'), Ingredient('Naan', '1'), Ingredient('Onion', '1/2'), Ingredient('Tomatoes', '1')],
    ),
    Dish(
      id: 'b7', name: 'Besan cheela', mealType: MealType.breakfast,
      price: 35, calories: 340, protein: 14, vegetarian: true,
      ingredients: [Ingredient('Besan', '70 g'), Ingredient('Onion', '1/2'), Ingredient('Green chilli', '1'), Ingredient('Cooking oil', '1 tsp')],
    ),

    // Lunch
    Dish(
      id: 'l1', name: 'Daal chawal', mealType: MealType.lunch,
      price: 60, calories: 610, protein: 19, vegetarian: true,
      ingredients: [Ingredient('Masoor daal', '60 g'), Ingredient('Rice', '100 g'), Ingredient('Onion', '1/2'), Ingredient('Cooking oil', '1 tbsp')],
    ),
    Dish(
      id: 'l2', name: 'Chana daal', side: 'roti', mealType: MealType.lunch,
      price: 55, calories: 520, protein: 19, vegetarian: true,
      ingredients: [Ingredient('Chana daal', '70 g'), Ingredient('Roti', '2'), Ingredient('Tomatoes', '1'), Ingredient('Onion', '1/2')],
    ),
    Dish(
      id: 'l3', name: 'Aloo gobi', side: 'roti', mealType: MealType.lunch,
      price: 50, calories: 480, protein: 11, vegetarian: true,
      ingredients: [Ingredient('Potatoes', '1'), Ingredient('Cauliflower', '1/4'), Ingredient('Roti', '2'), Ingredient('Cooking oil', '1 tbsp')],
    ),
    Dish(
      id: 'l4', name: 'Bhindi', side: 'roti', mealType: MealType.lunch,
      price: 65, calories: 450, protein: 10, vegetarian: true,
      ingredients: [Ingredient('Bhindi', '200 g'), Ingredient('Onion', '1'), Ingredient('Roti', '2'), Ingredient('Cooking oil', '1 tbsp')],
    ),
    Dish(
      id: 'l5', name: 'Rajma chawal', mealType: MealType.lunch,
      price: 70, calories: 590, protein: 21, vegetarian: true,
      ingredients: [Ingredient('Rajma', '70 g'), Ingredient('Rice', '100 g'), Ingredient('Tomatoes', '1'), Ingredient('Onion', '1/2')],
    ),
    Dish(
      id: 'l6', name: 'Kadhi pakora', side: 'chawal', mealType: MealType.lunch,
      price: 60, calories: 560, protein: 15, vegetarian: true,
      ingredients: [Ingredient('Yogurt', '200 g'), Ingredient('Besan', '50 g'), Ingredient('Rice', '100 g'), Ingredient('Onion', '1/2')],
    ),
    Dish(
      id: 'l7', name: 'Mix sabzi', side: 'roti', mealType: MealType.lunch,
      price: 55, calories: 430, protein: 10, vegetarian: true,
      ingredients: [Ingredient('Mix sabzi', '250 g'), Ingredient('Roti', '2'), Ingredient('Cooking oil', '1 tbsp')],
    ),
    Dish(
      id: 'l8', name: 'Lobia', side: 'roti', mealType: MealType.lunch,
      price: 50, calories: 500, protein: 18, vegetarian: true,
      ingredients: [Ingredient('Lobia', '70 g'), Ingredient('Roti', '2'), Ingredient('Tomatoes', '1'), Ingredient('Onion', '1/2')],
    ),

    // Dinner
    Dish(
      id: 'd1', name: 'Chicken karahi', side: 'roti', mealType: MealType.dinner,
      price: 140, calories: 720, protein: 38, vegetarian: false,
      ingredients: [Ingredient('Chicken', '200 g'), Ingredient('Tomatoes', '2'), Ingredient('Onion', '1'), Ingredient('Cooking oil', '2 tbsp'), Ingredient('Roti', '2')],
    ),
    Dish(
      id: 'd2', name: 'Chicken pulao', mealType: MealType.dinner,
      price: 120, calories: 680, protein: 30, vegetarian: false,
      ingredients: [Ingredient('Chicken', '150 g'), Ingredient('Rice', '120 g'), Ingredient('Onion', '1'), Ingredient('Yogurt', '50 g')],
    ),
    Dish(
      id: 'd3', name: 'Chicken keema', side: 'roti', mealType: MealType.dinner,
      price: 130, calories: 640, protein: 29, vegetarian: false,
      ingredients: [Ingredient('Chicken keema', '150 g'), Ingredient('Peas', '50 g'), Ingredient('Tomatoes', '1'), Ingredient('Roti', '2')],
    ),
    Dish(
      id: 'd4', name: 'Daal mash', side: 'roti', mealType: MealType.dinner,
      price: 70, calories: 540, protein: 22, vegetarian: true,
      ingredients: [Ingredient('Daal mash', '70 g'), Ingredient('Ghee', '1 tbsp'), Ingredient('Onion', '1/2'), Ingredient('Roti', '2')],
    ),
    Dish(
      id: 'd5', name: 'Shami kabab', side: 'roti', mealType: MealType.dinner,
      price: 110, calories: 600, protein: 27, vegetarian: false,
      ingredients: [Ingredient('Chicken', '120 g'), Ingredient('Chana daal', '40 g'), Ingredient('Eggs', '1'), Ingredient('Roti', '2')],
    ),
    Dish(
      id: 'd6', name: 'Fish curry', side: 'chawal', mealType: MealType.dinner,
      price: 150, calories: 620, protein: 34, vegetarian: false,
      ingredients: [Ingredient('Fish', '200 g'), Ingredient('Rice', '100 g'), Ingredient('Tomatoes', '1'), Ingredient('Onion', '1')],
    ),
    Dish(
      id: 'd7', name: 'Palak', side: 'roti', mealType: MealType.dinner,
      price: 60, calories: 420, protein: 13, vegetarian: true,
      ingredients: [Ingredient('Spinach', '300 g'), Ingredient('Onion', '1/2'), Ingredient('Roti', '2'), Ingredient('Cooking oil', '1 tbsp')],
    ),
  ];

  static Dish byId(String id) => dishes.firstWhere((d) => d.id == id);

  static const days = [
    DayInfo('Monday', 'M', 7),
    DayInfo('Tuesday', 'T', 8),
    DayInfo('Wednesday', 'W', 9),
    DayInfo('Thursday', 'T', 10),
    DayInfo('Friday', 'F', 11),
    DayInfo('Saturday', 'S', 12),
    DayInfo('Sunday', 'S', 13),
  ];

  /// Breakfast, lunch and dinner for each day. No dish is used more than 2 times.
  static const _planIds = [
    ['b1', 'l1', 'd1'],
    ['b4', 'l3', 'd4'],
    ['b2', 'l2', 'd2'],
    ['b7', 'l5', 'd1'],
    ['b5', 'l6', 'd3'],
    ['b3', 'l7', 'd5'],
    ['b1', 'l8', 'd7'],
  ];

  /// A fresh copy of this week's plan (screens may change their copy).
  static List<DayPlan> weekPlan() => [
        for (var i = 0; i < days.length; i++)
          DayPlan(day: days[i], meals: _planIds[i].map(byId).toList()),
      ];

  /// Cost of the whole week for the family.
  static int planTotal(List<DayPlan> plan) =>
      plan.fold(0, (sum, day) => sum + day.pricePerPerson) * familySize;

  /// Days and meals where a dish appears in this week's plan.
  static List<String> wherePlanned(Dish dish) {
    final plan = weekPlan();
    return [
      for (final day in plan)
        if (day.meals.any((m) => m.id == dish.id)) '${day.day.name} ${dish.mealType.label.toLowerCase()}',
    ];
  }

  static List<ShoppingGroup> shoppingList() => [
        ShoppingGroup('Vegetables', [
          ShoppingItem('Onion', '2 kg', bought: true),
          ShoppingItem('Tomatoes', '1.5 kg', bought: true),
          ShoppingItem('Potatoes', '2 kg'),
          ShoppingItem('Spinach', '1 kg'),
          ShoppingItem('Mix sabzi', '1 kg'),
          ShoppingItem('Cauliflower', '1'),
        ]),
        ShoppingGroup('Grains and daal', [
          ShoppingItem('Atta', '5 kg', bought: true),
          ShoppingItem('Rice', '2 kg'),
          ShoppingItem('Chana daal', '1 kg'),
          ShoppingItem('Masoor daal', '500 g'),
          ShoppingItem('Rajma', '500 g'),
          ShoppingItem('Besan', '500 g'),
        ]),
        ShoppingGroup('Meat and dairy', [
          ShoppingItem('Chicken', '2.5 kg', bought: true),
          ShoppingItem('Chicken keema', '1 kg'),
          ShoppingItem('Eggs', '12'),
          ShoppingItem('Yogurt', '1 kg'),
          ShoppingItem('Milk', '3 L'),
        ]),
        ShoppingGroup('Pantry', [
          ShoppingItem('Cooking oil', '1 L'),
          ShoppingItem('Ghee', '500 g'),
          ShoppingItem('Tea leaves', '250 g'),
        ]),
      ];
}
