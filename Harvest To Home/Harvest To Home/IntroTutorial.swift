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
    var vm: ViewModel

  var body: some View {
    Button(action: {
      self.showModal.toggle()
    })
      {
      Text("Welcome to Harvest To Home! Click to continue")
    }
      .sheet(isPresented: self.$showModal, onDismiss: { presentationMode.wrappedValue.dismiss()
    }) {
        IntroTutorialView(vm: ViewModel())
        .environment(\.modalMode, self.$showModal) // < bind modalMode
    }
  }
}


struct IntroTutorialView: View {
//    @Environment(\.dismiss) var dismiss
    @Environment(\.presentationMode) var presentationMode
//    @State var showModal: Bool = true
//    var vm: TutorialViewModel
    var vm: ViewModel

    var body: some View {
        NavigationView{
            VStack{
                Text("Welcome to Harvest To Home").font(.title)
                
                Text("Harvest To Home is intended to help you eat healthier, cheaper, more more environmentally friendly. Use our app to see what foods are in season in your state and to find recipe suggestions using the in season foods.").font(.title2)
//                Spacer()
                NavigationLink(destination:
                                TutorialFeaturesView(vm: ViewModel())

                ){
                    Text("Next")
                }
            }
        
        }
//        Button("Next") {
//            presentationMode.wrappedValue.dismiss()
//        }
//        .font(.title3)
//        .padding()
//        .
//        .navigate(to: TutorialFeaturesView(), when: $willMoveToNextScreen)
    }
       

}

struct TutorialFeaturesView: View {
//    @Environment(\.dismiss) var dismiss
//    @Environment(\.presentationMode) var presentationMode
//    @State var showModal: Bool

//    var vm: TutorialViewModel
    var vm: ViewModel

    var body: some View {
        Text("Exploring Harvest to Home").font(.title)
        
        Text("Explore foods in season on the foods tab of the app. Explore recipes using in season foods on the recipes tab. Recipes using more in season foods will be found at the top of the page. If you would like to change your state or explore foods in season in a different month in your location use the 'Choose State' and 'Choose Month; buttons at the top of the page or go to settings to adjust your information.").font(.title2)
        
//        Button("Next") {
//            presentationMode.wrappedValue.dismiss()
//        }
//        .font(.title3)
//        .padding()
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

//https://stackoverflow.com/questions/58837007/multiple-sheetispresented-doesnt-work-in-swiftui

enum TutorialPage: Identifiable {
    case intro, features, location
    
    var id: Int {
        hashValue
    }
}

//struct TutorialView: View {
//    var vm: ViewModel
//    var activeSheet: TutorialPage? = .intro
//
//    var body: some View {
//        NavigationView {
//
////        VStack {
////            Button {
////                activeSheet = .intro
////            } label: {
////                Text("Activate first sheet")
////            }
////
////            Button {
////                activeSheet = .features
////            } label: {
////                Text("Activate second sheet")
////            }
////
////            Button {
////                activeSheet = .location
////            } label: {
////                Text("Activate location sheet")
////            }
//        }
//        .navigationTitle(Text("Harvest To Home Tutorial"))
//        .sheet(item: $activeSheet) { item in
//            switch item {
//            case .intro:
//                IntroTutorialView(vm: ViewModel())
//            case .features:
//                TutorialFeaturesView(vm: ViewModel())
//            case .location:
//                LocationPickerView(vm: ViewModel())
//            }
//        }
//    }
//}

//struct TutorialContentView: View {
//    @State private var showingIntroSheet = false
//    @State private var showingFeaturesSheet = false
//    @State private var showingLocationSheet = false
//
//    var body: some View {
//        Button("Click Here to Select State") {
//            showingIntroSheet.toggle()
//        }
//        .sheet(isPresented: $showingIntroSheet) {
//            TutorialView()
//        }
//        .sheet(isPresented: $showingIntroSheet, onDismiss: () -> showingFeaturesSheet = true , content: <#T##() -> View#>)
//    }
//}

//struct ContentView_Previews: PreviewProvider {
//    static var previews: some View {
//        ContentView()
//    }
//}

