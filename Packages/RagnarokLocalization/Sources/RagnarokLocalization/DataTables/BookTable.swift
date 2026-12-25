//
//  BookTable.swift
//  RagnarokLocalization
//
//  Created by Leon Li on 2026/12/25.
//

import Foundation

public struct BookContent: Decodable, Equatable, Sendable {
    /// A color in `#RRGGBB` format.
    public var backgroundColor: String?
    public var pages: [String]

    public var pageCount: Int {
        pages.count
    }

    public init(backgroundColor: String? = nil, pages: [String]) {
        self.backgroundColor = backgroundColor
        self.pages = pages.isEmpty ? [""] : pages
    }
}

final public class BookTable: Sendable {
    let booksByID: [Int : BookContent]

    public init(locale: Locale = .current) {
        guard let url = Bundle.module.url(forResource: "Book", withExtension: "json", locale: locale) else {
            self.booksByID = [:]
            return
        }

        do {
            let decoder = JSONDecoder()
            let data = try Data(contentsOf: url)
            self.booksByID = try decoder.decode([Int : BookContent].self, from: data)
        } catch {
            self.booksByID = [:]
        }
    }

    public func localizedBookContent(forBookID bookID: Int) -> BookContent? {
        booksByID[bookID]
    }
}
