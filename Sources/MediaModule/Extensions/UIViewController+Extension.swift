//
//  UIViewController + Extension.swift
//  Wallpaper Shuffle
//
//  Created by Kuldeep Tanwar on 10/08/22.
//

import UIKit

extension UIViewController {
    
    func isSimulator() -> Bool {
        #if targetEnvironment(simulator)
            return true
        #endif
        return false
    }
    
    func showAlert(_ title: String?,
                   message: String?,
                   actions: [UIAlertAction] = [],
                   handler: ((UIAlertAction) -> Void)? = nil,
                   textFields: [((UITextField) -> Void)] = []) {
            
        DispatchQueue.main.async {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            if actions.isEmpty {
                alert.addAction(UIAlertAction(title: "Okay", style: .default, handler: handler))
            } else {
                for action in actions {
                    alert.addAction(action)
                }
            }
            for textField in textFields {
                alert.addTextField(configurationHandler: textField)
            }
            self.present(alert, animated: true)
        }
            
    }
    
    func showActionSheet(_ title: String?, message: String?, actions: [UIAlertAction], sourceView: UIView? = nil) {
        let alert = UIAlertController(title: title,
                                      message: message,
                                      preferredStyle: .actionSheet)
        for action in actions {
            alert.addAction(action)
        }
        let cancel = UIAlertAction(title: "Cancel", style: .cancel) { _ in
            alert.dismiss(animated: true)
        }
        
        if let popoverPresentationController = alert.popoverPresentationController {
            let viewForAlert = sourceView ?? self.view
            popoverPresentationController.sourceView = viewForAlert
            popoverPresentationController.sourceRect = CGRect(x: viewForAlert!.bounds.midX, y: viewForAlert!.bounds.midY, width: 0, height: 0)
        }
        
        alert.addAction(cancel)
        present(alert, animated: true)
    }
    
    /// Method to hide keyboard when user taps anywhere around the screen
    func hideUserKeyboardWhenTappedAround() {
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(UIViewController.dismissUserKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    /// To load xib having same nib name as class
    /// - Returns: Returns viewcontroller
    static func loadNib() -> Self {
        func instantiateFromNib<T: UIViewController>() -> T {
            let bundle = Bundle.module
            return T.init(nibName: String(describing: T.self), bundle: Bundle.module)
        }

        return instantiateFromNib()
    }
    
    /// Returns a nib embeded in navigation controller
    /// - Returns: Returns UINavigationController with the nib as RootViewController
    static func embedNavigationControllerToNib() -> UINavigationController {
        let controller = loadNib()
        return UINavigationController(rootViewController: controller)
    }
    
    /// Abstract method to push view controller with fullscreen
    /// - Parameters:
    ///   - controller: View Controller
    ///   - isFullScreen: To present controller in full screen
    func pushController(_ controller: UIViewController, isFullScreen: Bool = true) {
        controller.modalPresentationStyle = isFullScreen ? .fullScreen : .automatic
        self.navigationController?.pushViewController(controller, animated: true)
    }
    
    /// To end editing for view
    @objc func dismissUserKeyboard() {
        view.endEditing(true)
    }
    
    /// Get VIew Controller from storyboard
    /// - Parameters:
    ///   - vController: View controller
    ///   - storyboard: Storyboard name if specific (Main is default)
    class func getController <T: UIViewController> (_ vController: T.Type, _ storyboard: String? = nil) -> T? {
        let sBoard = UIStoryboard(name: storyboard ?? "Main", bundle: nil)
        guard let vcId = NSStringFromClass(vController).components(separatedBy: ".").last else {
            return UIViewController() as? T
        }
        return sBoard.instantiateViewController(withIdentifier: vcId) as? T
    }
    
    // Add notifications for keyboard
    func addKeyboardObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardNotification(notification:)),
                                               name: UIResponder.keyboardWillChangeFrameNotification,
                                               object: nil)
    }
    // Remove notifications for keyboard
    func removeKeyboardObserver() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }

    // This method will notify when keyboard appears/ dissapears
    @objc func keyboardNotification(notification: NSNotification) {
        var kRect = (notification.userInfo![UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        guard let window = self.view.window else { return }
        kRect = window.convert(kRect, to: self.view)
        let animationOption = (notification.userInfo![UIResponder.keyboardAnimationCurveUserInfoKey] as! UInt)
        let animationDuration = (notification.userInfo![UIResponder.keyboardAnimationDurationUserInfoKey] as! CGFloat)
        let position = self.view.frame.height - kRect.minY
        self.keyboardUpdated(frame: kRect, currentHeight: position, animation: animationOption, duration: animationDuration)
    }
    // Selector that is called when keyboard appears, useful for overriding in view controller
    @objc func keyboardUpdated(frame: CGRect, currentHeight: CGFloat, animation: UInt, duration: CGFloat) { }
    
    @IBAction func dismissController() {
        dismiss(animated: true)
    }
    @IBAction func popController() {
        self.navigationController?.popViewController(animated: true)
    }

    
}

private var activityIndicatorTag: Int { return 999999 } // Unique tag to find/remove the indicator later
extension UIViewController {

    /// Show a loading spinner centered in the current view controller
    func showLoadingIndicator(style: UIActivityIndicatorView.Style = .large, color: UIColor = .white, backgroundColor: UIColor = UIColor.black.withAlphaComponent(0.2)) {
        // Avoid adding another indicator if one already exists
        if view.viewWithTag(activityIndicatorTag) != nil { return }

        // Create overlay view
        let overlayView = UIView(frame: view.bounds)
        overlayView.backgroundColor = backgroundColor
        overlayView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        overlayView.tag = activityIndicatorTag

        // Create activity indicator
        let activityIndicator = UIActivityIndicatorView(style: style)
        activityIndicator.color = color
        activityIndicator.center = overlayView.center
        activityIndicator.startAnimating()

        overlayView.addSubview(activityIndicator)
        view.addSubview(overlayView)
    }

    /// Hide the loading spinner if it exists
    func hideLoadingIndicator() {
        if let overlayView = view.viewWithTag(activityIndicatorTag) {
            overlayView.removeFromSuperview()
        }
    }
}

