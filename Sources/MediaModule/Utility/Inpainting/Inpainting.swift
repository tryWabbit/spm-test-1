//
//  Inpainting.swift
//  Inpaint
//
//  Created by wudijimao on 2023/12/13.
//

import UIKit
import CoreML


protocol ImageInpenting {
    
    func inpent(image: UIImage, mask: UIImage, completion: @escaping (UIImage?, NSError?) -> Void)
}

class LaMaImageInpenting: ImageInpenting {
    
    let workQueue = DispatchQueue.init(label: "LaMaImageInpenting")
    
    lazy var config: MLModelConfiguration = {
        let config = MLModelConfiguration()
        config.computeUnits = .cpuAndGPU
        return config
    }()
    
    var lama: LaMaFP16_1024?
    
    public init() {
        self.preload()
    }
    
    func inpent(image: UIImage, mask: UIImage, completion: @escaping (UIImage?, NSError?) -> Void) {
        workQueue.async {
            guard let lama = self.lama else { return }
            let fixedImage = image.fixedOrientation()
            let fixedMask = mask.fixedOrientation()
            
            do {
                let input = LaMaFP16_1024Input(
                    image: fixedImage.buffer(ofSize: 1024)!,
                    mask: fixedMask.grayBuffer!
                )
                let output = try lama.prediction(input: input)
                
                Dispatch.main.async {
                    completion(output.output.uiImage?.resizeExact(to: image.size), nil)
                }
            } catch {
                print("❌ LaMa prediction failed: \(error)")
                DispatchQueue.main.async { completion(nil, nil) }
            }            
        }
    }
    
    func preload() {
        workQueue.async {
            do {
                self.lama = try LaMaFP16_1024(configuration: self.config)
            } catch(let e) {
                print(e)
            }
        }
    }
    
}

let modelImageSize = 1024


