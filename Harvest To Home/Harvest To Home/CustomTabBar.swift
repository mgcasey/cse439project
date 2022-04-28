//
//  CustomTabBar.swift
//  Harvest To Home
//
//  Created by Ashley Lin on 4/18/22.
//

import UIKit

class CustomTabBar: UITabBarController {

    var tabBarItemUnderline: UIImageView?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        //followed 2 tutorials here
        //https://medium.com/@gemix95/how-to-build-round-tabbar-in-swift-b1cfb96b3358
        //https://medium.com/@JillevdWeerd/bringing-animation-to-uitabbarcontroller-1b8780ced374
        let layer = CAShapeLayer()
        layer.path = UIBezierPath(roundedRect: CGRect(x: 20, y: self.tabBar.bounds.minY - 10, width: self.tabBar.bounds.width - 40, height: self.tabBar.bounds.height + 20), cornerRadius: (self.tabBar.frame.width/2)).cgPath
        layer.shadowColor = mediumGreen.cgColor
        layer.shadowOffset = CGSize(width: 5.0, height: 5.0)
        layer.shadowRadius = 25.0
        layer.shadowOpacity = 0.3
        layer.borderWidth = 1.0
        layer.opacity = 1.0
        layer.isHidden = false
        layer.masksToBounds = false
        layer.fillColor = UIColor.white.cgColor
        self.tabBar.unselectedItemTintColor = darkGreen
        self.tabBar.tintColor = UIColor.black
        
        //make sure the tabBar  items are properly within the tabBar
        self.tabBar.layer.insertSublayer(layer, at: 0)
        if let items = self.tabBar.items {
          items.forEach {
              item in item.imageInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
          }
        }
        self.tabBar.itemPositioning = .centered

    }
    
    override func tabBar(_ tabBar: UITabBar, didBeginCustomizing items: [UITabBarItem]) {
        self.tabBarItemUnderline?.center.x =  (tabBar.bounds.width - 40)/6*1 + 40
    }

}
