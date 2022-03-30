//
//  MonthPickerView.swift
//  Harvest To Home
//
//  Created by Michael Casey on 3/30/22.
//

import Foundation
import SwiftUI

// Close Action structure adapted from:  https://stackoverflow.com/questions/62415578/dismiss-button-in-swiftui-modal-called-from-uikit
//class MonthViewModel {
//    var closeAction: (String) -> Void = {_ in }
//}

struct MonthPickerView: View {
//    @Environment(\.dismiss) var dismiss
    @Environment(\.presentationMode) var presentationMode
    
    let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    
    @State var selectedMonth = UserDefaults.standard.string(forKey: "currentMonth") ?? "January"
    
    var vm: ViewModel
    var body: some View {
        
        
        Text("Choose a month:").font(.title).foregroundColor(Color.black)
        
        
        Picker("Month Selector", selection: $selectedMonth) {
            ForEach(months, id: \.self) {
                Text("\($0)").font(.title3)
            }
            
        }
        .pickerStyle(.wheel)
        
        Text("Current month: **\(selectedMonth)**").font(.title2).foregroundColor(Color.black)
        
        Button("Press to confirm") {
            vm.self.closeAction(selectedMonth)
            presentationMode.wrappedValue.dismiss()
        }
        .font(.title3)
        .padding()
            
    }
}


//struct ContentView: View {
//    @State private var showingSheet = false
//
//    var body: some View {
//        Button("Click Here to Select State") {
//            showingSheet.toggle()
//        }
//        .sheet(isPresented: $showingSheet) {
//            LocationPickerView(vm: ViewModel())
//        }
//    }
//}

//struct ContentView_Previews: PreviewProvider {
//    static var previews: some View {
//        ContentView()
//    }
//}
