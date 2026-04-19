import SwiftUI

@main
struct MVVMCleanTemplateApp: App {
    var body: some Scene {
        WindowGroup {
            UserListView(viewModel: DIContainer.shared.makeUserListViewModel())
        }
    }
}
