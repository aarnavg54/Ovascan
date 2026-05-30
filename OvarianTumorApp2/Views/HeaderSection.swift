import SwiftUI

struct HeaderSection: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Segmentation Tool")
                    .font(.system(size: 34, weight: .bold))
                Text("Ovarian Tumor Analysis")
                    .foregroundColor(.secondary)
            }

            Spacer()

            Circle()
                .fill(Color.blue.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(Text("AS").font(.headline))
        }
    }
}
