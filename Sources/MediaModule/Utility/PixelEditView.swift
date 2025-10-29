//
//  PixelEditView.swift
//  Timelapse+
//
//  Created by Kuldeep Tanwar on 23/06/25.
//
import UIKit
@MainActor
class PixelEditView: UIView {
    
    enum BackgroundStyle {
        case white
        case black
        case solid(UIColor)
        case checkerboard(tileSize: CGFloat)
    }
    
    let originalImage: UIImage
    private let workingImage: UIImage
    private let workingImageSize: CGSize
    
    private var displayImage: UIImage?
    private var context: CGContext!
    private var pixelBuffer: UnsafeMutablePointer<UInt8>!
    
    private var lastTouchPoint: CGPoint?
    private var maskInitialized = false
    
    var brushSize: CGFloat = 100
    var isEraser: Bool = true // Toggle between erasing and selecting for inpainting
    
    var backgroundStyle: BackgroundStyle = .checkerboard(tileSize: 10.0)
    var eraseColor: (r: UInt8, g: UInt8, b: UInt8, a: UInt8) = (0, 0, 0, 0)
    var selectedBGColor: UIColor = AppColors.clear
    
    var normalizedErasePoints: [CGPoint] = []
    var strokes: [([CGPoint], CGFloat)] = [] // Each stroke includes points and the brush size used
    var redoStack: [([CGPoint], CGFloat)] = []
    
    var btnUndo: UIButton?
    var btnRedo: UIButton?
    
    // MARK: - Init
    
    init(originalImage: UIImage, workingImage: UIImage, brushSize: CGFloat, isEraser: Bool, undo: UIButton, redo: UIButton) {
        self.originalImage = originalImage
        self.workingImage = workingImage
        self.workingImageSize = CGSize(width: workingImage.cgImage!.width, height: workingImage.cgImage!.height)
        super.init(frame: .zero)
        self.isUserInteractionEnabled = true
        self.backgroundColor = AppColors.clear
        self.contentMode = .scaleAspectFit
        self.brushSize = brushSize
        self.isEraser = isEraser
        self.btnUndo = undo
        self.btnRedo = redo
        setupUndoRedo()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @MainActor
    deinit {
        print("PixelEditView deinitialized")

        // Safely deallocate and nil out pointers
        pixelBuffer = nil
        context = nil
    }
    
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if !maskInitialized {
            initializeBuffer()
            maskInitialized = true
            applyBufferToImage()
            setNeedsDisplay()
        }
    }
    
    // MARK: - Image + Buffer Setup
    
    private func initializeBuffer() {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
        
        context = CGContext(data: nil,
                            width: Int(workingImageSize.width),
                            height: Int(workingImageSize.height),
                            bitsPerComponent: 8,
                            bytesPerRow: Int(workingImageSize.width) * 4,
                            space: colorSpace,
                            bitmapInfo: bitmapInfo)
        
        guard let cgImage = workingImage.cgImage else { return }
        if isEraser {
            context.draw(cgImage, in: CGRect(origin: .zero, size: workingImageSize))
        }
        pixelBuffer = context.data?.assumingMemoryBound(to: UInt8.self)
    }
    
    private func applyBufferToImage() {
        guard let cgImage = context.makeImage() else { return }
        displayImage = UIImage(cgImage: cgImage)
    }
    
    // MARK: - Drawing
    
    override func draw(_ rect: CGRect) {
        let imageRect = aspectFitRect(for: workingImageSize, in: bounds)
        if !isEraser {
            UIColor.clear.setFill()
            UIRectFill(imageRect)
            displayImage?.draw(in: imageRect)
            return
        }
        // Draw background only in imageRect
        switch backgroundStyle {
        case .white:
            UIColor.white.setFill()
            UIRectFill(imageRect)
            eraseColor = (255, 255, 255, 255)
            selectedBGColor = AppColors.white
            break
            
        case .black:
            UIColor.black.setFill()
            UIRectFill(imageRect)
            eraseColor = (0, 0, 0, 255)
            selectedBGColor = AppColors.black
            break
            
        case .solid(let color):
            color.setFill()
            UIRectFill(imageRect)
            selectedBGColor = color
            var red: CGFloat = 0
            var green: CGFloat = 0
            var blue: CGFloat = 0
            var alpha: CGFloat = 0
            if color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
                eraseColor = (
                    UInt8(max(0, min(255, red * 255))),
                    UInt8(max(0, min(255, green * 255))),
                    UInt8(max(0, min(255, blue * 255))),
                    UInt8(max(0, min(255, alpha * 255)))
                )
            } else {
                // Fallback for non-RGB color
                eraseColor = (0, 0, 0, 255) // or use color.cgColor.components safely
            }
            break
            
        case .checkerboard(let tileSize):
            drawCheckerboard(in: imageRect, tileSize: tileSize)
            eraseColor = (0, 0, 0, 0)
            selectedBGColor = AppColors.clear
            break
            
        }
        
        let adjustedRect = imageRect.insetBy(dx: -0.7, dy: -0.7 )
        displayImage?.draw(in: adjustedRect)
    }
    
    private func drawCheckerboard(in rect: CGRect, tileSize: CGFloat) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        for y in stride(from: rect.minY, to: rect.maxY, by: tileSize) {
            for x in stride(from: rect.minX, to: rect.maxX, by: tileSize) {
                let isWhite = Int(x / tileSize + y / tileSize).isMultiple(of: 2)
                (isWhite ? UIColor.white : UIColor.lightGray).setFill()
                let width = min(tileSize, rect.maxX - x)
                let height = min(tileSize, rect.maxY - y)
                
                context.fill(CGRect(x: x, y: y, width: width, height: height))
            }
        }
    }
    
    // MARK: - Touch Handling
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        normalizedErasePoints = []
        handleTouch(touches)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        handleTouch(touches)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        lastTouchPoint = nil
        if !normalizedErasePoints.isEmpty {
            strokes.append((normalizedErasePoints, brushSize * imageScale))
            redoStack.removeAll()
            if isEraser {
                setupUndoRedo()
            }
        }
    }
    
    private func handleTouch(_ touches: Set<UITouch>) {
        guard let pt = touches.first?.location(in: self) else { return }
        let currPt = convertPointToImageSpace(pt)
        let normalized = CGPoint(x: currPt.x / workingImageSize.width, y: currPt.y / workingImageSize.height)
        normalizedErasePoints.append(normalized)
        
        if let last = lastTouchPoint {
            drawSmoothLine(from: last, to: currPt, brushSize: brushSize)
        } else {
            applyBrush(at: currPt, brushSize: brushSize)
        }
        lastTouchPoint = currPt
        applyBufferToImage()
        setNeedsDisplay()
    }
    
    // MARK: - Brush Application
    
    private func applyBrush(at point: CGPoint, brushSize: CGFloat) {
        let scaledBrushSize = brushSize * imageScale
        let radius = Int(scaledBrushSize / 2)
        let centerX = Int(point.x)
        let centerY = Int(point.y)
        
        for y in -radius...radius {
            for x in -radius...radius {
                if x * x + y * y <= radius * radius {
                    let px = centerX + x
                    let py = centerY + y
                    if px >= 0 && py >= 0 && px < Int(workingImageSize.width) && py < Int(workingImageSize.height) {
                        if isEraser {
                            let offset = (py * Int(workingImageSize.width) + px) * 4
                            pixelBuffer[offset + 0] = 0
                            pixelBuffer[offset + 1] = 0
                            pixelBuffer[offset + 2] = 0
                            pixelBuffer[offset + 3] = 0
                        } else {
                            let offset = (py * Int(workingImageSize.width) + px) * 4
                            pixelBuffer[offset + 0] = 231
                            pixelBuffer[offset + 1] = 51
                            pixelBuffer[offset + 2] = 60
                            pixelBuffer[offset + 3] = 60
                        }
                    }
                }
            }
        }
    }
    
    private func drawSmoothLine(from start: CGPoint, to end: CGPoint, brushSize: CGFloat) {
        let distance = hypot(end.x - start.x, end.y - start.y)
        let scaledBrushSize = brushSize * imageScale
        let steps = max(Int(distance / (scaledBrushSize * 2 / 8)), 1)
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let x = start.x + (end.x - start.x) * t
            let y = start.y + (end.y - start.y) * t
            let pt = CGPoint(x: x, y: y)
            applyBrush(at: pt, brushSize: brushSize)
            normalizedErasePoints.append(CGPoint(x: pt.x / workingImageSize.width, y: pt.y / workingImageSize.height))
        }
    }
    
    // MARK: - Coordinate Helpers
    
    func setupUndoRedo() {
        if strokes.isEmpty {
            btnUndo?.tintColor = AppColors.undoRedoDeactive
        } else {
            btnUndo?.tintColor = AppColors.undoRedoActive
        }
        
        if redoStack.isEmpty {
            btnRedo?.tintColor = AppColors.undoRedoDeactive
        } else {
            btnRedo?.tintColor = AppColors.undoRedoActive
        }
    }
    
    private func aspectFitRect(for imageSize: CGSize, in bounds: CGRect) -> CGRect {
        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let width = imageSize.width * scale
        let height = imageSize.height * scale
        let x = bounds.midX - width / 2
        let y = bounds.midY - height / 2
        return CGRect(x: x, y: y, width: width, height: height)
    }
    
    private func convertPointToImageSpace(_ point: CGPoint) -> CGPoint {
        let imageRect = aspectFitRect(for: workingImageSize, in: bounds)
        let x = (point.x - imageRect.origin.x) / imageRect.width * workingImageSize.width
        let y = (point.y - imageRect.origin.y) / imageRect.height * workingImageSize.height
        return CGPoint(x: x, y: y)
    }
    
    private var imageScale: CGFloat {
        let imageRect = aspectFitRect(for: workingImageSize, in: bounds)
        return workingImageSize.width / imageRect.width
    }
    
    func undo() {
        guard let last = strokes.popLast() else { return }
        redoStack.append(last)
        redrawFromStrokes()
        setupUndoRedo()
    }
    
    func redo() {
        guard let redoStroke = redoStack.popLast() else { return }
        strokes.append(redoStroke)
        redrawFromStrokes()
        setupUndoRedo()
    }
    
    func resetSelection() {
        strokes.removeAll()
        redrawFromStrokes()
    }
    
    private func redrawFromStrokes() {
        context.clear(CGRect(origin: .zero, size: workingImageSize))
        guard let cgImage = workingImage.cgImage else { return }
        if isEraser {
            context.draw(cgImage, in: CGRect(origin: .zero, size: workingImageSize))
        }
        
        
        for (strokePoints, strokeBrushSize) in strokes {
            for point in strokePoints {
                let imgPoint = CGPoint(x: point.x * workingImageSize.width, y: point.y * workingImageSize.height)
                applyBrush(at: imgPoint, brushSize: strokeBrushSize / imageScale)
            }
        }
        
        applyBufferToImage()
        setNeedsDisplay()
    }
    
    func calculateBoundingRect() -> CGRect {
        guard !normalizedErasePoints.isEmpty else { return .zero }
        
        var minX = CGFloat.greatestFiniteMagnitude
        var minY = CGFloat.greatestFiniteMagnitude
        var maxX = CGFloat.leastNormalMagnitude
        var maxY = CGFloat.leastNormalMagnitude
        
        for point in normalizedErasePoints {
            minX = min(minX, point.x)
            minY = min(minY, point.y)
            maxX = max(maxX, point.x)
            maxY = max(maxY, point.y)
        }
        
        // Create bounding rect
        var boundingRect = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        
        // Add padding based on brush size
        let margin: CGFloat = brushSize * 1.5
        boundingRect = boundingRect.insetBy(dx: -margin, dy: -margin)
        
        // Clamp to image/view bounds
        boundingRect.origin.x = max(boundingRect.origin.x, bounds.minX)
        boundingRect.origin.y = max(boundingRect.origin.y, bounds.minY)
        boundingRect.size.width = min(boundingRect.size.width, bounds.maxX - boundingRect.origin.x)
        boundingRect.size.height = min(boundingRect.size.height, bounds.maxY - boundingRect.origin.y)
        
        return boundingRect
    }
    
    
    // MARK: - Export Methods
    
    func exportErasedImage() -> UIImage? {
        applyBufferToImage()
        return displayImage
    }
    
    func exportErasedImageWithColorBG() -> UIImage? {
        guard let originalCG = self.originalImage.cgImage else { return nil }

        let fullSize = CGSize(width: originalCG.width, height: originalCG.height)
        let rect = CGRect(origin: .zero, size: fullSize)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: Int(fullSize.width),
            height: Int(fullSize.height),
            bitsPerComponent: 8,
            bytesPerRow: Int(fullSize.width) * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        context.draw(originalCG, in: rect)

        guard let buffer = context.data?.assumingMemoryBound(to: UInt8.self) else { return nil }

        for (points, strokeBrushSize) in strokes {
            for point in points {
                let imgPt = CGPoint(x: point.x * fullSize.width,
                                    y: point.y * fullSize.height)

                let brushScale = fullSize.width / workingImageSize.width
                let radius = Int((strokeBrushSize * brushScale) / 2)

                let cx = Int(imgPt.x)
                let cy = Int(imgPt.y)

                for y in -radius...radius {
                    for x in -radius...radius {
                        if x * x + y * y <= radius * radius {
                            let px = cx + x
                            let py = cy + y
                            if px >= 0, py >= 0,
                               px < Int(fullSize.width), py < Int(fullSize.height) {
                                let offset = (py * Int(fullSize.width) + px) * 4
                                buffer[offset + 0] = 0
                                buffer[offset + 1] = 0
                                buffer[offset + 2] = 0
                                buffer[offset + 3] = 0 // transparent
                            }
                        }
                    }
                }
            }
        }

        guard let foregroundImage = context.makeImage() else { return nil }

        guard let finalContext = CGContext(
            data: nil,
            width: Int(fullSize.width),
            height: Int(fullSize.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        finalContext.setFillColor(selectedBGColor.cgColor)
        finalContext.fill(rect)

        finalContext.draw(foregroundImage, in: rect)

        guard let finalCGImage = finalContext.makeImage() else { return nil }
        return UIImage(cgImage: finalCGImage)
    }

    
    func exportErasedOriginalImage() -> UIImage? {
        guard let originalCG = workingImage.cgImage else { return nil }
        
        let fullSize = CGSize(width: originalCG.width, height: originalCG.height)
        
        guard let context = CGContext(
            data: nil,
            width: Int(fullSize.width),
            height: Int(fullSize.height),
            bitsPerComponent: 8,
            bytesPerRow: Int(fullSize.width) * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        let rect = CGRect(origin: .zero, size: fullSize)
        context.draw(originalCG, in: rect)
        guard let buffer = context.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
        for (points, strokeBrushSize) in strokes {
            for point in points {
                let imgPt = CGPoint(x: point.x * fullSize.width, y: point.y * fullSize.height)
                let radius = Int((strokeBrushSize * (fullSize.width / bounds.width)) / 2)
                
                let cx = Int(imgPt.x)
                let cy = Int(imgPt.y)
                
                for y in -radius...radius {
                    for x in -radius...radius {
                        if x * x + y * y <= radius * radius {
                            let px = cx + x
                            let py = cy + y
                            if px >= 0 && py >= 0 && px < Int(fullSize.width) && py < Int(fullSize.height) {
                                let offset = (py * Int(fullSize.width) + px) * 4
                                buffer[offset + 0] = 0
                                buffer[offset + 1] = 0
                                buffer[offset + 2] = 0
                                buffer[offset + 3] = 0
                            }
                        }
                    }
                }
            }
        }
        
        // Loop through each pixel
        for y in 0..<Int(fullSize.height) {
            for x in 0..<Int(fullSize.width) {
                let offset = (y * Int(fullSize.width) + x) * 4
                let alpha = buffer[offset + 3]
                if isEraser {
                    if alpha == 0 {
                        buffer[offset + 0] = eraseColor.r
                        buffer[offset + 1] = eraseColor.g
                        buffer[offset + 2] = eraseColor.b
                        buffer[offset + 3] = eraseColor.a
                    }
                } else {
                    if alpha == 0 {
                        buffer[offset + 0] = 255
                        buffer[offset + 1] = 255
                        buffer[offset + 2] = 255
                        buffer[offset + 3] = 255
                    } else {
                        buffer[offset + 0] = 0
                        buffer[offset + 1] = 0
                        buffer[offset + 2] = 0
                        buffer[offset + 3] = 255
                    }
                }
            }
        }
        
        guard let erasedCG = context.makeImage() else { return nil }
        return UIImage(cgImage: erasedCG)
    }
}
