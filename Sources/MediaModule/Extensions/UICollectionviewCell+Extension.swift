//
//  UICollectionviewCell+Extension.swift
//  Wallpaper Shuffle
//
//  Created by Kuldeep Tanwar on 12/08/22.
//

import Foundation
import UIKit
extension UICollectionViewCell {
    class func getNib(_ name: String? = nil) -> UINib {
        return UINib(nibName: name ?? self.className, bundle: nil)
    }
    
    class var identifier: String {
        return self.className
    }
}
