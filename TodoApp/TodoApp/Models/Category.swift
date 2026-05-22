import Foundation
import SwiftUI

struct TodoCategory: Identifiable, Codable {
    var id       = UUID()
    var name     : String
    var colorHex : String
    var icon     : String

    var color: Color { Color(hex: colorHex) }

    static let defaults: [TodoCategory] = [
        TodoCategory(name: "Personal",  colorHex: "0A84FF", icon: "person.fill"),
        TodoCategory(name: "Work",      colorHex: "FF9F0A", icon: "briefcase.fill"),
        TodoCategory(name: "Shopping",  colorHex: "30D158", icon: "cart.fill"),
        TodoCategory(name: "Health",    colorHex: "FF375F", icon: "heart.fill"),
        TodoCategory(name: "Study",     colorHex: "BF5AF2", icon: "book.fill"),
        TodoCategory(name: "Finance",   colorHex: "FFD60A", icon: "dollarsign.circle.fill"),
    ]
}
