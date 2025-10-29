//
//  UITableviewCell+Extension.swift
//  Wallpaper Shuffle
//
//  Created by Kuldeep Tanwar on 12/08/22.
//

import UIKit

extension UITableViewCell {
    class func getNib(_ name: String? = nil) -> UINib {
        return UINib(nibName: name ?? self.className, bundle: nil)
    }
    
    class var identifier: String {
        return self.className
    }
}
