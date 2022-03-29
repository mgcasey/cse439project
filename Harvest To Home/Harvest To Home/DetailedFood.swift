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
    var dNutrientList: [String] = []
    var dNutrientValueList: [String] = []
    var dNutrientUnitList: [String] = []
    
    var nutrientTableView = UITableView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Nutrition Information"
        configureTableView()
        
        view.backgroundColor = .systemBlue
        let foodImageView = UIImageView(image: dFoodImage)
        view.addSubview(foodImageView)
        
        foodImageView.translatesAutoresizingMaskIntoConstraints = false
        foodImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        foodImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 30).isActive = true
        foodImageView.widthAnchor.constraint(equalToConstant: 100).isActive = true
        foodImageView.heightAnchor.constraint(equalTo: foodImageView.widthAnchor).isActive = true
        
        let foodTextView = UITextView()
        foodTextView.text = "Nutritional facts for: \(dFoodName)"
        foodTextView.font = .preferredFont(forTextStyle: .title2)
        foodTextView.translatesAutoresizingMaskIntoConstraints = false
        foodTextView.textAlignment = .center
        foodTextView.isEditable = false
        foodTextView.isScrollEnabled = false
        view.addSubview(foodTextView)

        foodTextView.topAnchor.constraint(equalTo: foodImageView.bottomAnchor, constant: 10).isActive=true
        foodTextView.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        foodTextView.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true
        foodTextView.bottomAnchor.constraint(equalTo: nutrientTableView.topAnchor, constant: 0).isActive = true
        
        //nutrientTableView.tableViewConstraints(to: view)
        nutrientTableView.translatesAutoresizingMaskIntoConstraints = false
        nutrientTableView.topAnchor.constraint(equalTo: foodTextView.bottomAnchor, constant: 40).isActive = true
        nutrientTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive=true
        nutrientTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        nutrientTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true

//        nutrientTableView.translatesAutoresizingMaskIntoConstraints = false
//        nutrientTableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40).isActive = true
//
//        //nutrientTableView.topAnchor.constraint(equalTo: foodImageView.bottomAnchor).isActive = true
//        nutrientTableView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
//        nutrientTableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor).isActive = true

        
        let nutrientsTestView = UITextView()
        nutrientsTestView.text = "hi im a test"
        print("here are nutrients: \(dNutrientList)")
        print("here are all search nutrients: \(dSearchNutrientArray)")
        print("here are nutrient values: \(dNutrientValueList)")
        print("here are nutrient units: \(dNutrientUnitList)")
        
        
    }
 
    override func viewWillAppear(_ animated: Bool) {
        print("detailed appear")
    }
    override func viewWillDisappear(_ animated: Bool) {
        print("detailed gone")
    }
    
    //followed Sean Allen's tutorial "UITableView Tutorial w/Custom Cells" on Youtube
    func configureTableView(){
        view.addSubview(nutrientTableView)
        setTableViewDelegate()
        nutrientTableView.rowHeight = 70
        nutrientTableView.register(NutrientCell.self, forCellReuseIdentifier: "NutrientCell")
    }
    func setTableViewDelegate(){
        nutrientTableView.delegate = self
        nutrientTableView.dataSource = self
    }
}

extension DetailedFood: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dNutrientList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NutrientCell") as! NutrientCell
        cell.setBarAndLabels(name: dNutrientList[indexPath.row], unitValues: dNutrientValueList[indexPath.row], dailyValues: dNutrientValueList[indexPath.row])

        return cell
    }
}
extension UIView{
    func tableViewConstraints(to superView: UIView){
        translatesAutoresizingMaskIntoConstraints = false
        topAnchor.constraint(equalTo: superView.topAnchor).isActive = true
        leadingAnchor.constraint(equalTo: superView.leadingAnchor).isActive=true
        trailingAnchor.constraint(equalTo: superView.trailingAnchor).isActive = true
        bottomAnchor.constraint(equalTo: superView.bottomAnchor).isActive = true
    }
}
