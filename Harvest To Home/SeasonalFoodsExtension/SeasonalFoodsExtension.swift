//
//  SeasonalFoodsExtension.swift
//  SeasonalFoodsExtension
//
//  Created by Michael Casey on 4/12/22.
//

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
    
    let firebase = FirebaseFunctions()
    let recipeAPI = RecipeAPIFunctions()
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: ConfigurationIntent(), state: .missouri, foods: [], recipes: [RecipeAPIResults](), recipeImage: UIImage(named:"BlankImage")! )
    }

    func getSnapshot(for configuration: ConfigurationIntent, in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        
        let entry: SimpleEntry
        
        if context.isPreview && !Provider.hasFetchedSeasonalFoodData {
            entry = SimpleEntry(date: Date(),configuration: configuration, state: .unknown, foods: [], recipes: [RecipeAPIResults](), recipeImage: UIImage(named:"BlankImage")!)
        } else {
            
            entry = SimpleEntry(date: Date(),configuration: configuration, state: .missouri, foods: Provider.seasonalFoods, recipes: Provider.randomRecipe, recipeImage: Provider.recipeImage)
            
        }
        
        completion(entry)
        

    }
    // code stub adapted from https://gits.id/blog/ios-build-recipe-app-widget-extensions-swiftui/
//    func getRandomRecipe() -> ([RecipeAPIResults], UIImage) {
    func setRandomRecipe() {
        print("begin set recipe")
        guard !(Provider.dailyRecipes.isEmpty) else {
//            return ([RecipeAPIResults](), UIImage(named:"BlankImage")!)
//            return [RecipeAPIResults]()
            return
        }
        
//        guard let url = URL(string: Provider.dailyRecipes[randomIndex].image) else {
//            return (randomRecipe, UIImage(named:"BlankImage")!)
//        }
//
//        let data = try? Data(contentsOf: url)
//        if let image = data {
//            recipeImage = UIImage(data:image)!
//
//        } else {
//            recipeImage = UIImage(named:"BlankImage")!
//        }
//
//        Provider.randomRecipe = randomRecipe
//
//        return (randomRecipe, recipeImage)
        
        let randomIndex = Int.random(in: 0..<Provider.dailyRecipes.count)
        Provider.randomRecipe = [Provider.dailyRecipes[randomIndex]]
        print("random set")
//        return [Provider.dailyRecipes[randomIndex]]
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
                Provider.dailyRecipes = recipeAPI.fetchRecipesData(forFoodsInSeason: foods, numberOfRecipes: 5)
                
                
//                Provider.randomRecipe = getRandomRecipe()
//                var recipeImage: UIImage
//                if Provider.randomRecipe.isEmpty {
//                    recipeImage = UIImage(named:"BlankImage")!
//                } else {
//                    guard let url = URL(string: Provider.randomRecipe[0].image) else { return }
//                    let data = try? Data(contentsOf: url)
//                    if let image = data {
//                        recipeImage = UIImage(data:image)!
//
//                    } else {
//                        recipeImage = UIImage(named:"BlankImage")!
//                    }
//                }
                
                DispatchQueue.main.async {
                    
//                    Provider.randomRecipe = getRandomRecipe()
                 
                    setRandomRecipe()
                    print("after set recipe call")
                    var recipeImage: UIImage
                    print(Provider.randomRecipe)
                    if Provider.randomRecipe.isEmpty {
                        print("in empty")
                        recipeImage = UIImage(named:"BlankImage")!
                    } else {
                        print("in else statement")
                        guard let url = URL(string: Provider.randomRecipe[0].image) else { return }
                        let data = try? Data(contentsOf: url)
                        if let image = data {
                            recipeImage = UIImage(data:image)!

                        } else {
                            recipeImage = UIImage(named:"BlankImage")!
                        }
                    }
//                    let recipeImage = UIImage(named:"BlankImage")!

//                    var recipeImage: UIImage
//                    if Provider.dailyRecipes.isEmpty {
//                        recipeImage = UIImage(named:"BlankImage")!
//                    } else {
//                        guard let url = URL(string: Provider.dailyRecipes[0].image) else { return }
//                        let data = try? Data(contentsOf: url)
//                        if let image = data {
//                            recipeImage = UIImage(data:image)!
//
//                        } else {
//                            recipeImage = UIImage(named:"BlankImage")!
//                        }
//                    }
                    Provider.hasFetchedSeasonalFoodData = true
//                    let entries = [SimpleEntry(date: now, configuration: configuration, state: state, foods: foods, recipes: Provider.dailyRecipes, recipeImage: recipeImage)]
                    let entries = [SimpleEntry(date: now, configuration: configuration, state: state, foods: foods, recipes: Provider.randomRecipe, recipeImage: recipeImage)]

                    completion(Timeline(entries: entries, policy: .after(nextUpdate)))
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
}

struct SeasonalFoodsExtensionEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        Text(entry.state.stringValue).bold()
        Text(entry.foods[0])
        Image(entry.foods[0].lowercased())
            .scaledToFit()
//        Text(entry.date, style: .time)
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
                
                    
                    Text(entry.recipes[0].usedIngredients[0].name ?? "")
                        .font(.system(size: 10, weight: .regular, design: .default))

                    Text(entry.recipes[0].title)
                        .font(.system(size: 12, weight: .semibold, design: .default))
                        .multilineTextAlignment(.leading)
                }

            }
            .padding()
        }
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
            DailyRecipeWidgetSmallView(entry: entry)
        }
        .configurationDisplayName("Seasonal Foods")
        .description("Displays foods currently in season.")
        .supportedFamilies([.systemSmall])
//        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}


//struct SeasonalFoodsExtension_Previews: PreviewProvider {
//    static var previews: some View {
//        SeasonalFoodsExtensionEntryView(entry: SimpleEntry(date: Date(), configuration: ConfigurationIntent(), state: .missouri, foods: ["Asparagus"]))
//            .previewContext(WidgetPreviewContext(family: .systemSmall))
//    }
//}
