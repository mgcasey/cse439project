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
//  @State var selectedState = UserDefaults.standard.string(forKey: "currentState") ?? "Alaska"

    var vm: ViewModel

  var body: some View {
    Button(action: {
      self.showModal.toggle()
    })
      {
          Text("Welcome to Harvest To Home! Click to continue").font(.title)
    }
      .sheet(isPresented: self.$showModal, onDismiss: {
          FoodInfo.sharedInstance.stateHasChanged = true
          presentationMode.wrappedValue.dismiss()
    }) {
        IntroTutorialView(vm: ViewModel())
        .environment(\.modalMode, self.$showModal) // < bind modalMode
    }
      
  }
//    vm.self.closeAction(selectedState)

}


struct IntroTutorialView: View {
    @Environment(\.presentationMode) var presentationMode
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

    var body: some View {
        Text("Exploring Harvest to Home").font(.title).padding()
        
        Text("Explore foods in season on the foods tab of the app. Explore recipes using in season foods on the recipes tab. Recipes using more in season foods will be found at the top of the page. If you would like to change your state or explore foods in season in a different month in your location use the 'Choose State' and 'Choose Month; buttons at the top of the page or go to settings to adjust your information.").font(.title2).padding()

        NavigationLink(destination: LocationPickerView(vm: ViewModel())) {
                          Text("Next")
//                          .frame(minWidth: 0, maxWidth: 300)
//                          .padding()
//                          .foregroundColor(.white)
//                          .background(LinearGradient(gradient: Gradient(colors: [Color.red, Color.blue]), startPoint: .leading, endPoint: .trailing))
//                          .cornerRadius(40)
//                          .font(.title)
    }
}
}
