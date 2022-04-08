//
//  ErrorDisplays.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 2/25/22.
//

import Foundation
import UIKit
import SwiftUI

func invalidUrlError(view: UIViewController) {
    let alertError = UIAlertController(title: "Error: invalid url", message: "Please try again later.", preferredStyle: .alert)
    alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
    view.present(alertError, animated: true, completion: nil)
}

func failedToFetchDataError(view: UIViewController) {
    let alertError = UIAlertController(title: "Error: failed to fetch data", message: "Check to make sure your api key is valid", preferredStyle: .alert)
    alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
    view.present(alertError, animated: true, completion: nil)
}

func failedToOpenUrl(view: UIViewController) {
    let alertError = UIAlertController(title: "Error: failed to open url", message: "The url you are trying to access may be invalid or no longer in use", preferredStyle: .alert)
    alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
    view.present(alertError, animated: true, completion: nil)
}

func badUrl(view: UIViewController) {
    let alertError = UIAlertController(title: "Error: failed to create url", message: "The url you are trying to access may be invalid or no longer in use", preferredStyle: .alert)
    alertError.addAction(UIAlertAction(title: "Dismiss", style: .default, handler: nil))
    view.present(alertError, animated: true, completion: nil)
}

func noFoodsInSeasonError(view: UIViewController) {
    let alertError = UIAlertController(title: "No Foods in Season", message: "Oh no! Looks like no foods are in season in your area. Please use the month selector to try a different season.", preferredStyle: .alert)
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
