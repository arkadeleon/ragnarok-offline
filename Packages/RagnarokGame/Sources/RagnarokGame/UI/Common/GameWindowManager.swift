//
//  GameWindowManager.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/29.
//

import CoreGraphics
import Observation
import RagnarokNetwork

enum GameWindowID: Hashable, CaseIterable {
    // Persistent windows
    case status
    case equipment
    case inventory
    case skill
    case options

    // Transient windows
    case book
    case warpList
    case itemIdentify
    case itemComposition
    case itemRepair
    case weaponRefine
    case itemRefinement
    case itemRefinementProcess
    case itemMaking
    case itemMakingProcess
    case itemMerge
    case npcShop
    case npcShopDealType
    case storage

    var isTransient: Bool {
        switch self {
        case .status, .equipment, .inventory, .skill, .options:
            false
        default:
            true
        }
    }
}

enum GameWindowContent: Identifiable {
    // Persistent windows
    case status
    case equipment
    case inventory
    case skill
    case options

    // Transient windows
    case book(Book)
    case warpList(WarpList)
    case itemIdentify([Int])
    case itemComposition(ItemComposition)
    case itemRepair([RepairItem])
    case weaponRefine([WeaponRefineItem])
    case itemRefinement
    case itemRefinementProcess(ItemRefinement)
    case itemMaking(ItemMakingList)
    case itemMakingProcess(Int)
    case itemMerge([Int])
    case npcShop(NPCShop)
    case npcShopDealType(UInt32)
    case storage(Storage)

    var id: GameWindowID {
        switch self {
        case .status: .status
        case .equipment: .equipment
        case .inventory: .inventory
        case .skill: .skill
        case .options: .options
        case .book: .book
        case .warpList: .warpList
        case .itemIdentify: .itemIdentify
        case .itemComposition: .itemComposition
        case .itemRepair: .itemRepair
        case .weaponRefine: .weaponRefine
        case .itemRefinement: .itemRefinement
        case .itemRefinementProcess: .itemRefinementProcess
        case .itemMaking: .itemMaking
        case .itemMakingProcess: .itemMakingProcess
        case .itemMerge: .itemMerge
        case .npcShop: .npcShop
        case .npcShopDealType: .npcShopDealType
        case .storage: .storage
        }
    }
}

struct GameWindowState {
    var offset: CGSize = .zero
}

@MainActor
@Observable
final class GameWindowManager {
    private(set) var openWindows: [GameWindowContent] = []
    private(set) var windowStates: [GameWindowID : GameWindowState] = [:]

    var topWindow: GameWindowID? {
        openWindows.last?.id
    }

    func isOpen(_ windowID: GameWindowID) -> Bool {
        openWindows.contains(where: { $0.id == windowID })
    }

    func window(for windowID: GameWindowID) -> GameWindowContent? {
        openWindows.first(where: { $0.id == windowID })
    }

    func offset(for windowID: GameWindowID) -> CGSize {
        windowStates[windowID]?.offset ?? .zero
    }

    func open(_ window: GameWindowContent) {
        if let index = openWindows.firstIndex(where: { $0.id == window.id }) {
            openWindows.remove(at: index)
            openWindows.append(window)
            return
        }

        if windowStates[window.id] == nil {
            windowStates[window.id] = GameWindowState(offset: nextDefaultOffset())
        }

        openWindows.append(window)
    }

    @discardableResult
    func close(_ windowID: GameWindowID) -> GameWindowContent? {
        guard let index = openWindows.firstIndex(where: { $0.id == windowID }) else {
            return nil
        }
        return openWindows.remove(at: index)
    }

    func closeTransientWindows() {
        openWindows.removeAll(where: { $0.id.isTransient })
    }

    func toggle(_ window: GameWindowContent, isCompact: Bool) {
        if isCompact {
            if topWindow == window.id {
                close(window.id)
            } else {
                open(window)
            }
        } else {
            if isOpen(window.id) {
                close(window.id)
            } else {
                open(window)
            }
        }
    }

    func bringToFront(_ windowID: GameWindowID) {
        guard openWindows.last?.id != windowID,
              let index = openWindows.firstIndex(where: { $0.id == windowID }) else {
            return
        }

        let window = openWindows.remove(at: index)
        openWindows.append(window)
    }

    func move(_ windowID: GameWindowID, toOffset offset: CGSize) {
        windowStates[windowID, default: GameWindowState()].offset = offset
    }

    private func nextDefaultOffset() -> CGSize {
        let step: CGFloat = 24
        let maxSteps = 5

        for stepIndex in 0..<maxSteps {
            let candidateOffset = CGSize(
                width: CGFloat(stepIndex) * step,
                height: CGFloat(stepIndex) * step
            )
            let isOccupied = openWindows.contains { window in
                let existing = offset(for: window.id)
                return abs(existing.width - candidateOffset.width) < 12 && abs(existing.height - candidateOffset.height) < 12
            }
            if !isOccupied {
                return candidateOffset
            }
        }

        return .zero
    }
}
