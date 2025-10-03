class User {
  final int id;
  final String email;
  final String? fullName;
  final int? age;
  final double? weight;
  final int? height;
  final String? gender;
  final String? goal;
  final String? activityLevel;
  final bool subscriptionActive;
  
  // Добавляем недостающие поля
  final String? allergies;
  final String? dietaryRestrictions;
  final String? dislikedFoods;
  final String? city;
  final double? latitude;
  final double? longitude;

  User({
    required this.id,
    required this.email,
    this.fullName,
    this.age,
    this.weight,
    this.height,
    this.gender,
    this.goal,
    this.activityLevel,
    this.subscriptionActive = false,
    // Добавляем в конструктор
    this.allergies,
    this.dietaryRestrictions,
    this.dislikedFoods,
    this.city,
    this.latitude,
    this.longitude,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      age: json['age'],
      weight: json['weight']?.toDouble(),
      height: json['height'],
      gender: json['gender'],
      goal: json['goal'],
      activityLevel: json['activity_level'],
      subscriptionActive: json['subscription_active'] ?? false,
      // Добавляем в fromJson
      allergies: json['allergies'],
      dietaryRestrictions: json['dietary_restrictions'],
      dislikedFoods: json['disliked_foods'],
      city: json['city'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'age': age,
      'weight': weight,
      'height': height,
      'gender': gender,
      'goal': goal,
      'activity_level': activityLevel,
      'subscription_active': subscriptionActive,
      // Добавляем в toJson
      'allergies': allergies,
      'dietary_restrictions': dietaryRestrictions,
      'disliked_foods': dislikedFoods,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  // Метод для создания копии с изменениями
  User copyWith({
    int? id,
    String? email,
    String? fullName,
    int? age,
    double? weight,
    int? height,
    String? gender,
    String? goal,
    String? activityLevel,
    bool? subscriptionActive,
    String? allergies,
    String? dietaryRestrictions,
    String? dislikedFoods,
    String? city,
    double? latitude,
    double? longitude,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      gender: gender ?? this.gender,
      goal: goal ?? this.goal,
      activityLevel: activityLevel ?? this.activityLevel,
      subscriptionActive: subscriptionActive ?? this.subscriptionActive,
      allergies: allergies ?? this.allergies,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      dislikedFoods: dislikedFoods ?? this.dislikedFoods,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}