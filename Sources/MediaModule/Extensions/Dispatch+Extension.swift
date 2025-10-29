//
//  Dispatch+Extension.swift
//  ImagineAI
//
//  Created by Kuldeep Tanwar on 16/03/23.
//

import Foundation

typealias Dispatch = DispatchQueue

extension Dispatch {
    


    static func background(_ task: @escaping () -> ()) {
        Dispatch.global(qos: .background).async {
            task()
        }
    }

    static func main(_ task: @escaping () -> ()) {
        Dispatch.main.async {
            task()
        }
    }
}
