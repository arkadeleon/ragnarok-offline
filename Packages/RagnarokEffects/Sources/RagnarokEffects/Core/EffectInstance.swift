//
//  EffectInstance.swift
//  RagnarokEffects
//
//  Created by Leon Li on 2026/11/20.
//

import Foundation
import RagnarokConstants

@MainActor
protocol EffectInstance: AnyObject {
    var id: UUID { get }
    var effectID: EffectID { get }
    var ownerObjectID: EffectTargetID? { get }
    var attachmentKey: EffectAttachmentKey { get }
    var isAlive: Bool { get }
    var forceRender: Bool { get set }

    func tick(context: EffectTickContext)
    func collect(into collector: inout EffectRenderCollector, context: EffectRenderContext)
    func stop()
}
