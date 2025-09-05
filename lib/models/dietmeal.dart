class DietMeal {
  final String mealType;
  final String description;
  final bool status;

  DietMeal({
    required this.mealType,
    required this.description,
    required this.status,
  });

  factory DietMeal.fromJson(Map<String, dynamic> json) {
    return DietMeal(
      mealType: json['meal_type'],
      description: json['description'],
      status: json['status'] ?? false,
    );
  }
}
