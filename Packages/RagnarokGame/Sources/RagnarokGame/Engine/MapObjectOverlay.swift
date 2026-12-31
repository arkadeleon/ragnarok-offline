//
//  MapObjectOverlay.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/30.
//

import CoreGraphics
import Observation
import RagnarokNetwork

struct MapObjectOverlay: Identifiable, Equatable {
    struct HPBar: Equatable {
        var hp: Int
        var maxHp: Int
        var sp: Int
        var maxSp: Int
        var objectType: MapObjectType
    }

    struct Name: Equatable {
        var text: String
        var objectType: MapObjectType
    }

    struct Chat: Equatable {
        var message: String
        var color: MessageCenter.MessageColor?
    }

    let id: GameObjectID
    var hpBar: HPBar?
    var hpBarPosition: CGPoint?
    var name: Name?
    var namePosition: CGPoint?
    var castProgress: Float?
    var castBarPosition: CGPoint?
    var chat: Chat?
    var chatPosition: CGPoint?
}

@MainActor
@Observable
final class MapObjectOverlayState {
    var overlays: [MapObjectOverlay] = []

    func update(overlays: [MapObjectOverlay]) {
        if self.overlays != overlays {
            self.overlays = overlays
        }
    }

    func removeAll() {
        overlays.removeAll()
    }
}
