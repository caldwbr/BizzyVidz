import SwiftUI

@main
struct BizzyVidzApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        DocumentGroup(newDocument: BizzyVidzDocument()) { file in
            MainEditorView(document: file.$document)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Export Video...") {
                    NotificationCenter.default.post(name: .exportVideo, object: nil)
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
            }
        }
    }
}

extension Notification.Name {
    static let exportVideo = Notification.Name("exportVideo")
}


//import SwiftUI
//
//@main
//struct BizzyVidzApp: App {
//    var body: some Scene {
//        DocumentGroup(newDocument: BizzyVidzDocument()) { file in
//            MainEditorView(document: file.$document)
//        }
//        .windowToolbarStyle(.unified)
//        .windowResizability(.contentSize)
//        .commands {
//            CommandGroup(after: .newItem) {
//                Button("Export Video...") {
//                    NotificationCenter.default.post(name: .exportVideo, object: nil)
//                }
//                .keyboardShortcut("e", modifiers: [.command, .shift])
//                
//                Divider()
//                
//                Button("Import Media...") {
//                    NotificationCenter.default.post(name: .importMedia, object: nil)
//                }
//                .keyboardShortcut("i", modifiers: [.command])
//            }
//        }
//    }
//}
//
//extension Notification.Name {
//    static let exportVideo = Notification.Name("exportVideo")
//    static let importMedia = Notification.Name("importMedia")
//}
