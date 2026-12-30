// FoodSafety.swift — general food guidance reference.
//
// Conservative, commonly published general information only. Guidance
// differs between countries and changes over time, and individual
// circumstances vary — every entry therefore points the user back to
// local guidance and their own doctor or midwife. Nothing here is a
// medical claim about a specific person or product, and the wording
// deliberately avoids absolutes ("commonly considered…", "generally…").

import Foundation

struct FoodItem: Identifiable, Equatable {
    enum Guidance: String, CaseIterable, Identifiable {
        case commonlyConsideredSafe
        case useCaution
        case generallyAvoid

        var id: String { rawValue }

        var label: String {
            switch self {
            case .commonlyConsideredSafe: return "Commonly considered safe"
            case .useCaution: return "Use caution"
            case .generallyAvoid: return "Generally avoid"
            }
        }

        var systemImage: String {
            switch self {
            case .commonlyConsideredSafe: return "checkmark.circle"
            case .useCaution: return "exclamationmark.circle"
            case .generallyAvoid: return "xmark.circle"
            }
        }
    }

    var name: String
    var guidance: Guidance
    var detail: String

    var id: String { name }
}

enum FoodSafety {

    /// Shared closing line so no entry reads as a standalone medical claim.
    private static let check = "Check local guidance or ask your doctor or midwife if unsure."

    static let all: [FoodItem] = [
        FoodItem(name: "Alcohol",
                 guidance: .generallyAvoid,
                 detail: "Health authorities commonly advise avoiding alcohol entirely in pregnancy, as no safe amount has been established. \(check)"),
        FoodItem(name: "Caffeine (coffee, tea, energy drinks)",
                 guidance: .useCaution,
                 detail: "Many guidelines suggest limiting total caffeine in pregnancy rather than cutting it out completely; limits vary by country. \(check)"),
        FoodItem(name: "Pasteurized milk and yogurt",
                 guidance: .commonlyConsideredSafe,
                 detail: "Pasteurized dairy is commonly considered safe and is a usual source of calcium. \(check)"),
        FoodItem(name: "Hard cheeses (e.g. cheddar, parmesan)",
                 guidance: .commonlyConsideredSafe,
                 detail: "Hard cheeses are commonly considered safe, including most made with unpasteurized milk, because of their low moisture. \(check)"),
        FoodItem(name: "Soft mould-ripened cheeses (e.g. brie, camembert)",
                 guidance: .useCaution,
                 detail: "Guidance varies: some countries advise avoiding these unless cooked until steaming, due to listeria risk. \(check)"),
        FoodItem(name: "Unpasteurized (raw) milk and cheese",
                 guidance: .generallyAvoid,
                 detail: "Raw milk products are generally advised against in pregnancy because they can carry listeria and other bacteria. \(check)"),
        FoodItem(name: "Soft-serve ice cream",
                 guidance: .useCaution,
                 detail: "Some guidance advises caution with soft-serve machines, where hygiene can vary; packaged ice cream is usually treated differently. \(check)"),
        FoodItem(name: "Raw or undercooked eggs",
                 guidance: .useCaution,
                 detail: "Advice depends on local egg safety schemes; thoroughly cooked eggs are commonly considered safe. \(check)"),
        FoodItem(name: "Thoroughly cooked meat and poultry",
                 guidance: .commonlyConsideredSafe,
                 detail: "Meat and poultry cooked through with no pink meat are commonly considered safe. \(check)"),
        FoodItem(name: "Raw or undercooked meat",
                 guidance: .generallyAvoid,
                 detail: "Raw and undercooked meat is generally advised against because of toxoplasmosis and bacterial risks. \(check)"),
        FoodItem(name: "Deli / cold sliced meats",
                 guidance: .useCaution,
                 detail: "Some guidelines suggest heating deli meats until steaming, or avoiding them, due to listeria risk; others do not. \(check)"),
        FoodItem(name: "Cured meats (e.g. salami, prosciutto)",
                 guidance: .useCaution,
                 detail: "Cured meats are not cooked, so guidance varies; freezing first is suggested in some countries. \(check)"),
        FoodItem(name: "Liver and liver products (e.g. pâté)",
                 guidance: .generallyAvoid,
                 detail: "Liver is very high in vitamin A, and many guidelines advise avoiding it and liver pâté in pregnancy. \(check)"),
        FoodItem(name: "Raw fish and sushi",
                 guidance: .generallyAvoid,
                 detail: "Raw fish is generally advised against in many countries; rules for previously frozen sushi fish vary. \(check)"),
        FoodItem(name: "High-mercury fish (e.g. shark, swordfish, marlin)",
                 guidance: .generallyAvoid,
                 detail: "Large predatory fish high in mercury are generally advised against in pregnancy. \(check)"),
        FoodItem(name: "Oily fish (e.g. salmon, sardines)",
                 guidance: .useCaution,
                 detail: "Cooked oily fish is often encouraged in moderation, with weekly limits suggested in many guidelines. \(check)"),
        FoodItem(name: "Canned tuna",
                 guidance: .useCaution,
                 detail: "Many guidelines suggest limiting canned tuna because of mercury, while treating it differently from fresh tuna. \(check)"),
        FoodItem(name: "Cooked shellfish (e.g. prawns, mussels)",
                 guidance: .useCaution,
                 detail: "Shellfish cooked thoroughly is commonly considered safe; raw shellfish is generally advised against. \(check)"),
        FoodItem(name: "Smoked fish (e.g. smoked salmon)",
                 guidance: .useCaution,
                 detail: "Cold-smoked fish guidance varies by country because of listeria risk; cooking it through changes the advice. \(check)"),
        FoodItem(name: "Washed fruit and vegetables",
                 guidance: .commonlyConsideredSafe,
                 detail: "Fruit, vegetables and salads washed well are commonly considered safe and encouraged. \(check)"),
        FoodItem(name: "Unwashed produce and pre-packed salads",
                 guidance: .useCaution,
                 detail: "Washing produce is commonly advised to reduce soil-borne infection risks; some guidance adds caution for pre-packed salads. \(check)"),
        FoodItem(name: "Raw sprouted seeds (e.g. bean sprouts)",
                 guidance: .generallyAvoid,
                 detail: "Raw sprouts are generally advised against unless cooked through, because of bacterial risk. \(check)"),
        FoodItem(name: "Nuts and peanut butter",
                 guidance: .commonlyConsideredSafe,
                 detail: "Nuts are commonly considered safe in pregnancy unless you have an allergy yourself. \(check)"),
        FoodItem(name: "Herbal teas and supplements",
                 guidance: .useCaution,
                 detail: "Evidence for many herbal products in pregnancy is limited, so guidance tends toward caution. \(check)"),
        FoodItem(name: "Liquorice",
                 guidance: .useCaution,
                 detail: "Large amounts of liquorice are commonly advised against in pregnancy in several guidelines. \(check)"),
        FoodItem(name: "Leftover rice",
                 guidance: .useCaution,
                 detail: "Cooked rice left at room temperature can grow bacteria; cooling quickly, refrigerating, and reheating once until steaming is commonly advised. \(check)"),
        FoodItem(name: "Unpasteurized juice and smoothies",
                 guidance: .generallyAvoid,
                 detail: "Fresh juices that are not pasteurized are generally advised against because they can carry harmful bacteria. \(check)"),
        FoodItem(name: "Game meat (e.g. venison, pheasant)",
                 guidance: .useCaution,
                 detail: "Game shot with lead ammunition can contain lead fragments, so some guidelines suggest limiting it. \(check)"),
    ]

    /// Case-insensitive substring search over name and detail.
    /// An empty query returns the full list.
    static func search(_ query: String) -> [FoodItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return all }
        return all.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed)
                || $0.detail.localizedCaseInsensitiveContains(trimmed)
        }
    }
}
