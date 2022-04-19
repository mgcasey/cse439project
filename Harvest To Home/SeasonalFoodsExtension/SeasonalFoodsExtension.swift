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

struct Provider: IntentTimelineProvider {
    
    static var hasFetchedSeasonalFoodData: Bool = false
    var seasonalFoods: [String]
    
    let firebase = FirebaseFunctions()
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: ConfigurationIntent(), state: .missouri, foods: [])
    }

    func getSnapshot(for configuration: ConfigurationIntent, in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        
        let entry: SimpleEntry
        
        if context.isPreview && !Provider.hasFetchedSeasonalFoodData {
            entry = SimpleEntry(date: Date(),configuration: configuration, state: .unknown, foods: [])
        } else {
            entry = SimpleEntry(date: Date(),configuration: configuration, state: .missouri, foods: seasonalFoods)
            
        }
        
        completion(entry)
        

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
            
            DispatchQueue.main.async {
                Provider.hasFetchedSeasonalFoodData = true
                let entries = [SimpleEntry(date: now, configuration: configuration, state: state, foods: foods)]
                
                completion(Timeline(entries: entries, policy: .after(nextUpdate)))
            }
            
            
            
        })
        
    

    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationIntent
    let state: StatesForWidget
    let foods: [String]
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

@main
struct SeasonalFoodsExtension: Widget {
    
    init() {
        FirebaseApp.configure()
    }
    
    
    let kind: String = "SeasonalFoodsExtension"

    var body: some WidgetConfiguration {
        IntentConfiguration(kind: kind, intent: ConfigurationIntent.self, provider: Provider(seasonalFoods: [])) { entry in
            SeasonalFoodsExtensionEntryView(entry: entry)
        }
        .configurationDisplayName("Seasonal Foods")
        .description("Displays foods currently in season.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

//struct SeasonalFoodsExtension_Previews: PreviewProvider {
//    static var previews: some View {
//        SeasonalFoodsExtensionEntryView(entry: SimpleEntry(date: Date(), configuration: ConfigurationIntent(), state: .missouri, foods: ["Asparagus"]))
//            .previewContext(WidgetPreviewContext(family: .systemSmall))
//    }
//}
