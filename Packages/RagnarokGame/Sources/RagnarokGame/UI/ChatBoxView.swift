//
//  ChatBoxView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2025/4/16.
//

import RagnarokNetwork
import RagnarokResources
import RagnarokScript
import RagnarokSprites
import SwiftUI

struct ChatBoxView: View {
    enum ViewStyle {
        case compact
        case full
    }

    enum MessageGroup: CaseIterable, Hashable {
        case chat
        case emotion
        case command

        var title: String {
            switch self {
            case .chat: "Chat"
            case .emotion: "Emotion"
            case .command: "Command"
            }
        }
    }

    static let perMessageHeight: CGFloat = 14
    static let messageHeaderHeight: CGFloat = 22
    static let chatInputHeight: CGFloat = 28

    static func contentHeight(for viewStyle: ViewStyle) -> CGFloat {
        switch viewStyle {
        case .compact: perMessageHeight * CGFloat(messageCount(for: viewStyle)) + 1 + chatInputHeight
        case .full: messageHeaderHeight + 1 + perMessageHeight * CGFloat(messageCount(for: viewStyle)) + 1 + chatInputHeight
        }
    }

    static func messageCount(for viewStyle: ViewStyle) -> Int {
        switch viewStyle {
        case .compact: 5
        case .full: 15
        }
    }

    @Environment(PlaySession.self) private var playSession

    @State private var viewStyle: ViewStyle = .compact
    @State private var messageGroup: MessageGroup? = .chat
    @State private var message = ""

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            if viewStyle == .full {
                HStack(spacing: 0) {
                    ForEach(MessageGroup.allCases, id: \.self) { group in
                        MessageGroupButton(group: group, selection: $messageGroup)
                    }
                }
                .frame(height: ChatBoxView.messageHeaderHeight)

                Rectangle()
                    .fill(Color.white)
                    .frame(height: 1)
            }

            ScrollView(.horizontal) {
                HStack(spacing: 0) {
                    ChatMessageListView(messages: playSession.messageCenter.messages)
                        .containerRelativeFrame(.horizontal)
                        .id(MessageGroup.chat)

                    EmotionListView(isActive: messageGroup == .emotion) { emotionID in
                        playSession.sendEmotion(emotionID)
                    }
                    .containerRelativeFrame(.horizontal)
                    .id(MessageGroup.emotion)

                    AtCommandShortcutListView(groups: AtCommandShortcutGroup.allGroups) { shortcut in
                        send(shortcut.command)
                    }
                    .containerRelativeFrame(.horizontal)
                    .id(MessageGroup.command)
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $messageGroup)
            .frame(height: ChatBoxView.perMessageHeight * CGFloat(ChatBoxView.messageCount(for: viewStyle)))
            .onTapGesture {
                switch viewStyle {
                case .compact:
                    self.viewStyle = .full
                case .full:
                    self.viewStyle = .compact
                }
            }

            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(height: 1)

            HStack(spacing: 0) {
                Button {
                } label: {
                    Color.clear
                        .frame(width: 60)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)

                Rectangle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 1)

                TextField(String(), text: $message)
                    .textFieldStyle(.plain)
                    #if !os(macOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .disableAutocorrection(true)
                    .font(.game())
                    .foregroundStyle(Color.white)
                    .tint(Color.white)
                    .padding(.horizontal, 3)
                    .frame(height: ChatBoxView.chatInputHeight)
                    .focused($isFocused)
                    .onSubmit {
                        send(message)
                    }

                ChatInputHistoryButton(systemImage: "arrow.up") {
                    message = playSession.messageCenter.inputHistory.previous()
                }
                .disabled(!playSession.messageCenter.inputHistory.hasPrevious)

                ChatInputHistoryButton(systemImage: "arrow.down") {
                    message = playSession.messageCenter.inputHistory.next()
                }
                .disabled(!playSession.messageCenter.inputHistory.hasNext)
            }
            .frame(height: ChatBoxView.chatInputHeight)
        }
        .background(Color.black.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 3, style: .circular))
        .environment(\.colorScheme, .dark)
        .geometryGroup()
        .animation(.spring(duration: 0.25), value: viewStyle)
    }

    private func send(_ message: String) {
        guard !message.isEmpty else {
            return
        }

        playSession.sendMessage(message)
        playSession.messageCenter.inputHistory.push(message)
        self.message = ""
    }
}

private struct MessageGroupButton: View {
    var group: ChatBoxView.MessageGroup
    @Binding var selection: ChatBoxView.MessageGroup?

    var body: some View {
        Button {
            withAnimation(.spring(duration: 0.25)) {
                selection = group
            }
        } label: {
            Text(group.title)
                .font(.game())
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .background(selection == group ? Color.white.opacity(0.3) : Color.clear)
        }
        .buttonStyle(.plain)
    }
}

private struct ChatMessageListView: View {
    var messages: [MessageCenter.Message]

    @State private var scrollPosition = ScrollPosition(edge: .bottom)
    @State private var isAtBottom = true

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading) {
                ForEach(messages) { message in
                    Text(message.content)
                        .id(message.id)
                        .font(.game())
                        .foregroundStyle(message.color.map(Color.init) ?? .white)
                }
            }
            .padding(.horizontal, 3)
        }
        .scrollPosition($scrollPosition)
        .clipped()
        .onScrollGeometryChange(for: ScrollGeometry.self) { geometry in
            geometry
        } action: { oldGeometry, newGeometry in
            if isAtBottom && (oldGeometry.containerSize != newGeometry.containerSize || oldGeometry.contentSize != newGeometry.contentSize) {
                scrollPosition.scrollTo(edge: .bottom)
            } else {
                isAtBottom = newGeometry.visibleRect.maxY >= newGeometry.contentSize.height + newGeometry.contentInsets.bottom - 1
            }
        }
    }
}

private struct EmotionListView: View {
    var isActive: Bool
    var emotionAction: (Int) -> Void

    @Environment(GameContext.self) private var gameContext

    @State private var emotionList: EmotionList?
    @State private var emotionSprite: SpriteResource?
    @State private var entries: [EmotionList.Entry] = []
    @State private var imagesByActionIndex: [Int : CGImage] = [:]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 40), spacing: 4)], spacing: 4) {
                ForEach(entries, id: \.emotionID) { entry in
                    EmotionButton(image: imagesByActionIndex[entry.actionIndex]) {
                        sendEmotion(for: entry)
                    }
                    .help(tooltip(for: entry))
                    .task(id: entry.actionIndex) {
                        await loadImage(forActionIndex: entry.actionIndex)
                    }
                }
            }
            .padding(8)
        }
        .scrollIndicators(.hidden)
        .clipped()
        .task(id: isActive) {
            guard isActive, emotionSprite == nil else {
                return
            }
            await loadResources()
        }
    }

    private func loadResources() async {
        let emotionList = await gameContext.resourceManager.emotionList()
        self.emotionList = emotionList

        let spritePath = ResourcePath.spriteDirectory.appending(["이팩트", "emotion"])
        guard let emotionSprite = try? await gameContext.resourceManager.sprite(at: spritePath) else {
            return
        }
        self.emotionSprite = emotionSprite

        let orderedEntries: [EmotionList.Entry]
        if !emotionList.order.isEmpty {
            orderedEntries = emotionList.order.compactMap({ emotionList.entry(forEmotionID: $0) })
        } else {
            orderedEntries = emotionList.entries
        }

        entries = orderedEntries.filter { entry in
            !entry.isChatProhibit && emotionSprite.act.action(at: entry.actionIndex) != nil
        }
    }

    private func loadImage(forActionIndex actionIndex: Int) async {
        guard imagesByActionIndex[actionIndex] == nil, let emotionSprite else {
            return
        }

        let renderer = SpriteAnimationRenderer(scale: 2)
        let animation = await renderer.render(sprite: emotionSprite, actionIndex: actionIndex)
        guard !Task.isCancelled, !animation.frames.isEmpty else {
            return
        }

        let frameIndex = animation.frames.count / 2
        if let image = animation.frames[frameIndex] ?? animation.frames.compactMap(\.self).first {
            imagesByActionIndex[actionIndex] = image
        }
    }

    private func sendEmotion(for entry: EmotionList.Entry) {
        let emotionID: Int
        if entry.emotionID == emotionList?.diceEmotionID {
            emotionID = entry.emotionID + Int.random(in: 0..<6)
        } else if entry.emotionID == emotionList?.yutEmotionID {
            emotionID = entry.emotionID + Int.random(in: 0..<7)
        } else {
            emotionID = entry.emotionID
        }
        emotionAction(emotionID)
    }

    private func tooltip(for entry: EmotionList.Entry) -> String {
        if let messageStringID = entry.messageStringID {
            let messageString = gameContext.messageStringTable[messageStringID].trimmingCharacters(in: .whitespaces)
            if !messageString.isEmpty {
                return messageString
            }
        }
        if let command = entry.commands.first?.trimmingCharacters(in: .whitespaces), !command.isEmpty {
            return command.hasPrefix("/") ? command : "/\(command)"
        }
        return ""
    }
}

private struct EmotionButton: View {
    var image: CGImage?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if let image {
                    Image(decorative: image, scale: 2)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            maxWidth: min(CGFloat(image.width) / 2, 32),
                            maxHeight: min(CGFloat(image.height) / 2, 28)
                        )
                }
            }
            .padding(4)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(Color.white.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .circular))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct AtCommandShortcutListView: View {
    var groups: [AtCommandShortcutGroup]
    var shortcutAction: (AtCommandShortcut) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(group.title)
                            .font(.game(size: 10))
                            .foregroundStyle(Color.white.opacity(0.7))

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 3)], spacing: 3) {
                            ForEach(group.shortcuts) { shortcut in
                                Button {
                                    shortcutAction(shortcut)
                                } label: {
                                    Text(shortcut.title)
                                        .font(.game())
                                        .foregroundStyle(Color.white)
                                        .lineLimit(1)
                                        .padding(.horizontal, 6)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 22)
                                        .background(Color.white.opacity(0.12))
                                        .clipShape(RoundedRectangle(cornerRadius: 3, style: .circular))
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(8)
        }
        .scrollIndicators(.hidden)
        .clipped()
    }
}

private struct ChatInputHistoryButton: View {
    var systemImage: String
    var action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.game(size: 10, weight: .bold))
                .foregroundStyle(Color.white.opacity(isEnabled ? 1 : 0.3))
                .frame(width: ChatBoxView.chatInputHeight, height: ChatBoxView.chatInputHeight)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

extension Color {
    init(_ color: MessageCenter.MessageColor) {
        self.init(
            red: Double(color.red) / 255,
            green: Double(color.green) / 255,
            blue: Double(color.blue) / 255
        )
    }
}

#Preview {
    let playSession = {
        let playSession = PlaySession(context: .testing)
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Apple (1)."))
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Banana (1)."))
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Grape (1)."))
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Carrot (1)."))
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Potato (1)."))
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Meat (1)."))
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Honey (1)."))
        playSession.messageCenter.add(ChatMessage(type: .public, content: "You got Milk (1)."))
        return playSession
    }()

    VStack {
        Spacer()
        ChatBoxView()
    }
    .ignoresSafeArea()
    .environment(GameContext.testing)
    .environment(playSession)
}
