//
//  LocationPickerFunctions.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/20/22.
//

import Foundation
import SwiftUI
import UIKit

class LocationPickerFunctions {
    
    
    /// This function presents the SwiftUI view LocationPickerView so that the user can select the state for which they want
    /// to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.state` with the updated state.
    @objc func presentLocationPickerView(viewController: UIViewController) {
        let bridge = ViewModel()
        
        let statePickerView = UIHostingController(rootView: LocationPickerView(vm: bridge))
        statePickerView.rootView.vm.closeAction = { state in

            let defaults = UserDefaults.standard
            defaults.set(state, forKey:"currentState")
            FoodInfo.sharedInstance.currentState = state
            
//            print("CURRENT STATE: \(state)")
//            self.state = state
            self.currentStateButton.setTitle(self.state, for: .normal)
            FoodInfo.sharedInstance.currentState = state
            self.setFoodsInSeason(completion: { success in
                
                if success {
                    print("setting was successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()
                } else {
                    print("setting was not successful")
                    self.foodTableView.reloadData()
                    self.spinner.stopAnimating()
                }
                
            })
        }
        viewController.present(statePickerView, animated: true, completion: nil)

    }
}
