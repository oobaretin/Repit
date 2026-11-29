import Foundation

enum WidgetAppGroup {
    #if DEBUG
    /// Personal Team Debug — enable in entitlements when App Groups are configured.
    static let suiteName = "group.com.oobaretin.repit.native.dev"
    #else
    static let suiteName = "group.com.repit.app"
    #endif
}