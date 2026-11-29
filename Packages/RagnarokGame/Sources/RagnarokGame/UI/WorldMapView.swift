//
//  WorldMapView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/8/30.
//

import CoreGraphics
import RagnarokResources
import RagnarokScript
import SwiftUI

// Every world map image is this size, and the rects are pixels in it.
private let imageSize = CGSize(width: 1280, height: 1024)

// The map preview in the info window is this wide and tall.
private let previewSize: CGFloat = 150

private enum WorldMapMode: CaseIterable {
    case plain
    case mapPreviews
    case monsterLevels

    var name: String {
        switch self {
        case .plain: "plain"
        case .mapPreviews: "maps"
        case .monsterLevels: "levels"
        }
    }
}

struct WorldMapView: View {
    var currentMapName: String
    var onClose: () -> Void = {}

    @Environment(PlaySession.self) private var playSession
    @Environment(GameContext.self) private var gameContext

    @State private var worlds: [WorldViewData.World] = []
    @State private var selectedWorld: WorldViewData.World?
    @State private var selectedMode: WorldMapMode = .plain
    @State private var selectedMap: WorldViewData.Map?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let selectedWorld {
                WorldMapImageView(
                    world: selectedWorld,
                    mode: selectedMode,
                    currentMapName: currentMapName,
                    selectedMap: $selectedMap
                )
            }
        }
        .overlay(alignment: .topLeading) {
            Menu {
                ForEach(worlds, id: \.name) { world in
                    Button(world.name) {
                        selectedWorld = world
                    }
                }
            } label: {
                Text("world", bundle: #bundle)
            }
            .menuStyle(.button)
            .buttonStyle(.game)
            .frame(width: 60, height: 20)
            .padding(16)
            .disabled(worlds.isEmpty)
        }
        .overlay(alignment: .topTrailing) {
            Button(action: onClose) {
                Text("close", bundle: #bundle)
            }
            .buttonStyle(.game)
            .frame(width: 60, height: 20)
            .padding(16)
        }
        .overlay(alignment: .bottomLeading) {
            WorldMapInfoView(maps: selectableMaps, selectedMap: $selectedMap) { map in
                playSession.sendMessage("@warp \(map.mapName.mapNameStem)")
                onClose()
            }
            .padding(16)
        }
        .overlay(alignment: .bottomTrailing) {
            Menu {
                ForEach(WorldMapMode.allCases, id: \.self) { mode in
                    Button(mode.name) {
                        selectedMode = mode
                    }
                }
            } label: {
                Text("mode", bundle: #bundle)
            }
            .menuStyle(.button)
            .buttonStyle(.game)
            .frame(width: 60, height: 20)
            .padding(16)
        }
        .task {
            worlds = await gameContext.resourceManager.worldViewData().worlds
            selectedWorld = worlds.first
        }
        .onChange(of: selectedWorld) {
            selectedMap = nil
        }
    }

    // Floors of one dungeon are drawn on the same spot, so picking one map picks them all.
    private var selectableMaps: [WorldViewData.Map] {
        guard let selectedWorld, let selectedMap else {
            return []
        }
        return selectedWorld.groups.lazy.flatMap(\.maps).filter { $0.rect == selectedMap.rect }
    }
}

private struct WorldMapImageView: View {
    var world: WorldViewData.World
    var mode: WorldMapMode
    var currentMapName: String
    @Binding var selectedMap: WorldViewData.Map?

    @Environment(GameContext.self) private var gameContext

    @State private var worldImage: CGImage?

    @State private var viewport = WorldMapViewport()
    @GestureState private var gestureTransform = WorldMapViewport.Transform()

    var body: some View {
        GeometryReader { geometry in
            let fittedScale = min(geometry.size.width / imageSize.width, geometry.size.height / imageSize.height)
            let fittedMapSize = CGSize(width: imageSize.width * fittedScale, height: imageSize.height * fittedScale)
            let displayedViewport = viewport.applying(gestureTransform, containerSize: geometry.size, fittedMapSize: fittedMapSize)

            ZStack {
                if let worldImage {
                    Image(decorative: worldImage, scale: 1)
                        .resizable()
                }

                if mode == .mapPreviews {
                    WorldMapPreviewsView(world: world, fittedScale: fittedScale)
                }

                WorldMapOverlayView(
                    world: world,
                    currentMapName: currentMapName,
                    selectedMap: selectedMap,
                    showsMonsterLevels: mode == .monsterLevels,
                    fittedScale: fittedScale,
                    zoomScale: displayedViewport.zoomScale
                )
            }
            .frame(width: fittedMapSize.width, height: fittedMapSize.height)
            .scaleEffect(displayedViewport.zoomScale)
            .offset(displayedViewport.offset)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(.rect)
            .gesture(
                MagnifyGesture()
                    .simultaneously(with: DragGesture(minimumDistance: 8))
                    .updating($gestureTransform) { value, state, _ in
                        state = WorldMapViewport.Transform(
                            magnification: value.first?.magnification ?? 1,
                            anchor: value.first.map { CGPoint(x: $0.startAnchor.x, y: $0.startAnchor.y) },
                            translation: value.second?.translation ?? .zero
                        )
                    }
                    .onEnded { value in
                        let transform = WorldMapViewport.Transform(
                            magnification: value.first?.magnification ?? 1,
                            anchor: value.first.map { CGPoint(x: $0.startAnchor.x, y: $0.startAnchor.y) },
                            translation: value.second?.translation ?? .zero
                        )
                        viewport = viewport.applying(
                            transform,
                            containerSize: geometry.size,
                            fittedMapSize: fittedMapSize
                        )
                    }
            )
            .simultaneousGesture(
                SpatialTapGesture()
                    .onEnded { value in
                        selectedMap = map(
                            at: value.location,
                            viewport: displayedViewport,
                            containerSize: geometry.size,
                            fittedMapSize: fittedMapSize
                        )
                    }
            )
            .onChange(of: geometry.size) {
                viewport = viewport.clamped(containerSize: geometry.size, fittedMapSize: fittedMapSize)
            }
        }
        .clipped()
        .task(id: world.imageName) {
            worldImage = nil
            viewport = WorldMapViewport()

            let imagePath = ResourcePath.userInterfaceDirectory.appending([world.imageName])
            worldImage = try? await gameContext.resourceManager.image(at: imagePath).cgImage
        }
    }

    private func map(
        at location: CGPoint,
        viewport: WorldMapViewport,
        containerSize: CGSize,
        fittedMapSize: CGSize
    ) -> WorldViewData.Map? {
        guard let point = viewport.imagePoint(at: location, containerSize: containerSize, fittedMapSize: fittedMapSize, imageSize: imageSize) else {
            return nil
        }

        // Floors of one dungeon share a rect, so the first of them stands for the spot.
        return world.groups.lazy.flatMap(\.maps).first(where: { $0.rect.cgRect.contains(point) })
    }
}

private struct WorldMapOverlayView: View {
    var world: WorldViewData.World
    var currentMapName: String
    var selectedMap: WorldViewData.Map?
    var showsMonsterLevels: Bool
    var fittedScale: CGFloat
    var zoomScale: CGFloat

    var body: some View {
        Canvas { context, _ in
            for group in world.groups {
                guard let entrance = group.entrance else {
                    continue
                }

                for map in group.maps {
                    guard let line = connector(from: entrance.rect.scaled(by: fittedScale), to: map.rect.scaled(by: fittedScale)) else {
                        continue
                    }

                    context.stroke(line, with: .color(Color(#colorLiteral(red: 1, green: 0, blue: 0, alpha: 0.5))), lineWidth: strokeWidth)
                }
            }

            // Floors of the same dungeon often share a spot. Filling every one of
            // them would stack up to a solid box, so only the first is filled.
            var filledOrigins: Set<SIMD2<Int>> = []

            for group in world.groups {
                if let entrance = group.entrance {
                    let rect = entrance.rect
                    let path = Path(roundedRect: rect.scaled(by: fittedScale), cornerRadius: cornerRadius, style: .circular)
                    if filledOrigins.insert(SIMD2(rect.left, rect.top)).inserted {
                        context.fill(path, with: .color(Color(#colorLiteral(red: 1, green: 0, blue: 0, alpha: 0.4))))
                    }
                    context.stroke(path, with: .color(Color(#colorLiteral(red: 1, green: 0, blue: 0, alpha: 0.6))), lineWidth: strokeWidth)
                }

                for map in group.maps {
                    let rect = map.rect
                    let path = Path(roundedRect: rect.scaled(by: fittedScale), cornerRadius: cornerRadius, style: .circular)

                    guard group.isDungeon else {
                        context.stroke(path, with: .color(Color(#colorLiteral(red: 0.8666666667, green: 0.8666666667, blue: 0.8666666667, alpha: 0.4784313725))), lineWidth: strokeWidth)
                        continue
                    }

                    if filledOrigins.insert(SIMD2(rect.left, rect.top)).inserted {
                        context.fill(path, with: .color(Color(#colorLiteral(red: 1, green: 0, blue: 0, alpha: 0.4))))
                    }
                    context.stroke(path, with: .color(Color(#colorLiteral(red: 1, green: 0, blue: 0, alpha: 0.6))), lineWidth: strokeWidth)
                }
            }

            // A dungeon is named on the floors its entrance points to, not on the
            // entrance itself.
            for group in world.groups {
                guard let entrance = group.entrance, let map = group.maps.first else {
                    continue
                }

                let rect = map.rect.scaled(by: fittedScale)
                let text = Text(entrance.name)
                    .font(.game(size: 11 * fittedScale))
                    .foregroundStyle(Color.white)
                context.draw(text, at: CGPoint(x: rect.midX, y: rect.midY), anchor: .center)
            }

            if showsMonsterLevels {
                // A dungeon's level range covers all of its floors, so it is drawn
                // once, under the dungeon name.
                var labeledOrigins: Set<SIMD2<Int>> = []

                for group in world.groups {
                    guard let entrance = group.entrance,
                          !entrance.monsterLevel.isEmpty,
                          let map = group.maps.first else {
                        continue
                    }

                    labeledOrigins.insert(SIMD2(map.rect.left, map.rect.top))

                    let rect = map.rect.scaled(by: fittedScale)
                    draw(entrance.monsterLevel, in: rect, y: rect.minY + rect.height * 0.8, size: 8, context: context)
                }

                for group in world.groups where !group.isDungeon {
                    for map in group.maps where !map.monsterLevel.isEmpty {
                        guard labeledOrigins.insert(SIMD2(map.rect.left, map.rect.top)).inserted else {
                            continue
                        }

                        let rect = map.rect.scaled(by: fittedScale)
                        draw(map.monsterLevel, in: rect, y: rect.midY, size: 20, context: context)
                    }
                }
            }

            if let currentMap = world.groups.lazy.flatMap(\.maps).first(where: { $0.mapName.mapNameStem == currentMapName.mapNameStem }) {
                let path = Path(roundedRect: currentMap.rect.scaled(by: fittedScale), cornerRadius: cornerRadius, style: .circular)
                context.fill(path, with: .color(Color(#colorLiteral(red: 1, green: 0.5019607843, blue: 0, alpha: 0.5))))
                context.stroke(path, with: .color(Color(#colorLiteral(red: 0.8666666667, green: 0.8666666667, blue: 0.8666666667, alpha: 0.4784313725))), lineWidth: strokeWidth)
            }

            if let selectedMap {
                let path = Path(roundedRect: selectedMap.rect.scaled(by: fittedScale), cornerRadius: cornerRadius, style: .circular)
                context.fill(path, with: .color(Color(#colorLiteral(red: 0, green: 0.5019607843, blue: 1, alpha: 0.5))))
                context.stroke(path, with: .color(Color(#colorLiteral(red: 0.8666666667, green: 0.8666666667, blue: 0.8666666667, alpha: 0.4784313725))), lineWidth: strokeWidth)
            }
        }
    }

    private var strokeWidth: CGFloat {
        1 / zoomScale
    }

    private var cornerRadius: CGFloat {
        4 / zoomScale
    }

    // A line from the edge of a dungeon entrance to the edge of one of its floors.
    private func connector(from entrance: CGRect, to floor: CGRect) -> Path? {
        let start = CGPoint(x: entrance.midX, y: entrance.midY)
        let end = CGPoint(x: floor.midX, y: floor.midY)

        let distance = hypot(end.x - start.x, end.y - start.y)
        let angle = atan2(end.y - start.y, end.x - start.x)

        let startOffset = radius(of: entrance.size, at: angle)
        let endOffset = radius(of: floor.size, at: angle)
        guard distance > startOffset + endOffset else {
            return nil
        }

        var path = Path()
        path.move(to: CGPoint(x: start.x + cos(angle) * startOffset, y: start.y + sin(angle) * startOffset))
        path.addLine(to: CGPoint(x: end.x - cos(angle) * endOffset, y: end.y - sin(angle) * endOffset))
        return path
    }

    // The distance from the center of a rect to its edge along an angle.
    private func radius(of size: CGSize, at angle: CGFloat) -> CGFloat {
        let absCos = abs(cos(angle))
        let absSin = abs(sin(angle))

        if size.width * absSin <= size.height * absCos {
            return size.width / (2 * absCos)
        } else {
            return size.height / (2 * absSin)
        }
    }

    private func draw(_ monsterLevel: String, in rect: CGRect, y: CGFloat, size: CGFloat, context: GraphicsContext) {
        let text = Text(verbatim: "\(monsterLevel)")
            .font(.game(size: size * fittedScale, weight: .bold))
            .foregroundStyle(Color.white)
        context.draw(text, at: CGPoint(x: rect.midX, y: y), anchor: .center)
    }
}

private struct WorldMapPreviewsView: View {
    var world: WorldViewData.World
    var fittedScale: CGFloat

    var body: some View {
        ZStack {
            ForEach(maps, id: \.mapName) { map in
                let rect = map.rect.scaled(by: fittedScale)
                MapPreviewImage(map: map, thumbnailPixelSize: CGSize(width: 60, height: 60))
                    .frame(width: rect.width, height: rect.height)
                    .clipped()
                    .position(x: rect.midX, y: rect.midY)
            }
        }
    }

    private var maps: [WorldViewData.Map] {
        world.groups.filter { !$0.isDungeon }.flatMap(\.maps)
    }
}

private struct WorldMapInfoView: View {
    var maps: [WorldViewData.Map]
    @Binding var selectedMap: WorldViewData.Map?
    var teleportAction: (WorldViewData.Map) -> Void

    @Environment(GameContext.self) private var gameContext

    var body: some View {
        if let map = selectedMap {
            GameWindow {
                VStack(spacing: 4) {
                    MapPreviewImage(map: map)
                        .frame(width: previewSize, height: previewSize)
                        .background(Color(#colorLiteral(red: 0.06666666667, green: 0.06666666667, blue: 0.06666666667, alpha: 1)))
                        .clipped()

                    if maps.count > 1 {
                        MapStackThumbnails(maps: maps, selectedMap: map) { map in
                            selectedMap = map
                        }
                    }

                    Text(name(of: map))
                        .font(.game(weight: .bold))
                        .foregroundStyle(Color.gameLabel)
                        .frame(maxWidth: previewSize)

                    Text(map.mapName.mapNameStem)
                        .font(.game(size: 11))
                        .foregroundStyle(Color.gameLabel)

                    if !map.monsterLevel.isEmpty {
                        Text(verbatim: "Lv. \(map.monsterLevel)")
                            .font(.game(size: 11))
                            .foregroundStyle(Color.gameLabel)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(4)
            } bottomBar: {
                GameBottomBar {
                    Button {
                        teleportAction(map)
                    } label: {
                        Text("teleport", bundle: #bundle)
                    }
                    .buttonStyle(.game)
                    .frame(width: 60, height: 20)
                }
            }
            .gameWindowCloseAction {
                selectedMap = nil
            }
            .frame(width: previewSize + 8)
        }
    }

    private func name(of map: WorldViewData.Map) -> String {
        gameContext.mapInfoTable.localizedMapName(forMapName: map.mapName.mapNameStem) ?? map.name
    }
}

private struct MapStackThumbnails: View {
    var maps: [WorldViewData.Map]
    var selectedMap: WorldViewData.Map
    var selectAction: (WorldViewData.Map) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 4) {
                ForEach(maps, id: \.mapName) { map in
                    Button {
                        selectAction(map)
                    } label: {
                        MapPreviewImage(map: map, thumbnailPixelSize: CGSize(width: 30, height: 30))
                            .frame(width: 30, height: 30)
                            .background(Color(#colorLiteral(red: 0.06666666667, green: 0.06666666667, blue: 0.06666666667, alpha: 1)))
                            .clipShape(RoundedRectangle(cornerRadius: 2, style: .circular))
                            .overlay {
                                RoundedRectangle(cornerRadius: 2, style: .circular)
                                    .strokeBorder(map == selectedMap ? Color(#colorLiteral(red: 1, green: 0.8431372549, blue: 0, alpha: 1)) : Color(#colorLiteral(red: 0.4, green: 0.4, blue: 0.4, alpha: 1)))
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollIndicators(.hidden)
        .frame(width: previewSize)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct MapPreviewImage: View {
    var map: WorldViewData.Map
    var thumbnailPixelSize: CGSize?

    @Environment(GameContext.self) private var gameContext

    @State private var mapImage: CGImage?

    var body: some View {
        ZStack {
            if let mapImage {
                Image(decorative: mapImage, scale: 1)
                    .resizable()
                    .interpolation(.none)
                    .aspectRatio(contentMode: .fill)
            }
        }
        .task(id: map) {
            mapImage = nil
            mapImage = try? await gameContext.resourceManager.mapImage(forMapName: map.mapName.mapNameStem, thumbnailPixelSize: thumbnailPixelSize).cgImage
        }
    }
}

extension String {
    /// The map name without its `gat` or `rsw` extension.
    fileprivate var mapNameStem: String {
        split(separator: ".", maxSplits: 1).first.map(String.init) ?? self
    }
}

extension WorldViewData.Rect {
    fileprivate func scaled(by scale: CGFloat) -> CGRect {
        CGRect(
            x: CGFloat(left) * scale,
            y: CGFloat(top) * scale,
            width: CGFloat(right - left) * scale,
            height: CGFloat(bottom - top) * scale
        )
    }
}

#Preview {
    WorldMapView(currentMapName: "prontera.gat")
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
