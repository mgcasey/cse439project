//
//  DetailedSetting.swift
//  Harvest To Home
//
//  Created by Michael Casey on 4/3/22.
//

import UIKit

class DetailedSetting: UIViewController {

    var settingTitle: String = ""
    var bodyText: String = ""
    var bodyText2: String?
    var url: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        
        title = self.settingTitle
        setupTextView()
    }
    
    
    
    func setupTextView() {
        let settingsTextView = UITextView()
        view.addSubview(settingsTextView)

        if let bodyText2 = bodyText2 {
            let body = bodyText + bodyText2
            
            let attributes = [NSAttributedString.Key.font: UIFont.preferredFont(forTextStyle: .body)]
            
            let attributedString = NSMutableAttributedString(string: body, attributes: attributes)
            
            guard let url = url else {
                return
            }
            attributedString.addAttribute(.link, value: url, range: NSRange(location: bodyText.count, length: bodyText2.count))
            
            settingsTextView.attributedText = attributedString
            settingsTextView.textColor = .label
            
            settingsTextView.linkTextAttributes = [
                .foregroundColor: UIColor.blue,
                .underlineStyle: NSUnderlineStyle.single.isEmpty,
                .font: UIFont.preferredFont(forTextStyle: .body)
            ]
                    
            
//            settingsTextView.text = "test"

        } else {
            settingsTextView.text = self.bodyText
        }
        
        settingsTextView.font = UIFont.preferredFont(forTextStyle: .body)
        settingsTextView.translatesAutoresizingMaskIntoConstraints = false
        settingsTextView.textAlignment = .left
        settingsTextView.isEditable = false
        settingsTextView.isScrollEnabled = false
        settingsTextView.adjustsFontForContentSizeCategory = true

        settingsTextView.topAnchor.constraint(equalTo: view.topAnchor).isActive=true
        settingsTextView.leftAnchor.constraint(equalTo: view.leftAnchor, constant: 20).isActive = true
        settingsTextView.rightAnchor.constraint(equalTo: view.rightAnchor).isActive = true
        settingsTextView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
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
