import '../models/dish.dart';

/// The 30 starter dishes a new user gets (planned in Assignment 1).
/// They are copied into SQLite once, when the database is created. After that
/// the app only reads the database, and the user can edit or delete them.
/// Prices are my own estimates in rupees for 1 serving, December 2026.
const sampleDishes = <Dish>[
  // Breakfast
  Dish(
    name: 'Aloo paratha',
    side: 'chai',
    mealType: MealType.breakfast,
    price: 50,
    calories: 520,
    protein: 11,
    vegetarian: true,
    ingredients: [
      Ingredient('Atta', '100 g'),
      Ingredient('Potatoes', '1'),
      Ingredient('Ghee', '1 tbsp'),
      Ingredient('Milk', '1 cup'),
      Ingredient('Tea leaves', '1 tsp')
    ],
  ),
  Dish(
    name: 'Anda paratha',
    mealType: MealType.breakfast,
    price: 55,
    calories: 480,
    protein: 16,
    vegetarian: false,
    ingredients: [
      Ingredient('Atta', '100 g'),
      Ingredient('Eggs', '2'),
      Ingredient('Onion', '1/2'),
      Ingredient('Ghee', '1 tbsp')
    ],
  ),
  Dish(
    name: 'Halwa puri',
    mealType: MealType.breakfast,
    price: 90,
    calories: 650,
    protein: 12,
    vegetarian: true,
    ingredients: [
      Ingredient('Atta', '120 g'),
      Ingredient('Suji', '50 g'),
      Ingredient('Chickpeas', '80 g'),
      Ingredient('Cooking oil', '2 tbsp')
    ],
  ),
  Dish(
    name: 'Omelette',
    side: 'roti',
    mealType: MealType.breakfast,
    price: 45,
    calories: 390,
    protein: 18,
    vegetarian: false,
    ingredients: [
      Ingredient('Eggs', '2'),
      Ingredient('Onion', '1/2'),
      Ingredient('Tomatoes', '1/2'),
      Ingredient('Roti', '1')
    ],
  ),
  Dish(
    name: 'Daliya',
    side: 'milk',
    mealType: MealType.breakfast,
    price: 30,
    calories: 300,
    protein: 9,
    vegetarian: true,
    ingredients: [Ingredient('Daliya', '60 g'), Ingredient('Milk', '1 cup'), Ingredient('Sugar', '1 tsp')],
  ),
  Dish(
    name: 'Chana',
    side: 'naan',
    mealType: MealType.breakfast,
    price: 70,
    calories: 560,
    protein: 17,
    vegetarian: true,
    ingredients: [
      Ingredient('Chickpeas', '100 g'),
      Ingredient('Naan', '1'),
      Ingredient('Onion', '1/2'),
      Ingredient('Tomatoes', '1')
    ],
  ),
  Dish(
    name: 'Besan cheela',
    mealType: MealType.breakfast,
    price: 35,
    calories: 340,
    protein: 14,
    vegetarian: true,
    ingredients: [
      Ingredient('Besan', '70 g'),
      Ingredient('Onion', '1/2'),
      Ingredient('Green chilli', '1'),
      Ingredient('Cooking oil', '1 tsp')
    ],
  ),

  // Lunch
  Dish(
    name: 'Daal chawal',
    mealType: MealType.lunch,
    price: 60,
    calories: 610,
    protein: 19,
    vegetarian: true,
    ingredients: [
      Ingredient('Masoor daal', '60 g'),
      Ingredient('Rice', '100 g'),
      Ingredient('Onion', '1/2'),
      Ingredient('Cooking oil', '1 tbsp')
    ],
  ),
  Dish(
    name: 'Chana daal',
    side: 'roti',
    mealType: MealType.lunch,
    price: 55,
    calories: 520,
    protein: 19,
    vegetarian: true,
    ingredients: [
      Ingredient('Chana daal', '70 g'),
      Ingredient('Roti', '2'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Onion', '1/2')
    ],
  ),
  Dish(
    name: 'Aloo gobi',
    side: 'roti',
    mealType: MealType.lunch,
    price: 50,
    calories: 480,
    protein: 11,
    vegetarian: true,
    ingredients: [
      Ingredient('Potatoes', '1'),
      Ingredient('Cauliflower', '1/4'),
      Ingredient('Roti', '2'),
      Ingredient('Cooking oil', '1 tbsp')
    ],
  ),
  Dish(
    name: 'Bhindi',
    side: 'roti',
    mealType: MealType.lunch,
    price: 65,
    calories: 450,
    protein: 10,
    vegetarian: true,
    ingredients: [
      Ingredient('Bhindi', '200 g'),
      Ingredient('Onion', '1'),
      Ingredient('Roti', '2'),
      Ingredient('Cooking oil', '1 tbsp')
    ],
  ),
  Dish(
    name: 'Rajma chawal',
    mealType: MealType.lunch,
    price: 70,
    calories: 590,
    protein: 21,
    vegetarian: true,
    ingredients: [
      Ingredient('Rajma', '70 g'),
      Ingredient('Rice', '100 g'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Onion', '1/2')
    ],
  ),
  Dish(
    name: 'Kadhi pakora',
    side: 'chawal',
    mealType: MealType.lunch,
    price: 60,
    calories: 560,
    protein: 15,
    vegetarian: true,
    ingredients: [
      Ingredient('Yogurt', '200 g'),
      Ingredient('Besan', '50 g'),
      Ingredient('Rice', '100 g'),
      Ingredient('Onion', '1/2')
    ],
  ),
  Dish(
    name: 'Mix sabzi',
    side: 'roti',
    mealType: MealType.lunch,
    price: 55,
    calories: 430,
    protein: 10,
    vegetarian: true,
    ingredients: [Ingredient('Mix sabzi', '250 g'), Ingredient('Roti', '2'), Ingredient('Cooking oil', '1 tbsp')],
  ),
  Dish(
    name: 'Lobia',
    side: 'roti',
    mealType: MealType.lunch,
    price: 50,
    calories: 500,
    protein: 18,
    vegetarian: true,
    ingredients: [
      Ingredient('Lobia', '70 g'),
      Ingredient('Roti', '2'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Onion', '1/2')
    ],
  ),

  // Dinner
  Dish(
    name: 'Chicken karahi',
    side: 'roti',
    mealType: MealType.dinner,
    price: 140,
    calories: 720,
    protein: 38,
    vegetarian: false,
    ingredients: [
      Ingredient('Chicken', '200 g'),
      Ingredient('Tomatoes', '2'),
      Ingredient('Onion', '1'),
      Ingredient('Cooking oil', '2 tbsp'),
      Ingredient('Roti', '2')
    ],
  ),
  Dish(
    name: 'Chicken pulao',
    mealType: MealType.dinner,
    price: 120,
    calories: 680,
    protein: 30,
    vegetarian: false,
    ingredients: [
      Ingredient('Chicken', '150 g'),
      Ingredient('Rice', '120 g'),
      Ingredient('Onion', '1'),
      Ingredient('Yogurt', '50 g')
    ],
  ),
  Dish(
    name: 'Chicken keema',
    side: 'roti',
    mealType: MealType.dinner,
    price: 130,
    calories: 640,
    protein: 29,
    vegetarian: false,
    ingredients: [
      Ingredient('Chicken keema', '150 g'),
      Ingredient('Peas', '50 g'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Roti', '2')
    ],
  ),
  Dish(
    name: 'Daal mash',
    side: 'roti',
    mealType: MealType.dinner,
    price: 70,
    calories: 540,
    protein: 22,
    vegetarian: true,
    ingredients: [
      Ingredient('Daal mash', '70 g'),
      Ingredient('Ghee', '1 tbsp'),
      Ingredient('Onion', '1/2'),
      Ingredient('Roti', '2')
    ],
  ),
  Dish(
    name: 'Shami kabab',
    side: 'roti',
    mealType: MealType.dinner,
    price: 110,
    calories: 600,
    protein: 27,
    vegetarian: false,
    ingredients: [
      Ingredient('Chicken', '120 g'),
      Ingredient('Chana daal', '40 g'),
      Ingredient('Eggs', '1'),
      Ingredient('Roti', '2')
    ],
  ),
  Dish(
    name: 'Fish curry',
    side: 'chawal',
    mealType: MealType.dinner,
    price: 150,
    calories: 620,
    protein: 34,
    vegetarian: false,
    ingredients: [
      Ingredient('Fish', '200 g'),
      Ingredient('Rice', '100 g'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Onion', '1')
    ],
  ),
  Dish(
    name: 'Palak',
    side: 'roti',
    mealType: MealType.dinner,
    price: 60,
    calories: 420,
    protein: 13,
    vegetarian: true,
    ingredients: [
      Ingredient('Spinach', '300 g'),
      Ingredient('Onion', '1/2'),
      Ingredient('Roti', '2'),
      Ingredient('Cooking oil', '1 tbsp')
    ],
  ),

  // Added in Assignment 3
  Dish(
    name: 'Aloo puri',
    mealType: MealType.breakfast,
    price: 60,
    calories: 580,
    protein: 10,
    vegetarian: true,
    ingredients: [Ingredient('Atta', '100 g'), Ingredient('Potatoes', '1'), Ingredient('Cooking oil', '2 tbsp')],
  ),
  Dish(
    name: 'Khagina',
    side: 'paratha',
    mealType: MealType.breakfast,
    price: 65,
    calories: 530,
    protein: 17,
    vegetarian: false,
    ingredients: [
      Ingredient('Eggs', '2'),
      Ingredient('Atta', '100 g'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Ghee', '1 tbsp')
    ],
  ),
  Dish(
    name: 'Chicken biryani',
    mealType: MealType.lunch,
    price: 130,
    calories: 750,
    protein: 32,
    vegetarian: false,
    ingredients: [
      Ingredient('Chicken', '150 g'),
      Ingredient('Rice', '130 g'),
      Ingredient('Yogurt', '50 g'),
      Ingredient('Onion', '1')
    ],
  ),
  Dish(
    name: 'Aloo matar',
    side: 'roti',
    mealType: MealType.lunch,
    price: 60,
    calories: 490,
    protein: 13,
    vegetarian: true,
    ingredients: [
      Ingredient('Potatoes', '1'),
      Ingredient('Peas', '100 g'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Roti', '2')
    ],
  ),
  Dish(
    name: 'Beef nihari',
    side: 'naan',
    mealType: MealType.dinner,
    price: 190,
    calories: 850,
    protein: 42,
    vegetarian: false,
    ingredients: [
      Ingredient('Beef', '200 g'),
      Ingredient('Naan', '1'),
      Ingredient('Ghee', '1 tbsp'),
      Ingredient('Onion', '1')
    ],
  ),
  Dish(
    name: 'Aloo gosht',
    side: 'roti',
    mealType: MealType.dinner,
    price: 170,
    calories: 700,
    protein: 35,
    vegetarian: false,
    ingredients: [
      Ingredient('Beef', '150 g'),
      Ingredient('Potatoes', '1'),
      Ingredient('Onion', '1'),
      Ingredient('Roti', '2')
    ],
  ),
  Dish(
    name: 'Anda curry',
    side: 'chawal',
    mealType: MealType.dinner,
    price: 75,
    calories: 580,
    protein: 20,
    vegetarian: false,
    ingredients: [
      Ingredient('Eggs', '2'),
      Ingredient('Rice', '100 g'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Onion', '1')
    ],
  ),
  Dish(
    name: 'Baingan bharta',
    side: 'roti',
    mealType: MealType.dinner,
    price: 60,
    calories: 430,
    protein: 11,
    vegetarian: true,
    ingredients: [
      Ingredient('Baingan', '250 g'),
      Ingredient('Tomatoes', '1'),
      Ingredient('Onion', '1'),
      Ingredient('Roti', '2')
    ],
  ),
];
