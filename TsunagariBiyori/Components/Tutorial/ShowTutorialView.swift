//
//  ShowTutorialView.swift
//  TsunagariBiyori
//
//  Created by 大澤清乃 on 2025/10/12.
//

import SwiftUI

struct ShowTutorialView: View {
    @State var views = [
        TutorialView(image: Image(.snorlax), text: "First"),
        TutorialView(image: Image(.pikachu), text: "Second"),
        TutorialView(image: Image(.slowpoke), text: "Third"),
        TutorialView(image: Image(.magikarp), text: "Fourth"),
    ]
    
    var body: some View {
        PageView(views)
            .background(Color.gray)
            .edgesIgnoringSafeArea(.all)
    }
}

#Preview {
    ShowTutorialView()
}
