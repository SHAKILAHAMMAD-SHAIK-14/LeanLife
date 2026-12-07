//
//  NutritionModels.swift
//  LeanLife
//

import Foundation

enum MealType: String, Codable, CaseIterable, Identifiable, Sendable {
    case breakfast
    case lunch
    case dinner
    case snack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .lunch: return "Lunch"
        case .dinner: return "Dinner"
        case .snack: return "Snacks"
        }
    }

    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.stars.fill"
        case .snack: return "carrot.fill"
        }
    }
}

struct FoodEntry: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var name: String
    var servingDescription: String
    var mealType: MealType
    var calories: Int
    var proteinGrams: Double
    var carbsGrams: Double
    var fatGrams: Double
    var loggedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        servingDescription: String,
        mealType: MealType,
        calories: Int,
        proteinGrams: Double,
        carbsGrams: Double,
        fatGrams: Double,
        loggedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.servingDescription = servingDescription
        self.mealType = mealType
        self.calories = max(0, calories)
        self.proteinGrams = max(0, proteinGrams)
        self.carbsGrams = max(0, carbsGrams)
        self.fatGrams = max(0, fatGrams)
        self.loggedAt = loggedAt
    }
}

struct WaterLogEntry: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var amountMl: Int
    var loggedAt: Date

    init(id: UUID = UUID(), amountMl: Int, loggedAt: Date = Date()) {
        self.id = id
        self.amountMl = amountMl
        self.loggedAt = loggedAt
    }
}

struct FoodCatalogItem: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let servingDescription: String
    let calories: Int
    let proteinGrams: Double
    let carbsGrams: Double
    let fatGrams: Double
    let suggestedMeal: MealType
    let tags: [String]
}

struct DailyNutritionSummary: Hashable, Sendable {
    let date: Date
    let entries: [FoodEntry]

    var totalCalories: Int { entries.reduce(0) { $0 + $1.calories } }
    var totalProtein: Double { entries.reduce(0) { $0 + $1.proteinGrams } }
    var totalCarbs: Double { entries.reduce(0) { $0 + $1.carbsGrams } }
    var totalFat: Double { entries.reduce(0) { $0 + $1.fatGrams } }

    func entries(for meal: MealType) -> [FoodEntry] {
        entries.filter { $0.mealType == meal }
    }

    func calories(for meal: MealType) -> Int {
        entries(for: meal).reduce(0) { $0 + $1.calories }
    }
}

enum FoodCatalog {
    static let curatedItems: [FoodCatalogItem] = [
        FoodCatalogItem(id: "oats_berries", name: "Greek Yogurt & Berry Oat Bowl", servingDescription: "1 bowl (280 g)", calories: 340, proteinGrams: 24, carbsGrams: 44, fatGrams: 7, suggestedMeal: .breakfast, tags: ["High Protein", "Fiber"]),
        FoodCatalogItem(id: "avocado_egg_toast", name: "Eggs & Avocado Sourdough Toast", servingDescription: "2 slices", calories: 390, proteinGrams: 19, carbsGrams: 30, fatGrams: 21, suggestedMeal: .breakfast, tags: ["Balanced"]),
        FoodCatalogItem(id: "green_protein_smoothie", name: "Spinach Banana Protein Smoothie", servingDescription: "1 tall glass (400 ml)", calories: 285, proteinGrams: 26, carbsGrams: 33, fatGrams: 5, suggestedMeal: .breakfast, tags: ["Quick", "High Protein"]),
        FoodCatalogItem(id: "grilled_chicken_quinoa", name: "Grilled Chicken & Quinoa Greens Bowl", servingDescription: "1 bowl (380 g)", calories: 495, proteinGrams: 42, carbsGrams: 46, fatGrams: 14, suggestedMeal: .lunch, tags: ["High Protein", "Lean"]),
        FoodCatalogItem(id: "mediterranean_chickpea", name: "Mediterranean Chickpea & Feta Salad", servingDescription: "1 bowl (340 g)", calories: 410, proteinGrams: 16, carbsGrams: 48, fatGrams: 17, suggestedMeal: .lunch, tags: ["Vegetarian", "Mediterranean"]),
        FoodCatalogItem(id: "turkey_wrap", name: "Whole-Grain Turkey & Hummus Wrap", servingDescription: "1 wrap", calories: 375, proteinGrams: 29, carbsGrams: 38, fatGrams: 11, suggestedMeal: .lunch, tags: ["Quick"]),
        FoodCatalogItem(id: "salmon_broccoli", name: "Baked Herb Salmon & Roasted Broccoli", servingDescription: "1 plate (360 g)", calories: 520, proteinGrams: 39, carbsGrams: 24, fatGrams: 28, suggestedMeal: .dinner, tags: ["Omega-3", "Low Carb"]),
        FoodCatalogItem(id: "tofu_stir_fry", name: "Crispy Tofu & Edamame Brown Rice Stir-Fry", servingDescription: "1 bowl (400 g)", calories: 455, proteinGrams: 25, carbsGrams: 52, fatGrams: 15, suggestedMeal: .dinner, tags: ["Vegan", "Plant-Based"]),
        FoodCatalogItem(id: "lean_steak_sweet_potato", name: "Lean Sirloin & Sweet Potato Mash", servingDescription: "1 plate (380 g)", calories: 540, proteinGrams: 44, carbsGrams: 43, fatGrams: 19, suggestedMeal: .dinner, tags: ["High Protein"]),
        FoodCatalogItem(id: "apple_almonds", name: "Honeycrisp Apple & Raw Almonds", servingDescription: "1 apple + 20 g almonds", calories: 210, proteinGrams: 5, carbsGrams: 26, fatGrams: 11, suggestedMeal: .snack, tags: ["Whole Food"]),
        FoodCatalogItem(id: "cottage_cheese_berries", name: "Low-Fat Cottage Cheese & Blueberries", servingDescription: "150 g cup", calories: 165, proteinGrams: 18, carbsGrams: 14, fatGrams: 3, suggestedMeal: .snack, tags: ["High Protein"]),
        FoodCatalogItem(id: "roasted_edamame", name: "Sea-Salted Roasted Edamame", servingDescription: "1/2 cup (60 g)", calories: 140, proteinGrams: 14, carbsGrams: 10, fatGrams: 5, suggestedMeal: .snack, tags: ["Vegan", "Fiber"])
    ]
}
