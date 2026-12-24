//
//  RSMModelTextureAnimationComponent.swift
//  RagnarokReality
//
//  Created by Leon Li on 2026/12/23.
//

import RagnarokRenderAssets
import RealityKit

public struct RSMModelTextureAnimationComponent: Component {
    var nodeIndex: Int
    var materialTextureIndices: [Int]
    var animation: RSMModelAnimation
    var playbackState: RSMModelPlaybackState
}
