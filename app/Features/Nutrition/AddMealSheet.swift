//
//  AddMealSheet.swift
//  LeanLife
//

import SwiftUI

struct AddMealSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedMeal: MealType
    @State private var selectedTab: EntryMode = .library
    @State private var searchText: String = ""

    @State private var customName: String = ""
    @State private var customServing: String = "1 serving"
    @State private var customCalories: String = ""
    @State private var customProtein: String = ""
    @State private var customCarbs: String = ""
    @State private var customFat: String = ""
    @State private var errorMessage: String?

    let targetDate: Date

    private enum EntryMode: String, CaseIterable, Identifiable {
        case library = "Quick Library"
        case custom = "Custom Entry"
        var id: String { rawValue }
    }

    init(initialMeal: MealType, targetDate: Date = Date()) {
        _selectedMeal = State(initialValue: initialMeal)
        self.targetDate = targetDate
    }

    private var filteredCatalog: [FoodCatalogItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let sorted = FoodCatalog.curatedItems.sorted { ($0.suggestedMeal == selectedMeal ? 0 : 1) < ($1.suggestedMeal == selectedMeal ? 0 : 1) }
        guard !query.isEmpty else { return sorted }
        return sorted.filter {
            $0.name.lowercased().contains(query) || $0.tags.contains { $0.lowercased().contains(query) }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: LeanLifeTheme.Spacing.md) {
                Picker("Meal", selection: $selectedMeal) {
                    ForEach(MealType.allCases) { meal in
                        Text(meal.title).tag(meal)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, LeanLifeTheme.Spacing.md)

                Picker("Mode", selection: $selectedTab) {
                    ForEach(EntryMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, LeanLifeTheme.Spacing.md)

                if let errorMessage {
                    StatusBannerView(style: .error, message: errorMessage) {
                        self.errorMessage = nil
                    }
                    .padding(.horizontal, LeanLifeTheme.Spacing.md)
                }

                if selectedTab == .library {
                    libraryList
                } else {
                    customForm
                }
            }
            .leanLifeScreenBackground()
            .navigationTitle("Log Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var libraryList: some View {
        List {
            ForEach(filteredCatalog) { item in
                Button {
                    Task { await addCatalogItem(item) }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name)
                                .font(LeanLifeTheme.Typography.cardTitle())
                                .foregroundStyle(LeanLifeTheme.Colors.textPrimary)
                            Text("\(item.servingDescription) • P \(Int(item.proteinGrams))g • C \(Int(item.carbsGrams))g • F \(Int(item.fatGrams))g")
                                .font(.caption)
                                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(item.calories)")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(LeanLifeTheme.Colors.forestGreen)
                            Text("kcal")
                                .font(.caption2)
                                .foregroundStyle(LeanLifeTheme.Colors.textSecondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search healthy foods...")
        .listStyle(.insetGrouped)
    }

    private var customForm: some View {
        ScrollView {
            VStack(spacing: LeanLifeTheme.Spacing.md) {
                LeanLifeTextField(
                    title: "Food or Meal Name",
                    placeholder: "e.g. Grilled Salmon Bowl",
                    text: $customName,
                    systemImage: "fork.knife"
                )
                LeanLifeTextField(
                    title: "Serving Size",
                    placeholder: "1 bowl (350 g)",
                    text: $customServing,
                    systemImage: "scalemass"
                )
                LeanLifeTextField(
                    title: "Calories (kcal)",
                    placeholder: "450",
                    text: $customCalories,
                    systemImage: "flame.fill",
                    keyboardType: .numberPad
                )

                HStack(spacing: LeanLifeTheme.Spacing.sm) {
                    LeanLifeTextField(
                        title: "Protein (g)",
                        placeholder: "32",
                        text: $customProtein,
                        systemImage: "p.circle.fill",
                        keyboardType: .decimalPad
                    )
                    LeanLifeTextField(
                        title: "Carbs (g)",
                        placeholder: "40",
                        text: $customCarbs,
                        systemImage: "c.circle.fill",
                        keyboardType: .decimalPad
                    )
                    LeanLifeTextField(
                        title: "Fat (g)",
                        placeholder: "14",
                        text: $customFat,
                        systemImage: "f.circle.fill",
                        keyboardType: .decimalPad
                    )
                }

                PrimaryForestButton(title: "Add to \(selectedMeal.title)", systemImage: "plus") {
                    Task { await addCustomFood() }
                }
                .padding(.top, LeanLifeTheme.Spacing.xs)
            }
            .padding(LeanLifeTheme.Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func addCatalogItem(_ item: FoodCatalogItem) async {
        let entry = FoodEntry(
            name: item.name,
            servingDescription: item.servingDescription,
            mealType: selectedMeal,
            calories: item.calories,
            proteinGrams: item.proteinGrams,
            carbsGrams: item.carbsGrams,
            fatGrams: item.fatGrams,
            loggedAt: targetDate
        )
        do {
            try await appState.addFoodEntry(entry)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func addCustomFood() async {
        errorMessage = nil
        guard let calories = Int(customCalories), calories > 0 else {
            errorMessage = "Please enter valid calories greater than 0."
            return
        }
        let entry = FoodEntry(
            name: customName.trimmingCharacters(in: .whitespacesAndNewlines),
            servingDescription: customServing.isEmpty ? "1 serving" : customServing,
            mealType: selectedMeal,
            calories: calories,
            proteinGrams: Double(customProtein) ?? 0,
            carbsGrams: Double(customCarbs) ?? 0,
            fatGrams: Double(customFat) ?? 0,
            loggedAt: targetDate
        )
        do {
            try await appState.addFoodEntry(entry)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
