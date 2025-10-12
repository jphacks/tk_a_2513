//
//  ConvertUIImageToBase64.swift
//  TsunagariBiyori
//
//  Created by 大場史温 on 2025/10/12.
//

import Foundation
import SwiftUI

extension UIImage {
    // UIImageからBase64に変換
    func convertImageToBase64() -> String? {
        guard let imageData = self.jpegData(compressionQuality: 1.0) else { return nil }
        return imageData.base64EncodedString()
    }
    
    // Base64からUIImageに変換

}

extension String {
    func convertBase64ToImage() -> UIImage? {
        guard let imageData = Data(base64Encoded: self) else { return nil }
        return UIImage(data: imageData)
    }
}

// example
//let base64 = UIImage(named: "")?.convertImageToBase64()
//
//
//let uiimage = String("").convertBase64ToImage()
