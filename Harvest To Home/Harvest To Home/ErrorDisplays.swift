//
//  ErrorDisplays.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/25/22.
//

import Foundation
import UIKit
import SwiftUI

extension UIViewController {
    
    func invalidUrlError(view: UIViewController) {
        let alertError = UIAlertController(title: "Error: invalid url", message: "Please try again later.", preferredStyle: .alert)
        alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
        view.present(alertError, animated: true, completion: nil)
    }

    func failedToFetchDataError(view: UIViewController) {
        let alertError = UIAlertController(title: "Error: failed to fetch data", message: "Sorry! Your recipe data could not be found. Please try again.", preferredStyle: .alert)
        alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
        view.present(alertError, animated: true, completion: nil)
    }
    
    func copiedToClipboardAlert(view: UIViewController) {
        let alertError = UIAlertController(title: "Recipe Copied to Clipboard", message: "Paste in messages to share with friends or notes to save for later", preferredStyle: .alert)
        alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
        view.present(alertError, animated: true, completion: nil)
    }

    func noFoodsInSeasonError(view: UIViewController) {
        let alertError = UIAlertController(title: "No Foods in Season", message: "Oh no! Looks like no foods are in season in your area. Please use the month selector to try a different season.", preferredStyle: .alert)
        alertError.addAction(UIAlertAction(title: "Dismiss", style: .cancel, handler: { (_) in
            
            
        }))
        
        alertError.addAction(UIAlertAction(title: "OK", style: .default, handler: { (_) in
            
            guard let vc = view as? FoodListVC else { return }
            
            vc.presentMonthPickerView()
            
        }))
        view.present(alertError, animated: true, completion: nil)
    }

    func couldNotFindLocationError(view: UIViewController) {
        let alertError = UIAlertController(title: "No Location Found", message: "We weren't able to find your location. Please use the state selector to choose your location.", preferredStyle: .alert)
        alertError.addAction(UIAlertAction(title: "OK", style: .default, handler: { (_) in
            
            guard let vc = view as? FoodListVC else { return }
            
            vc.presentLocationPickerView()
            
        }))
        view.present(alertError, animated: true, completion: nil)
    }

    
}

