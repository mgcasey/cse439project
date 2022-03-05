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

    // Could be replaced by a green checkmark !


@IBDesignable
class CheckBox: UIButton {
    @IBInspectable public var isChecked: Bool = false
    let uncheckedBox = UIImage(named: "uncheckedBox")! as UIImage
    let checkedBox = UIImage(named: "checkedBox")! as UIImage
    @IBInspectable public var image: UIImage?
//    var isChecked: Bool = false {
//            didSet {
//                if isChecked == true {
//                    self.setImage(checkedBox, for: UIControl.State.normal)
//                } else {
//                    self.setImage(uncheckedBox, for: UIControl.State.normal)
//                }
//            }
//        }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        image = uncheckedBox
    }
//
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
//
    override func draw(_ rect: CGRect) {
        print("drawing")
        if isChecked == true {
                self.setImage(checkedBox, for: UIControl.State.normal)
        } else {
            self.setImage(uncheckedBox, for: UIControl.State.normal)
        }
        image?.draw(in: rect)
    }

    override func awakeFromNib() {
        print("awakened")
//        self.addTarget(self, action:#selector(buttonClicked(sender:)), for: UIControl.Event.touchUpInside)
        self.isChecked = false
    }

    @objc func buttonClicked(sender: CheckBox) {
        print("clicked")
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
