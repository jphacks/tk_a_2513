import SwiftUI

struct ReactionButton: View {
    let icon: String
    let count: Int
    let text: String
    let activeColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
//                        .fill(isActive ? activeColor.opacity(0.5) : Color.lightGray.opacity(0.5))
                        .fill(activeColor).opacity(0.5)
                        .frame(width: 74, height: 74)

                    
                    VStack {
                        Image(systemName: icon)
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                        
                        Text(text)
                            .font(.honoka(size: 17))
                            .foregroundStyle(Color.brown)                            /*.foregroundStyle(isActive ? Color.white : Color.brown)*/
                    }
                }
                
                Text("\(count)")
                    .font(.honoka(size: 20))
                    .foregroundColor(Color.brown)
                    .shadow(radius: 5)
            }
        }
    }
}
