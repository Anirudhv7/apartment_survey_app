class Apartment {
  final String block;
  final int doorNumber;
  final String status;
  final String? interests;
  final String? job;
  final String? foodPreferences;
  final String foodSubscriptionStatus;
  final String? foodSubscriptionFrequency;

  Map<String, dynamic> toMap() {
    return {
      "block": block,
      "doorNumber": doorNumber,
      "status": status,
      "interests": interests,
      "job": job,
      "foodPreferences": foodPreferences,
      "foodSubscriptionStatus": foodSubscriptionStatus,
      "foodSubscriptionFrequency": foodSubscriptionFrequency,
    };
  }

  factory Apartment.fromMap(Map<String, dynamic> data) {
    return Apartment(
      block: data["block"] as String,
      doorNumber: data["doorNumber"] as int,
      status: data["status"] as String,
      interests: data["interests"] as String?,
      job: data["job"] as String?,
      foodPreferences: data["foodPreferences"] as String?,
      foodSubscriptionFrequency: data["foodSubscriptionFrequency"] as String?,
      foodSubscriptionStatus:
          data["foodSubscriptionStatus"] as String? ?? "no_answer",
    );
  }

  Apartment({
    required this.block,
    required this.doorNumber,
    required this.status,
    this.interests,
    this.job,
    this.foodPreferences,
    this.foodSubscriptionStatus = "no_answer",
    this.foodSubscriptionFrequency,
  });
}
