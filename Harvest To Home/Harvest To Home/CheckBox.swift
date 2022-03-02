//
//  CheckBox.swift
//  Harvest To Home
//
//  Created by Katie Steinmeyer on 3/1/22.
//

import Foundation

//copied from: https://developer.apple.com/forums/thread/108049

import UIKit

let kUncheckedImage = UIImage(named: "unchecked")!
let kCheckedImage = UIImage(named: "checked")!      // Could be replaced by a green checkmark !


@IBDesignable
class CheckBox: UIButton {
    @IBInspectable public var isChecked: Bool = false

    @IBInspectable public var image: UIImage?

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        image = kUncheckedImage
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    override func draw(_ rect: CGRect) {
        if isChecked == true {
                self.setImage(kCheckedImage, for: UIControl.State.normal)
        } else {
            self.setImage(kUncheckedImage, for: UIControl.State.normal)
        }
        image?.draw(in: rect)
    }

    override func awakeFromNib() {
        self.addTarget(self, action:#selector(buttonClicked(sender:)), for: UIControl.Event.touchUpInside)
    }

    @objc func buttonClicked(sender: UIButton) {
    
        if sender == self {
            isChecked = !isChecked
            if isChecked == true {
                    self.setImage(kCheckedImage, for: UIControl.State.normal)
            } else {
                self.setImage(kUncheckedImage, for: UIControl.State.normal)
            }
        }
    }

}
