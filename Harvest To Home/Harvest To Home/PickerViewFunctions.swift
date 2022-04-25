//
//  PickerViewFunctions.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/24/22.
//

import Foundation
import UIKit
import SwiftUI

class PickerViewFunctions {
    
    let firebaseFunctions = FirebaseFunctions()
    
    /// This function sets the foods in season variable once the state has been set.
    func setFoodsInSeason(withVC vc: UIViewController, completion: @escaping (_ success: Bool) -> Void) {
//        self.spinner.hidesWhenStopped = true
//        self.spinner.center = CGPoint(x:self.view.bounds.size.width/2.0,y: self.view.bounds.size.height/2.0);
//
//        self.spinner.startAnimating()
        self.firebaseFunctions.getFoodsInSeason(forState: FoodInfo.sharedInstance.currentState, currentMonth: FoodInfo.sharedInstance.currentMonth, completion: {foods in
//                self.foodsInSeason = foods
                FoodInfo.sharedInstance.foodsInSeason = foods
                if FoodInfo.sharedInstance.foodsInSeason.isEmpty {
                    vc.noFoodsInSeasonError(view: vc)
                    completion(false)
                } else {
                    print("completed")
                    completion(true)
                }
            })

        
    }
    
    /// This function presents the SwiftUI view LocationPickerView so that the user can select the state for which they want
    /// to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.state` with the updated state.
    @objc func presentLocationPickerView(forVC vc: UIViewController, completion: @escaping (_ state:String) -> Void) {
        let bridge = ViewModel()
        print("PICKING STATE")
        let statePickerView = UIHostingController(rootView: LocationPickerView(vm: bridge))
        statePickerView.rootView.vm.closeAction = { state in
            let defaults = UserDefaults.standard
            FoodInfo.sharedInstance.currentState = state
            defaults.set(FoodInfo.sharedInstance.currentState, forKey:"currentState")
            
            self.setFoodsInSeason(withVC: vc, completion: { success in
                if success {
                    completion(state)
                } else {
                    completion("")
                }
                
            })
            
            

        }
        vc.present(statePickerView, animated: true, completion: nil)
    }
    
}
