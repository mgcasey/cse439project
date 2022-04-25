//
//  NutrientCell.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 3/27/22.
//

import UIKit

class NutrientCell: UITableViewCell {

    let myView = UIView()
    var nutrientBar = UIView()
    var dailyValBarOverlay = UIView()
    var nutrientName = UILabel()
    var nutrientValueAndUnits = UILabel()
    var nutrientDailyValues = UILabel()
    var dailyValFloat = 0.5
    var checkIfVisited: [String] = []
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        addSubview(myView)
        addSubview(nutrientBar)
        addSubview(dailyValBarOverlay)
        addSubview(nutrientName)
        addSubview(nutrientValueAndUnits)
        addSubview(nutrientDailyValues)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    func configureBaseLayer(counter: Int){
        myView.translatesAutoresizingMaskIntoConstraints = false
        myView.backgroundColor = UIColor.blue
//        myView.topAnchor.constraint(equalTo: topAnchor).isActive = true
        myView.topAnchor.constraint(equalToSystemSpacingBelow: topAnchor, multiplier: CGFloat(counter)).isActive = true
        myView.leadingAnchor.constraint(equalTo: leadingAnchor).isActive = true
//        myView.bottomAnchor.constraint(equalTo: 70 * counter).isActive = true
        myView.bottomAnchor.constraint(equalToSystemSpacingBelow: bottomAnchor, multiplier: CGFloat(counter)).isActive = true
        myView.trailingAnchor.constraint(equalTo: trailingAnchor).isActive = true
    }
   
    func configureNutrientBar(){
        nutrientBar.translatesAutoresizingMaskIntoConstraints = false

        nutrientBar.layer.cornerRadius = 10
        nutrientBar.clipsToBounds = true
        
        nutrientBar.bottomAnchor.constraint(equalTo: bottomAnchor).isActive = true
        nutrientBar.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
//        nutrientBar.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.4).isActive = true
        nutrientBar.heightAnchor.constraint(equalToConstant: 28).isActive = true
        nutrientBar.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.9).isActive = true
        
        nutrientBar.backgroundColor = UIColor(red: 210/255, green: 210/255, blue: 210/255, alpha: 1.0)
    }
    func configureDailyValBarOverlay(){
        dailyValBarOverlay.translatesAutoresizingMaskIntoConstraints = false

        dailyValBarOverlay.layer.cornerRadius = 10
        dailyValBarOverlay.clipsToBounds = true
        
        dailyValBarOverlay.bottomAnchor.constraint(equalTo: nutrientBar.bottomAnchor).isActive = true
        dailyValBarOverlay.leftAnchor.constraint(equalTo: nutrientBar.leftAnchor).isActive = true
        dailyValBarOverlay.heightAnchor.constraint(equalTo: nutrientBar.heightAnchor).isActive = true
//        dailyValBarOverlay.widthAnchor.constraint(equalToConstant: nutrientBar.frame.width * dailyValFloat).isActive = true
        if(dailyValFloat > 1){
            dailyValBarOverlay.widthAnchor.constraint(equalTo: nutrientBar.widthAnchor, multiplier: 1).isActive = true
        } else {
            dailyValBarOverlay.widthAnchor.constraint(equalTo: nutrientBar.widthAnchor, multiplier: dailyValFloat).isActive = true
        }
        
//        print("val Percent in configure func \(dailyValFloat)")

        dailyValBarOverlay.backgroundColor = UIColor(red: 101/255, green: 188/255, blue: 73/255, alpha: 1.0)
    }
    
    func configureNutrientName(){
        nutrientName.translatesAutoresizingMaskIntoConstraints = false

//        nutrientName.numberOfLines = 0
        nutrientName.adjustsFontSizeToFitWidth = true
        
        nutrientName.leftAnchor.constraint(equalTo: nutrientBar.leftAnchor).isActive = true
        nutrientName.heightAnchor.constraint(equalToConstant: 30).isActive = true
        nutrientName.topAnchor.constraint(equalTo: myView.topAnchor, constant: 5).isActive=true
    }
    func configureNutrientValues(){
        nutrientValueAndUnits.translatesAutoresizingMaskIntoConstraints = false

//        nutrientValueAndUnits.numberOfLines = 0
        nutrientValueAndUnits.adjustsFontSizeToFitWidth = true
        
        nutrientValueAndUnits.rightAnchor.constraint(equalTo: nutrientBar.rightAnchor).isActive = true
        nutrientValueAndUnits.heightAnchor.constraint(equalToConstant: 30).isActive = true
        nutrientValueAndUnits.topAnchor.constraint(equalTo: myView.topAnchor, constant: 5).isActive=true
//        print ("testing here \(String(describing: nutrientValueAndUnits.text))")
    }
    func setBarAndLabels(name: String, valPercentage: Double, unitValues: String, dailyValues: String, counter: Int){
        if (!checkIfVisited.contains(name) && valPercentage > 0){
            checkIfVisited.append(name)
            nutrientName.text = name
            dailyValFloat = valPercentage
            nutrientValueAndUnits.text = dailyValues
            nutrientDailyValues.text = unitValues
//            configureBaseLayer(counter: counter)
            configureNutrientBar()
            configureDailyValBarOverlay()
            configureNutrientName()
            configureNutrientValues()
            print("name \(name)")
            print("VISITED \(nutrientName.text)")
        } else{
            print ("already set constraints for nutrientcell \(name)")
        }
    }
}
