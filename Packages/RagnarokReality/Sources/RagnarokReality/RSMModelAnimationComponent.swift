//
//  RSMModelAnimationComponent.swift
//  RagnarokReality
//
//  Created by Leon Li on 2026/12/23.
//

import RagnarokRenderAssets
import RealityKit

public struct RSMModelAnimationComponent: Component {
    var animation: RSMModelAnimation
    var nodeAnimationResources: [Int : AnimationResource]
}
