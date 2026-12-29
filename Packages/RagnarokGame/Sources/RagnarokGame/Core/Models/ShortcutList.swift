//
//  ShortcutList.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/9/10.
//

import RagnarokNetwork
import RagnarokPackets

private let columnCount = 9
private let visibleColumnCount = 8
private let rowCount = 4

struct ShortcutList: Equatable, Sendable {
    private(set) var rows: [[Shortcut]]

    /// The row the official client displays first.
    ///
    /// See `hotkey_rowshift`.
    var rowShift: Int

    /// The rows which hold at least one visible shortcut.
    var nonEmptyRows: [Int] {
        rows.indices.filter { row in
            !rows[row].prefix(visibleColumnCount).allSatisfy({ $0 == .empty })
        }
    }

    init() {
        let row: [Shortcut] = Array(repeating: .empty, count: columnCount)
        rows = Array(repeating: row, count: rowCount)
        rowShift = 0
    }

    mutating func update(from packet: PACKET_ZC_SHORTCUT_KEY_LIST) {
        guard packet.tab == 0 else {
            return
        }

        rows = (0..<rowCount).map { row in
            let start = row * columnCount
            return packet.hotkey[start..<(start + columnCount)].map(Shortcut.init(from:))
        }
        rowShift = Int(packet.rotate)
    }

    /// Assigns `shortcut` to the slot at `row` and `column`, clearing any other slot of
    /// the same row that already holds it.
    mutating func setShortcut(_ shortcut: Shortcut, atRow row: Int, column: Int) {
        if shortcut != .empty {
            for duplicateColumn in rows[row].indices
            where duplicateColumn != column && rows[row][duplicateColumn] == shortcut {
                rows[row][duplicateColumn] = .empty
            }
        }

        rows[row][column] = shortcut
    }

    /// The slots which differ from the ones of `shortcutList`.
    func changes(from shortcutList: ShortcutList) -> [ShortcutChange] {
        var changes: [ShortcutChange] = []

        for (row, shortcuts) in rows.enumerated() {
            for (column, shortcut) in shortcuts.enumerated()
            where shortcut != shortcutList.rows[row][column] {
                let change = ShortcutChange(index: row * columnCount + column, shortcut: shortcut)
                changes.append(change)
            }
        }

        return changes
    }
}
