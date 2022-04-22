//
//  LocationPickerView.swift
//  Harvest To Home
// Adapted from https://www.hackingwithswift.com/quick-start/swiftui/how-to-present-a-new-view-using-sheets
//
//  Created by Michael Casey on 2/28/22.
//

import Foundation
import SwiftUI

// Close Action structure adapted from:  https://stackoverflow.com/questions/62415578/dismiss-button-in-swiftui-modal-called-from-uikit
class ViewModel {
    var closeAction: (String) -> Void = {_ in }
}

struct LocationPickerView: View {
//    @Environment(\.dismiss) var dismiss
    @Environment(\.presentationMode) var presentationMode
//    @State var showModal: Bool
//    @Environment (\.modalMode) var modalMode // << extract modalMode
    
    @State var selectedState = UserDefaults.standard.string(forKey: "currentState") ?? "Alaska"
    
    let states = ["Alaska", "Alabama", "Arkansas", "Arizona", "California", "Colorado", "Connecticut", "Delaware", "Florida", "Georgia", "Hawaii", "Iowa", "Idaho", "Illinois", "Indiana", "Kansas", "Kentucky", "Louisiana", "Massachusetts", "Maryland", "Maine", "Michigan", "Minnesota", "Missouri", "Mississippi", "Montana", "North Carolina", "North Dakota", "Nebraska", "New Hampshire", "New Jersey", "New Mexico", "Nevada", "New York", "Ohio", "Oklahoma", "Oregon", "Pennsylvania", "Rhode Island", "South Carolina", "South Dakota", "Tennessee", "Texas", "Utah", "Virginia", "Vermont", "Washington", "Wisconsin", "West Virginia","Wyoming"]
    var vm: ViewModel
    var body: some View {
        
        
        Text("Choose your state:").font(.title)
        
        
        Picker("State Selector", selection: $selectedState) {
            ForEach(states, id: \.self) {
                Text("\($0)").font(.title3)
            }
            
        }
        .pickerStyle(.wheel)
        
        Text("Current state: **\(selectedState)**").font(.title2)
        
        Button("Press to confirm") {
            print("closing state picker")
            vm.self.closeAction(selectedState)
//            FoodInfo.sharedInstance.currentState = selectedState
//            print("new state in location view \(FoodInfo.sharedInstance.currentState)")
//            self.modalMode.wrappedValue = false // << close modal
            presentationMode.wrappedValue.dismiss()

        }
        .font(.title3)
        .padding()
            
    }
}


struct ContentView: View {
    @State private var showingSheet = false

    var body: some View {
        Button("Click Here to Select State") {
            showingSheet.toggle()
        }
        .sheet(isPresented: $showingSheet) {
            LocationPickerView(vm: ViewModel())
        }
    }
}

//struct ContentView_Previews: PreviewProvider {
//    static var previews: some View {
//        ContentView()
//    }
//}
