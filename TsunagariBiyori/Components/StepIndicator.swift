import SwiftUI

struct StepIndicator: View {
    let isActive: Bool
    let isCompleted: Bool
    
    var body: some View {
        Rectangle()
            .fill(isActive || isCompleted ? Color.accent : Color.lightGray.opacity(0.3))
            .frame(height: 6)
            .cornerRadius(3)
    }
}
