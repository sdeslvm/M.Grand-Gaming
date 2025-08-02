import SwiftUI
import Foundation

struct MGrandGameEntryScreen: View {
    @StateObject private var loader: MGrandWebLoader

    init(loader: MGrandWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            MGrandWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                MGrandProgressIndicator(value: percent)
            case .failure(let err):
                MGrandErrorIndicator(err: err) // err теперь String
            case .noConnection:
                MGrandOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct MGrandProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            MGrandLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct MGrandErrorIndicator: View {
    let err: String // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct MGrandOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
