//
//  UIImage+Extension.swift
//  ImagineAI
//
//  Created by Kuldeep Tanwar on 16/01/23.
//

import Foundation
import UIKit
import CoreML
extension UIImage {
  
    enum Axis {
    case horizontal, vertical
    }
    
    var grayBuffer: CVPixelBuffer? {
        let feature = try! MLFeatureValue.init(cgImage: self.cgImage!, pixelsWide: modelImageSize, pixelsHigh: modelImageSize, pixelFormatType: kCVPixelFormatType_OneComponent8)
        return feature.imageBufferValue
    }

    func flipped(_ axis: Axis) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image {
          let context = $0.cgContext
          context.translateBy(x: size.width / 2, y: size.height / 2)
          
          switch axis {
          case .horizontal:
            context.scaleBy(x: -1, y: 1)
          case .vertical:
            context.scaleBy(x: 1, y: -1)
          }
          
          context.translateBy(x: -size.width / 2, y: -size.height / 2)
          
          draw(at: .zero)
        }
    }
    
    func flipHorizontally() -> UIImage? {
            UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
            let context = UIGraphicsGetCurrentContext()!
            
            context.translateBy(x: self.size.width/2, y: self.size.height/2)
            context.scaleBy(x: -1.0, y: 1.0)
            context.translateBy(x: -self.size.width/2, y: -self.size.height/2)
            
            self.draw(in: CGRect(x: 0, y: 0, width: self.size.width, height: self.size.height))
            
            let newImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            
            return newImage
    }

    func resize(_ max_size: CGFloat) -> UIImage {
            // adjust for device pixel density
            let max_size_pixels = max_size 
            // work out aspect ratio
            let aspectRatio =  size.width/size.height
            // variables for storing calculated data
            var width: CGFloat
            var height: CGFloat
            var newImage: UIImage
            if aspectRatio > 1 {
                // landscape
                width = max_size_pixels
                height = max_size_pixels / aspectRatio
            } else {
                // portrait
                height = max_size_pixels
                width = max_size_pixels * aspectRatio
            }
            // create an image renderer of the correct size
            let format = UIGraphicsImageRendererFormat(for: UITraitCollection(displayScale: 1))
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
            // render the image
            newImage = renderer.image {
                (context) in
                self.draw(in: CGRect(x: 0, y: 0, width: width, height: height))
            }
            // return the image
            return newImage
        }
    func resizeExact(to size: CGSize) -> UIImage? {
        let format = UIGraphicsImageRendererFormat.default()
            format.scale = 1.0   // Always 1 for pixel-perfect processing
            format.opaque = false

            let renderer = UIGraphicsImageRenderer(size: size, format: format)
            return renderer.image { _ in
                self.draw(in: CGRect(origin: .zero, size: size))
            }
    }
    
    func blendMaskedResult(resultImage: UIImage, mask: UIImage) -> UIImage {
        let size = self.size
        UIGraphicsBeginImageContextWithOptions(size, false, self.scale)
        defer { UIGraphicsEndImageContext() }
        
        // 1. Draw original image
        self.draw(in: CGRect(origin: .zero, size: size))
        
        // 2. Prepare mask and result images
        guard let maskRef = mask.cgImage,
              let resultRef = resultImage.cgImage else { return self }
        
        // 3. Create a smoother mask by applying slight blur
        let context = CIContext(options: [.useSoftwareRenderer: false])
        let ciMask = CIImage(cgImage: maskRef)
        
        // Apply Gaussian blur to soften mask edges (adjust radius as needed)
        let blurredMask = ciMask.applyingGaussianBlur(sigma: 2.0)
        
        guard let cgBlurredMask = context.createCGImage(blurredMask, from: blurredMask.extent) else {
            return self
        }
        
        // 4. Create CoreGraphics mask from blurred mask
        guard let provider = cgBlurredMask.dataProvider,
              let cgMask = CGImage(
                maskWidth: cgBlurredMask.width,
                height: cgBlurredMask.height,
                bitsPerComponent: 8,
                bitsPerPixel: 8,
                bytesPerRow: cgBlurredMask.width,
                provider: provider,
                decode: nil,
                shouldInterpolate: true // Enable interpolation for smoother edges
              ) else { return self }
        
        // 5. Clip context to the mask
        if let ctx = UIGraphicsGetCurrentContext() {
            ctx.clip(to: CGRect(origin: .zero, size: size), mask: cgMask)
            
            // 6. Draw inpainted image with slight overdraw to prevent edge artifacts
            let padding: CGFloat = 5.0 // Adjust as needed
            let paddedRect = CGRect(
                x: -padding,
                y: -padding,
                width: size.width + padding * 2,
                height: size.height + padding * 2
            )
            resultImage.draw(in: paddedRect)
        }
        
        return UIGraphicsGetImageFromCurrentImageContext() ?? self
    }
    
    func resizeByByte(maxByte: Int, completion: @escaping (Data) -> Void) {
            var compressQuality: CGFloat = 1
            var imageData = Data()
            var imageByte = self.jpegData(compressionQuality: 1)?.count
            
            while imageByte! > maxByte {
                imageData = self.jpegData(compressionQuality: compressQuality)!
                imageByte = self.jpegData(compressionQuality: compressQuality)?.count
                compressQuality -= 0.1
            }
            
            if maxByte > imageByte! {
                completion(imageData)
            } else {
                completion(self.jpegData(compressionQuality: 1)!)
            }
        }
    
    func pixelBuffer(size: CGSize = CGSize(width: 513, height: 513)) -> CVPixelBuffer? {
            let attrs = [
                kCVPixelBufferCGImageCompatibilityKey: true,
                kCVPixelBufferCGBitmapContextCompatibilityKey: true
            ] as CFDictionary

            var pixelBuffer: CVPixelBuffer?
            let status = CVPixelBufferCreate(kCFAllocatorDefault, Int(size.width), Int(size.height),
                                             kCVPixelFormatType_32ARGB, attrs, &pixelBuffer)

            guard status == kCVReturnSuccess, let buffer = pixelBuffer else { return nil }

            CVPixelBufferLockBaseAddress(buffer, [])
        var context = CGContext(data: CVPixelBufferGetBaseAddress(buffer),
                                    width: Int(size.width),
                                    height: Int(size.height),
                                    bitsPerComponent: 8,
                                    bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                    space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)
            guard let cgImage = self.cgImage else { return nil }
            context?.draw(cgImage, in: CGRect(origin: .zero, size: size))
            CVPixelBufferUnlockBaseAddress(buffer, [])
        context = nil
            return buffer
        }
    
    func fixedOrientation() -> UIImage {
            if imageOrientation == .up { return self }
            UIGraphicsBeginImageContextWithOptions(size, false, scale)
            draw(in: CGRect(origin: .zero, size: size))
            let normalized = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return normalized ?? self
        }

    
    func resized(to size: CGSize) -> UIImage {
            UIGraphicsBeginImageContextWithOptions(size, false, 1.0)
            draw(in: CGRect(origin: .zero, size: size))
            let result = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return result ?? self
        }
    
    func isBlack() -> Bool {
        let resized = self.resize(250)
        guard let cgImage = resized.cgImage,
              let dataProvider = cgImage.dataProvider else
        {
            return false
        }

        let pixelData = dataProvider.data
        let data: UnsafePointer<UInt8> = CFDataGetBytePtr(pixelData)
        let imageWidth = Int(resized.size.width)
        let imageHeight = Int(resized.size.height)
        let staticNum = -1
        var oldR = staticNum
        var oldG = staticNum
        var oldB = staticNum
        for x in 0..<imageWidth {
            for y in 0..<imageHeight {
                let pixelIndex = ((imageWidth * y) + x) * 4
                let r = data[pixelIndex]
                let g = data[pixelIndex + 1]
                let b = data[pixelIndex + 2]
                if oldR != staticNum {
                    if r != oldR || g != oldG || b != oldB {
                       return false
                    }
                }
                oldR = Int(r)
                oldG = Int(g)
                oldB = Int(b)
            }
        }
        print("true true true true")
        return true
    }
    
    func scaledToMaxDimension(_ maxDimension: CGFloat) -> UIImage {
        let maxSide = max(size.width, size.height)
        let scaleFactor = maxDimension / maxSide
        
        // Don't scale if it's already small enough
        if scaleFactor >= 1.0 {
            return self
        }

        let newSize = CGSize(width: size.width * scaleFactor, height: size.height * scaleFactor)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1.0  // prevent @2x or @3x images
        let renderer = UIGraphicsImageRenderer(size: newSize, format: format)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

}


struct ImageCompressor {
    
    static func resizeAndCompressImage(image: UIImage, maxSizeInKbs: CGFloat, maxSize: CGFloat = 2000) -> UIImage? {
        let finalImage = image.resize(maxSize)
        if let data = compressImage(image: finalImage, maxKbSize: maxSizeInKbs) {
            print("Original Size:\(image.size) Resized:\(finalImage.size)")
            return UIImage(data: data)
        }
        return nil
    }
    
    static func compress(images: [UIImage], completion:@escaping ([Data]) -> Void) {
        var updatedImages: [Data] = []
        for image in images {
            let needResizing = max(image.size.height, image.size.width) > 2000
            let finalImage = needResizing ? image.resize(2000) : image
            print("Original Size:\(image.size) Resized:\(finalImage.size)")
            guard let data = compressImage(image: finalImage, maxKbSize: 150) else { continue }
            updatedImages.append(data)
        }
        completion(updatedImages)
    }
    static func compressImage(image: UIImage, maxKbSize: CGFloat) -> Data? {
        var compression = 1.0
        var data = image.jpegData(compressionQuality: compression)
        let sizeInByte: Int = Int((maxKbSize * 1000))
        while ((data?.count ?? 0) >  sizeInByte && compression > 0.05) {
            data = image.jpegData(compressionQuality: compression)
            compression = compression - 0.04
        }
        print("Compressions \(compression) SizeInKB \(data!.count / 1024)")
        return data
    }
}



