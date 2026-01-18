import SwiftUI
import UIKit

struct MLExampleView: View {
    var body: some View {
        MLExampleViewControllerRepresentable()
            .navigationTitle("ML Inference Demo")
            .navigationBarTitleDisplayMode(.inline)
    }
}

struct MLExampleViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> MLExampleViewController {
        return MLExampleViewController()
    }
    
    func updateUIViewController(_ uiViewController: MLExampleViewController, context: Context) {
        // No updates needed
    }
}