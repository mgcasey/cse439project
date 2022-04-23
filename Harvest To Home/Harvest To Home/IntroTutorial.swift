//
//  IntroTutorial.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 4/21/22.
//

import Foundation
import SwiftUI
// Adapted from https://www.hackingwithswift.com/quick-start/swiftui/how-to-present-a-new-view-using-sheets

// Close Action structure adapted from:  https://stackoverflow.com/questions/62415578/dismiss-button-in-swiftui-modal-called-from-uikit

//model mode: https://stackoverflow.com/questions/59824443/dismiss-a-parent-modal-in-swiftui-from-a-navigationview
class TutorialViewModel {
    var closeAction: (String) -> Void = {_ in }
    
    
    /// Sets the Food Info shared instance and UserDefaults for the current state
    /// - Parameter state: state selected in the picker view
    func setState(state: String) {
        let defaults = UserDefaults.standard
        FoodInfo.sharedInstance.currentState = state
        defaults.set(FoodInfo.sharedInstance.currentState, forKey:"currentState")
    }
}

// define env key to store our modal mode values
struct ModalModeKey: EnvironmentKey {
    static let defaultValue = Binding<Bool>.constant(false) // < required
}

// define modalMode value
extension EnvironmentValues {
    var modalMode: Binding<Bool> {
        get {
            return self[ModalModeKey.self]
        }
        set {
            self[ModalModeKey.self] = newValue
        }
    }
}

struct ParentModalTest: View {
  @Environment(\.presentationMode) var presentationMode

  @State var showModal: Bool = false
 @State var finished = "finished"

  var vm: ViewModel

  var body: some View {
    Button(action: {
      self.showModal.toggle()
    })
      {
          Text("Welcome to Harvest To Home! Click to continue").font(.title)
    }
      .sheet(isPresented: self.$showModal, onDismiss: {
          vm.self.closeAction(finished)
          presentationMode.wrappedValue.dismiss()

    }) {
        IntroTutorialView(vm: ViewModel())
        .environment(\.modalMode, self.$showModal) // < bind modalMode
    }
      
  }

}


struct IntroTutorialView: View {
//    @Environment(\.presentationMode) var presentationMode
    var vm: ViewModel

    var body: some View {
        NavigationView{
            VStack{
                Text("Welcome to Harvest To Home").font(.title).padding()
                
                Text("Harvest To Home is intended to help you eat healthier, cheaper, more more environmentally friendly. Use our app to see what foods are in season in your state and to find recipe suggestions using the in season foods.").font(.title2).padding()
                NavigationLink(destination:
                                TutorialFeaturesView(vm: ViewModel())

                ){
                    Text("Next")
                }
            }
        
        }
    }
       

}

struct TutorialFeaturesView: View {
    var vm: ViewModel
    @Environment (\.modalMode) var modalMode // << extract modalMode
    
    var body: some View {
        Text("Exploring Harvest to Home").font(.title).padding()
        
        Text("Explore foods in season on the foods tab of the app. Explore recipes using in season foods on the recipes tab. Recipes using more in season foods will be found at the top of the page. If you would like to change your state or explore foods in season in a different month in your location use the 'Choose State' and 'Choose Month; buttons at the top of the page or go to settings to adjust your information.").font(.title2).padding()
        
        NavigationLink(destination:
                        TutorialLocationPickerView(vm:TutorialViewModel())

        ){
            Text("Continue to Choose Your State")
        }
        
    }
}

struct TutorialLocationPickerView: View {
    @Environment (\.modalMode) var modalMode // << extract modalMode
    
    @State var selectedState = UserDefaults.standard.string(forKey: "currentState") ?? "Alaska"
    
    let states = ["Alaska", "Alabama", "Arkansas", "Arizona", "California", "Colorado", "Connecticut", "Delaware", "Florida", "Georgia", "Hawaii", "Iowa", "Idaho", "Illinois", "Indiana", "Kansas", "Kentucky", "Louisiana", "Massachusetts", "Maryland", "Maine", "Michigan", "Minnesota", "Missouri", "Mississippi", "Montana", "North Carolina", "North Dakota", "Nebraska", "New Hampshire", "New Jersey", "New Mexico", "Nevada", "New York", "Ohio", "Oklahoma", "Oregon", "Pennsylvania", "Rhode Island", "South Carolina", "South Dakota", "Tennessee", "Texas", "Utah", "Virginia", "Vermont", "Washington", "Wisconsin", "West Virginia","Wyoming"]
    var vm: TutorialViewModel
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
            vm.self.setState(state: selectedState)
            self.modalMode.wrappedValue = false // << close modal
        }
        .font(.title3)
        .padding()
            
    }
}
