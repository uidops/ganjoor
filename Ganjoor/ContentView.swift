import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(alignment: .trailing, spacing: 18) {
            Text("گنجور")
                .font(.largeTitle.bold())

            Text("برای نمایش بیت تازه، ویجت Ganjoor را به دسکتاپ اضافه کنید.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)

            Divider()

            Text("ویجت هر دقیقه درخواست تازه‌ای به c.ganjoor.net می‌فرستد و بیت و نام شاعر را نمایش می‌دهد.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .padding(32)
        .frame(width: 460)
        .frame(minHeight: 240)
    }
}
