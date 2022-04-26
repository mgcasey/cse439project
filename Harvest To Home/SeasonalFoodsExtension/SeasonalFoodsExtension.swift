//
//  SeasonalFoodsExtension.swift
//  SeasonalFoodsExtension
//
//  Created by Michael Casey on 4/12/22.
//

import Foundation
import WidgetKit
import SwiftUI
import Intents
import Firebase
import Combine

struct Provider: IntentTimelineProvider {
    
    static var hasFetchedSeasonalFoodData: Bool = false
    static var seasonalFoods: [String] = []
    static var dailyRecipes: [RecipeAPIResults] = [RecipeAPIResults]()
    static var randomRecipe: [RecipeAPIResults] = [RecipeAPIResults]()
    static var recipeImage: UIImage = UIImage(named:"BlankImage")!
    static var recipeDetails: RecipeDetails? = nil
    static var recipeDeepLink: URL?
    
    let firebase = FirebaseFunctions()
    let recipeAPI = RecipeAPIFunctions()
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: ConfigurationIntent(), state: .missouri, foods: [], recipes: [RecipeAPIResults](), recipeImage: UIImage(named:"BlankImage")!, recipeDetails: nil, recipeDeepLink: nil )
    }

    func getSnapshot(for configuration: ConfigurationIntent, in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        
        let entry: SimpleEntry
        
        if context.isPreview && !Provider.hasFetchedSeasonalFoodData {
            entry = SimpleEntry(date: Date(),configuration: configuration, state: .unknown, foods: [], recipes: [RecipeAPIResults](), recipeImage: UIImage(named:"BlankImage")!, recipeDetails: nil, recipeDeepLink: nil)
        } else {
            
            entry = SimpleEntry(date: Date(),configuration: configuration, state: .missouri, foods: Provider.seasonalFoods, recipes: Provider.randomRecipe, recipeImage: Provider.recipeImage, recipeDetails: Provider.recipeDetails, recipeDeepLink: Provider.recipeDeepLink)
            
        }
        
        completion(entry)
        

    }
    // code stub adapted from https://gits.id/blog/ios-build-recipe-app-widget-extensions-swiftui/
    
    
    /// Sets the Provider's randomRecipe based on random Int in the range of the number of daily recipes.
    func setRandomRecipe(completion: @escaping (_ success: RecipeDetails?) -> Void) {
//    func setRandomRecipe() {
        guard !(Provider.dailyRecipes.isEmpty) else { return }

        let randomIndex = Int.random(in: 0..<Provider.dailyRecipes.count)
        Provider.randomRecipe = [Provider.dailyRecipes[randomIndex]]
        
        Provider.recipeDetails = self.recipeAPI.fetchDetailedRecipeInfo(forRecipeId: Provider.randomRecipe[0].id)
        
        completion(Provider.recipeDetails)
        
    }

    func getTimeline(for configuration: ConfigurationIntent, in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        
        // https://stackoverflow.com/questions/64220533/ios-14-widget-auto-refresh-every-day
        // Updating widget every day
        let now = Date()
        let state = configuration.state
        let currentMonth = Calendar.current.component(.month, from: now)
        
        let nextUpdate = Calendar.autoupdatingCurrent.date(byAdding: .day, value: 1, to: Calendar.autoupdatingCurrent.startOfDay(for: Date()))!
        
        // getting foods in season
        firebase.getFoodsInSeason(forState: state.stringValue, currentMonth: currentMonth, completion: {foods in
            
            DispatchQueue.global(qos: .userInitiated).async {
                // fetching recipes
                Provider.dailyRecipes = recipeAPI.fetchRecipesData(forFoodsInSeason: foods, numberOfRecipes: 5) ?? [RecipeAPIResults]()
                
            
                
                DispatchQueue.main.async {
                    
                    // setting random recipe
                    setRandomRecipe(completion: { details in
                        var recipeImage: UIImage
                        var imageData: Data?
                        // checking that random recipe isn't empty. If it is, set image to BlankImage
                        if Provider.randomRecipe.isEmpty {
                            recipeImage = UIImage(named:"BlankImage")!
                        } else {
                            // getting UIImage to display in widget
                            guard let url = URL(string: Provider.randomRecipe[0].image) else { return }
                            let data = try? Data(contentsOf: url)
                            if let image = data {
                                recipeImage = UIImage(data:image)!
                                imageData = image
                            } else {
                                recipeImage = UIImage(named:"BlankImage")!

                            }
                        }

                        Provider.hasFetchedSeasonalFoodData = true
                        Provider.recipeDeepLink = URL(string: "recipe://\((Provider.randomRecipe[0].title ).addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? (Provider.randomRecipe[0].title ).filter { $0.isWhitespace })")
                        
//                        FoodInfo.sharedInstance.widgetRecipe = RecipeForWidget(apiResults: Provider.randomRecipe[0], image: recipeImage, recipeDetails: details, deeplink: Provider.recipeDeepLink)
                        
                        let widgetRecipe = RecipeForWidget(apiResults: Provider.randomRecipe[0], image: imageData, recipeDetails: details, deeplink: Provider.recipeDeepLink)
                        
                        // https://cocoacasts.com/ud-5-how-to-store-a-custom-object-in-user-defaults-in-swift
                        do {
                            // Create JSON Encoder
                            let encoder = JSONEncoder()

                            // Encode Recipe
                            let data = try encoder.encode(widgetRecipe)

                            // Write/Set Data
                            if let groupDefaults = UserDefaults(suiteName: "group.com.harvesttohome.harvesttohome") {
                                groupDefaults.set(data, forKey: "widgetRecipe")
                            }

                        } catch {
                            print("Unable to Encode Widget (\(error))")
                        }
                        

                        let entries = [SimpleEntry(date: now, configuration: configuration, state: state, foods: foods, recipes: Provider.randomRecipe, recipeImage: recipeImage, recipeDetails: details, recipeDeepLink: Provider.recipeDeepLink)]

                        completion(Timeline(entries: entries, policy: .after(nextUpdate)))
                    })
                    
                }
            }
            
            
        })
        
    

    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationIntent
    let state: StatesForWidget
    let foods: [String]
    let recipes: [RecipeAPIResults]
    let recipeImage: UIImage
    let recipeDetails: RecipeDetails?
    let recipeDeepLink: URL?
}

struct SeasonalFoodsExtensionEntryView : View {
    var entry: Provider.Entry
    
    @Environment (\.widgetFamily) var family: WidgetFamily
    
    
    @ViewBuilder
    var body: some View {
        switch family {
        case .systemSmall:
            DailyRecipeWidgetSmallView(entry: entry)
        case .systemMedium:
            DailyRecipeWidgetMediumView(entry: entry)
        case .systemLarge:
            DailyRecipeWidgetLargeView(entry: entry)
        case .systemExtraLarge:
            DailyRecipeWidgetLargeView(entry: entry)
        @unknown default:
            EmptyView()
        }
    }
}

// Code stub adapted from
struct DailyRecipeWidgetSmallView: View {
    
    var entry: Provider.Entry
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(.white)
            VStack(alignment: .leading) {

                if entry.recipes.count == 0 {
                    Image("BlankImage")
                        .resizable()
                        .scaledToFill()
                        .frame(height: 64)
                        .cornerRadius(10)
                        .clipped()
                    
                    Text("Recipe")
                        .font(.system(size: 10, weight: .regular, design: .default))
                    
                    Text("Recipe Title")
                        .font(.system(size: 12, weight: .semibold, design: .default))
                        .multilineTextAlignment(.leading)
                    
                } else {
                    Image(uiImage: entry.recipeImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 64)
                        .cornerRadius(10)
                        .clipped()
                    
                    Text(entry.recipes[0].usedIngredients[0].name?.capitalized ?? "")
                        .font(.system(size: 10, weight: .regular, design: .default))

                    Text(entry.recipes[0].title)
                        .font(.system(size: 12, weight: .semibold, design: .default))
                        .multilineTextAlignment(.leading)
                }

            }
            .padding()
        }
        .widgetURL(entry.recipeDeepLink)
    }
}

struct DailyRecipeWidgetMediumView: View {
    
    var entry: Provider.Entry
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(.white)
            GeometryReader { geometry in
                HStack(alignment: .top) {
                    
                    if entry.recipes.count == 0 {
                        Image("BlankImage")
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.height)
                            .cornerRadius(10)
                            .clipped()
                        
                        Text("Recipe")
                            .font(.system(size: 10, weight: .regular, design: .default))
                        
                        Text("Recipe Title")
                            .font(.system(size: 12, weight: .semibold, design: .default))
                            .multilineTextAlignment(.leading)
                    } else {
                        Image(uiImage: entry.recipeImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.height)
                            .cornerRadius(10)
                            .clipped()
                    
                        VStack(alignment: .leading) {
                            
                            Text(entry.recipes[0].title)
                                .font(.system(size: 14, weight: .semibold, design: .default))
                                .multilineTextAlignment(.leading)
                            
                            if let details = entry.recipeDetails  {
                                Text("\(details.readyInMinutes) mins • \(details.servings) servings")
                                    .font(.system(size: 12, weight: .regular, design: .default))
                            }
                            
                            (Text("Seasonal Ingredients: ").fontWeight(.bold) + Text("\(entry.recipes[0].usedIngredients[0].name?.capitalized ?? "")"))
                                .font(.system(size: 12, weight: .regular, design: .default))
                                .padding(.top, 2)

                            if let extendedIngredients = entry.recipeDetails?.extendedIngredients {
                                let array: [String] = extendedIngredients.map({
                                    $0.name ?? ""
                                })
                                let joinedString  = array.joined(separator: "; ")
                                (Text("Other Ingredients: ").fontWeight(.bold) + Text("\(joinedString)"))
                                    .font(.system(size: 12, weight: .regular, design: .default))
                                    .padding(.top, 1)
                            }
                            
                        }
                    }
                    
                }
            }
            .padding()
        }
        .widgetURL(entry.recipeDeepLink)
        
    }
}


struct DailyRecipeWidgetLargeView: View {
    
    var entry: Provider.Entry
    
    var body: some View {
        
        ZStack(alignment: .top) {
            Color(.white)
            GeometryReader { geometry in
                VStack(alignment: .leading) {
                    
                    if entry.recipes.count == 0 {
                        Image("BlankImage")
                            .resizable()
                            .scaledToFill()
                            .frame(height: geometry.size.width/2)
                            .cornerRadius(10)
                            .clipped()
                        
                        Text("Recipe")
                            .font(.system(size: 10, weight: .regular, design: .default))
                        
                        Text("Recipe Title")
                            .font(.system(size: 12, weight: .semibold, design: .default))
                            .multilineTextAlignment(.leading)
                    } else {
                        
                        Text(entry.recipes[0].title)
                            .font(.system(size: 16, weight: .semibold, design: .default))
                            .multilineTextAlignment(.leading)
                        
                        
                        Image(uiImage: entry.recipeImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: geometry.size.width/2)
                            .cornerRadius(10)
                            .clipped()
                        
                            
                        VStack(alignment: .leading, spacing: 2) {
                            if let details = entry.recipeDetails  {
                                HStack(alignment: .top, spacing: 2) {
                                    Text("Ready in: ")
                                        .font(.system(size: 12, weight: .semibold, design: .default))
                                        .fontWeight(.semibold)
                                    Text("\(details.readyInMinutes) mins")
                                        .font(.system(size: 12, weight: .regular, design: .default))
                                    
                                    HStack(alignment: .top, spacing: 2) {
                                        Text("Serves: ")
                                            .font(.system(size: 12, weight: .semibold, design: .default))
                                            .fontWeight(.semibold)
                                        Text("\(details.servings)")
                                            .font(.system(size: 12, weight: .regular, design: .default))
                                    }
                                }
                            }
                            
                            
                        }

                        // ingredients string
                        let array: [String] = entry.recipes[0].usedIngredients.map({
                            $0.name ?? ""
                        })
                        let ingredients  = array.joined(separator: "; ")
                                            
                        (Text("Seasonal Ingredients: ").fontWeight(.bold) + Text("\(ingredients)"))
                            .font(.system(size: 12, weight: .regular, design: .default))
                            .padding(.top, 2)
                        
                        // instruction string
                        if let instructions = entry.recipeDetails?.analyzedInstructions?[0].steps  {
                            
                            if instructions.count >= 2 {
                                let stepArray = [instructions[0].step, instructions[1].step]
                                let steps = (stepArray).joined(separator: " • ")
                                (Text("Instructions: ").fontWeight(.bold) + Text("\(steps)"))
                                    .font(.system(size: 12, weight: .regular, design: .default))
                                    .padding(.top, 2)
                            }
                            
                        }
                        
                        
                    }
                    
                    
                }
            }
            .padding()
        }
        .widgetURL(entry.recipeDeepLink)
      
    }
}


@main
struct SeasonalFoodsExtension: Widget {
    
    init() {
        FirebaseApp.configure()
    }
    
    
    let kind: String = "SeasonalFoodsExtension"

    var body: some WidgetConfiguration {
        IntentConfiguration(kind: kind, intent: ConfigurationIntent.self, provider: Provider()) { entry in
            SeasonalFoodsExtensionEntryView(entry: entry)
        }
        .configurationDisplayName("Seasonal Foods")
        .description("Displays foods currently in season.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
    
    

}


