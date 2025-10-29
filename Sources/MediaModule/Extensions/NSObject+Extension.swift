//
//  NSObject+Extension.swift
//  Wallpaper Shuffle
//
//  Created by Kuldeep Tanwar on 12/08/22.
//

import Foundation
extension NSObject {
    public var className: String {
        return type(of: self).className
    }

    public static var className: String {
        return String(describing: self)
    }
}
