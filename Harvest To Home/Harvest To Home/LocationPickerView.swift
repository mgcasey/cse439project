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
    
    @State var selectedState = "Alaska"
//    @Binding var state: String
    
//    let states = ["Wyoming", "West Virginia", "Wisconsin", "Washington", "Vermont", "Virginia", "Utah", "Texas", "Tennessee", "South Dakota", "South Carolina", "Rhode Island", "Pennsylvania", "Oregon", "Oklahoma", "Ohio", "New York", "Nevada", "New Mexico", "New Jersey", "New Hampshire", "Nebraska", "North Dakota", "North Carolina", "Montana", "Mississippi", "Missouri", "Minnesota", "Michigan", "Maine", "Maryland", "Massachusetts", "Louisiana", "Kentucky", "Kansas", "Indiana", "Illinois", "Idaho", "Iowa", "Hawaii", "Georgia", "Florida", "Delaware", "Connecticut", "Colorado", "California", "Arizona", "Arkansas", "Alabama","Alaska"]
    let states = ["Alaska", "Alabama", "Arkansas", "Arizona", "California", "Colorado", "Connecticut", "Delaware", "Florida", "Georgia", "Hawaii", "Iowa", "Idaho", "Illinois", "Indiana", "Kansas", "Kentucky", "Louisiana", "Massachusetts", "Maryland", "Maine", "Michigan", "Minnesota", "Missouri", "Mississippi", "Montana", "North Carolina", "North Dakota", "Nebraska", "New Hampshire", "New Jersey", "New Mexico", "Nevada", "New York", "Ohio", "Oklahoma", "Oregon", "Pennsylvania", "Rhode Island", "South Carolina", "South Dakota", "Tennessee", "Texas", "Utah", "Virginia", "Vermont", "Washington", "Wisconsin", "West Virginia","Wyoming"]
    var vm: ViewModel
    var body: some View {
        
        
        Text("Choose your state:").font(.title).foregroundColor(Color.black)
        
        
        Picker("State Selector", selection: $selectedState) {
            ForEach(states, id: \.self) {
                    Text("\($0)")
            }
            
        }
//        .pickerStyle(.wheel)
        
        Text("Current state: **\(selectedState)**").font(.system(size: 30)).foregroundColor(Color.black)
        
//        state = selectedState
        
//        Text("Swipe down when you're done!").foregroundColor(Color.black)
        
        Button("Press to confirm") {
            vm.self.closeAction(selectedState)
            presentationMode.wrappedValue.dismiss()
        }
        .font(.title)
        .padding()
            
    }
}


struct ContentView: View {
    @State private var showingSheet = false
//    @State private var state = "Missouri"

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
