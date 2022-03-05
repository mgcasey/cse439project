//
//  CheckBox.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 3/1/22.
//

import Foundation

//copied from: https://developer.apple.com/forums/thread/108049
//https://stackoverflow.com/questions/29117759/how-to-create-radio-buttons-and-checkbox-in-swift-ios

import UIKit


@IBDesignable
class CheckBox: UIButton {
    let uncheckedBox = UIImage(named: "uncheckedBox")! as UIImage
    let checkedBox = UIImage(named: "checkedBox")! as UIImage
    
    @IBInspectable public var image: UIImage?
    @IBInspectable public var isChecked: Bool = false


    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        image = uncheckedBox
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    override func draw(_ rect: CGRect) {
        if isChecked == true {
                self.setImage(checkedBox, for: UIControl.State.normal)
        } else {
            self.setImage(uncheckedBox, for: UIControl.State.normal)
        }
        image?.draw(in: rect)
    }

    @objc func buttonClicked(sender: CheckBox) {
        if sender == self {
            isChecked = !isChecked
            if isChecked == true {
                self.setImage(checkedBox, for: UIControl.State.normal)
            } else {
                self.setImage(uncheckedBox, for: UIControl.State.normal)
            }
        }
    }

}
