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
    var hasFetchedSeasonalFoodData: Bool
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: ConfigurationIntent(), state: "Sample State")
    }

    func getSnapshot(for configuration: ConfigurationIntent, in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        
        let entry: SimpleEntry
        
        if context.isPreview && !hasFetchedSeasonalFoodData {
                    entry = SimpleEntry(date: Date(),configuration: configuration, state: "-")
        } else {
            entry = SimpleEntry(date: Date(),configuration: configuration, state: "Missouri")
            
        }
        
        completion(entry)
        
        
//        let entry = SimpleEntry(date: Date(), configuration: configuration, state: "Missouri")
//        completion(entry)
    }

    func getTimeline(for configuration: ConfigurationIntent, in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        
        let state = configuration.state

        // https://stackoverflow.com/questions/64220533/ios-14-widget-auto-refresh-every-day
        // Updating widget every day
        let now = Date()
        let nextUpdate = Calendar.autoupdatingCurrent.date(byAdding: .day, value: 1, to: Calendar.autoupdatingCurrent.startOfDay(for: Date()))!
        
        let entries = [SimpleEntry(date: now, configuration: configuration, state: state)]
        
        completion(Timeline(entries: entries, policy: .after(nextUpdate)))

    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationIntent
    let state: StatesForWidget
}

struct SeasonalFoodsExtensionEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        Text(entry.state.sortValue).bold()
        Text("Apple")
        Image("apple")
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
        IntentConfiguration(kind: kind, intent: ConfigurationIntent.self, provider: Provider(hasFetchedSeasonalFoodData: false)) { entry in
            SeasonalFoodsExtensionEntryView(entry: entry)
        }
        .configurationDisplayName("Seasonal Foods")
        .description("Displays foods currently in season.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct SeasonalFoodsExtension_Previews: PreviewProvider {
    static var previews: some View {
        SeasonalFoodsExtensionEntryView(entry: SimpleEntry(date: Date(), configuration: ConfigurationIntent(), state: "Missouri"))
            .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}
