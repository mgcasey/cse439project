//
//  SettingsListVC.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/2/22.
//

import UIKit
import SwiftUI

class SettingsListVC: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private var settingTableView = UITableView()
    private var settingsList = ["Privacy Policy", "Change State", "Change Month", "Data Attribution"]
    private var safeArea: UILayoutGuide!
    let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]


    override func viewDidLoad() {
        super.viewDidLoad()
        safeArea = view.layoutMarginsGuide
        title = "Settings"

        setupTableView()

        // Do any additional setup after loading the view.
    }
    
    
    //Inspired by: https://stackoverflow.com/questions/40220905/create-uitableview-programmatically-in-swift
    // And https://martinlasek.medium.com/tutorial-adding-a-uitableview-programmatically-433cb17ae07d
    
    /// Adds a UItableView to the SettingsListVC
    func setupTableView() {
        settingTableView.register(UITableViewCell.self, forCellReuseIdentifier: "Setting")
        settingTableView.dataSource = self
        settingTableView.delegate = self
        self.view.addSubview(settingTableView)
        
        // setting constraints
        settingTableView.translatesAutoresizingMaskIntoConstraints = false
            settingTableView.topAnchor.constraint(equalTo: safeArea.topAnchor).isActive = true
        settingTableView.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        settingTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        settingTableView.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true
    }
    
    
    //MARK: Table View Methods
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingsList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let settingCell = settingTableView.dequeueReusableCell(withIdentifier: "Setting", for: indexPath)
        
        var content = settingCell.defaultContentConfiguration()
        content.text = "\(settingsList[indexPath.row])"
        settingCell.contentConfiguration = content
        
        return settingCell
    }
    
    /// When a row is clicked then generate the recipe details page
    /// - Parameters:
    ///   - tableView: tableview
    ///   - indexPath: index path
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        settingTableView.deselectRow(at: indexPath, animated: true)
        let setting = settingsList[indexPath.row]
        
        switch setting {
        case "Privacy Policy":
            let detailedSetting = DetailedSetting()
            detailedSetting.title = "Privacy Policy"
            detailedSetting.bodyText = "For more information about our privacy policy, click "
            detailedSetting.bodyText2 = "here."
            detailedSetting.url = "https://www.freeprivacypolicy.com/live/83050b76-4c5a-4538-a25a-3ec845a986f3"
            navigationController?.pushViewController(detailedSetting, animated: true)

        case "Change State":
            presentLocationPickerView()
        case "Change Month":
            presentMonthPickerView()
        case "Data Attribution":
            let detailedSetting = DetailedSetting()
            detailedSetting.title = "Data Attribution"
            detailedSetting.bodyText = "All seasonal food data can be found at FarmFlavor.com. All nutritional data is pulled from the FDC nutritional facts API. All recipe data is pulled from the Spoonacular Recipe API."
            navigationController?.pushViewController(detailedSetting, animated: true)
        default:
            print("default - none selected")
        }
        

    }

    
    // MARK: Location Picker Method

    
    /// This function presents the SwiftUI view LocationPickerView so that the user can select the state for which they want
    /// to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.state` with the updated state.
    @objc func presentLocationPickerView() {
        let bridge = ViewModel()
        
        let statePickerView = UIHostingController(rootView: LocationPickerView(vm: bridge))
        statePickerView.rootView.vm.closeAction = { state in

            let defaults = UserDefaults.standard
            defaults.set(state, forKey:"currentState")
            print("CURRENT STATE: \(state)")
//            self.state = state
//            self.currentStateButton.setTitle(self.state, for: .normal)
            FoodInfo.sharedInstance.currentState = state
//            self.setFoodsInSeason(completion: { success in
//
//                if success {
//                    print("setting was successful")
//                    self.foodTableView.reloadData()
//                    self.spinner.stopAnimating()
//                } else {
//                    print("setting was not successful")
//                    self.foodTableView.reloadData()
//                    self.spinner.stopAnimating()
//                }
//
//            })
        }
        self.present(statePickerView, animated: true, completion: nil)

    }
    
    
    // MARK: Month Picker Method

    
    /// This function presents the SwiftUI view MonthPickerView so that the user can select the month  they want to see seasonal foods. Upon the view's dismissal, the `closeAction` method will be called to reset the
    /// UserDefaults as well as set `self.currentMonth` with the updated state.
    @objc func presentMonthPickerView() {
        let bridge = ViewModel()
        
        let monthPickerView = UIHostingController(rootView: MonthPickerView(vm: bridge))
        monthPickerView.rootView.vm.closeAction = { month in

            let defaults = UserDefaults.standard
            defaults.set(month, forKey:"currentMonth")
//            self.currentMonth = self.months.firstIndex(of: month)!+1
//            self.currentMonthButton.setTitle(month, for: .normal)
            FoodInfo.sharedInstance.currentMonth = self.months.firstIndex(of: month)!+1
//            self.setFoodsInSeason(completion: { success in
//
//                if success {
//                    print("setting was successful")
//                    self.foodTableView.reloadData()
//                    self.spinner.stopAnimating()
//                } else {
//                    print("setting was not successful")
//                    self.foodTableView.reloadData()
//                    self.spinner.stopAnimating()
//                }
//
//            })
        }
        self.present(monthPickerView, animated: true, completion: nil)

    }
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
