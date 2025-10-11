import SwiftUI

struct StartView: View {
    @StateObject var viewModel: LoginViewModel
    var body: some View {
        VStack {
            Text("ようこそ")
                .font(.honoka(size: 80))
                .padding(.vertical, 30)
            VStack {
                HStack {
                    Text("自宅")
                        .padding(4)
                        .background(Color.accent)
                        .foregroundColor(.background)
                        .cornerRadius(.infinity)
                    Text("であることを")
                }
                HStack {
                    Text("確認し")
                }
                HStack {
                    Text("この先の")
                    Text("操作")
                        .padding(4)
                        .background(Color.accent)
                        .foregroundColor(.background)
                        .cornerRadius(.infinity)
                    Text("を")
                }
                HStack {
                    Text("行なってください")
                }
            }
            .font(.honoka(size: 32))
            
            Image("house")
                .padding(.vertical, 20)
            Button(action: {
                viewModel.nextPage()
            }, label: {
                Text("始める")
                    .foregroundColor(.background)
                    .frame(width: 217, height: 86)
                    .background(Color.accent)
                    .font(.honoka(size: 36))
                    .cornerRadius(15)
            })
        }
        .foregroundColor(.brown)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
    }
}

#Preview {
    StartView(viewModel: LoginViewModel())
}
