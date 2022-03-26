//
//  DetailedFood.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 3/7/22.
//
import UIKit
import SwiftUI

class DetailedFood: UIViewController {
    
    var contentText: String = "default contentText from detailedFoodVC"
    var dFoodName: String = "default food"
    var dFoodImage: UIImage = UIImage(named: "defaultFood")!
    var dNutrient: String = "default nutrient"
    var dSearchNutrientArray: [SearchNutrient] = []
    
    @IBOutlet weak var contentLabel: UILabel!
    @IBOutlet weak private var dFoodNameLabel: UILabel!
    @IBOutlet weak var dNutrientLabel: UILabel!
    @IBOutlet weak var dFoodUIImage: UIImageView!
    
//    required init?(coder: NSCoder){
//        super.init(coder: coder)
//
//    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        dFoodNameLabel.text = dFoodName
//        dFoodUIImage.image = dFoodImage
//        contentLabel.text = contentText
//        dNutrientLabel.text = dNutrient
        
        view.backgroundColor = .yellow
        let foodImageView = UIImageView(image: dFoodImage)
        view.addSubview(foodImageView)
        
        foodImageView.translatesAutoresizingMaskIntoConstraints = false
        foodImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        foodImageView.topAnchor.constraint(equalTo: view.topAnchor, constant: 100).isActive = true
        foodImageView.widthAnchor.constraint(equalToConstant: 100).isActive = true
        foodImageView.heightAnchor.constraint(equalToConstant: 100).isActive = true
        
        let foodTextView = UITextView()
        foodTextView.text = "Nutritional facts for: \(dFoodName)"
        foodTextView.font = UIFont.boldSystemFont(ofSize: 20)
        foodTextView.translatesAutoresizingMaskIntoConstraints = false
        foodTextView.textAlignment = .center
        foodTextView.isEditable = false
        foodTextView.isScrollEnabled = false
        view.addSubview(foodTextView)

        foodTextView.topAnchor.constraint(equalTo: foodImageView.bottomAnchor, constant: 150).isActive=true
        foodTextView.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        foodTextView.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true
        foodTextView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: 0).isActive = true
    }
 
    override func viewWillAppear(_ animated: Bool) {
        print("detailed appear")
    }
    override func viewWillDisappear(_ animated: Bool) {
        print("detailed gone")
    }
}
