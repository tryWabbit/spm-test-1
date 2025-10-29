//
//  Helper.swift
//  BG Remover
//
//  Created by Kuldeep Tanwar on 08/07/25.
//

import UIKit
import CoreML

extension CVPixelBuffer {
    var uiImage: UIImage? {
        let ciImage = CIImage(cvPixelBuffer: self)
        let context = CIContext(options: nil)
        let cgImage = context.createCGImage(ciImage, from: ciImage.extent)!
        let uiImage = UIImage(cgImage: cgImage)
        return uiImage
    }
}

extension UIImage {
    func overlay(image: UIImage, at point: CGPoint) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        draw(in: CGRect(origin: .zero, size: size))
        image.draw(in: CGRect(origin: point, size: image.size))
        let result = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return result
    }
    
    func binaryGrayMask(threshold: CGFloat = 0.1) -> UIImage? {
        guard let inputCI = CIImage(image: self) else { return nil }
        let thresholdFilter = CIFilter(name: "CIColorThresholdOtsu") ?? CIFilter(name: "CIColorClamp")!
        thresholdFilter.setValue(inputCI, forKey: kCIInputImageKey)
        
        let context = CIContext()
        guard let output = thresholdFilter.outputImage,
              let cg = context.createCGImage(output, from: output.extent) else {
            return nil
        }
        return UIImage(cgImage: cg)
    }
    
    func buffer(ofSize size: Int) -> CVPixelBuffer?  {
        let feature = try! MLFeatureValue.init(cgImage: self.cgImage!, pixelsWide: size, pixelsHigh: size, pixelFormatType: kCVPixelFormatType_32ARGB)
        return feature.imageBufferValue
    }
    
    func crop(to rect: CGRect) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: rect.size)
        let croppedImage = renderer.image { (context) in
            UIColor.black.setFill()
            context.fill(CGRect(origin: .zero, size: rect.size))
            
            let drawRect = CGRect(x: -rect.origin.x, y: -rect.origin.y, width: self.size.width, height: self.size.height)
            self.draw(in: drawRect)
        }
        return croppedImage
    }
    
    
    func cropped(to rect: CGRect) -> UIImage {
        guard let cgImage = self.cgImage else {
            print("❌ UIImage has no CGImage")
            return self
        }
        
        let scaledRect = CGRect(
            x: rect.origin.x * self.scale,
            y: rect.origin.y * self.scale,
            width: rect.size.width * self.scale,
            height: rect.size.height * self.scale
        ).integral
        
        guard let croppedCGImage = cgImage.cropping(to: scaledRect) else {
            print("❌ Failed to crop CGImage")
            return self
        }
        
        return UIImage(cgImage: croppedCGImage, scale: self.scale, orientation: self.imageOrientation)
    }
    
    func scaleToLimit(size limitSize: CGSize) -> UIImage {
        let widthRatio  = limitSize.width  / self.size.width
        let heightRatio = limitSize.height / self.size.height
        let scaleFactor = min(widthRatio, heightRatio)
        guard scaleFactor < 1.0 else {
            return self
        }
        let scaledSize = CGSize(width: self.size.width * scaleFactor, height: self.size.height * scaleFactor)
        return scaleTo(size: scaledSize)
    }
    
    func scaleTo(size targetSize: CGSize) -> UIImage {
        guard self.size != targetSize else {
            return self
        }
        let rendererFormat = UIGraphicsImageRendererFormat.default()
        rendererFormat.scale = 1
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: rendererFormat)
        let newImage = renderer.image { (context) in
            self.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return newImage
    }
}

extension URL {
    static var documentsDirectory: URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

