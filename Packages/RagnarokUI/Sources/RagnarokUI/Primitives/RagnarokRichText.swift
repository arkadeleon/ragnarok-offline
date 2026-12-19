//
//  RagnarokRichText.swift
//  RagnarokUI
//
//  Created by Leon Li on 2026/12/19.
//

import SwiftUI

/// Inline link extracted from classic Ragnarok Online text markup (`<NAVI>`, `<ITEM>`, `<TIPBOX>`, `<QUEST>`, `<URL>`).
public struct RagnarokTextLink: Sendable, Hashable {
    public enum Kind: String, Sendable, Hashable, CaseIterable {
        case navigation = "NAVI"
        case item = "ITEM"
        case tipBox = "TIPBOX"
        case quest = "QUEST"
        case url = "URL"
    }

    public var kind: Kind
    public var display: String
    public var metadata: String

    public init(kind: Kind, display: String, metadata: String) {
        self.kind = kind
        self.display = display
        self.metadata = metadata
    }
}

/// Renders classic Ragnarok Online formatted text with `^RRGGBB` color codes and inline clickable markup tags.
public struct RagnarokRichText: View {
    var markup: String
    var defaultColor: Color
    var linkColor: Color
    var resetsOnZeroColor: Bool
    var onLinkTap: ((RagnarokTextLink) -> Void)?

    public var body: some View {
        let document = parsedDocument
        Text(document.attributedString)
            .environment(\.openURL, OpenURLAction { url in
                guard url.scheme == "ragnarok-ui",
                      url.host == "link",
                      let index = Int(url.lastPathComponent),
                      document.links.indices.contains(index) else {
                    return .systemAction
                }

                let link = document.links[index]
                if let onLinkTap {
                    onLinkTap(link)
                    return .handled
                }

                if link.kind == .url, let externalURL = URL(string: link.metadata) {
                    return .systemAction(externalURL)
                }

                return .handled
            })
    }

    private var parsedDocument: RichTextDocument {
        let parser = RichTextParser(
            defaultColor: defaultColor,
            linkColor: linkColor,
            resetsOnZeroColor: resetsOnZeroColor
        )
        return parser.parse(markup)
    }

    public init(
        _ markup: String,
        defaultColor: Color = RagnarokColor.textPrimary,
        linkColor: Color = Color(#colorLiteral(red: 0, green: 0, blue: 0.8, alpha: 1)),
        resetsOnZeroColor: Bool = true,
        onLinkTap: ((RagnarokTextLink) -> Void)? = nil
    ) {
        self.markup = markup
        self.defaultColor = defaultColor
        self.linkColor = linkColor
        self.resetsOnZeroColor = resetsOnZeroColor
        self.onLinkTap = onLinkTap
    }
}

extension String {
    /// Returns the string with all valid `^RRGGBB` Ragnarok Online color codes removed.
    public var ragnarokStrippingColorCodes: String {
        let parser = RichTextParser(
            defaultColor: RagnarokColor.textPrimary,
            linkColor: RagnarokColor.textAccent,
            resetsOnZeroColor: true
        )
        return parser.stripColorCodes(self)
    }

    /// Returns the plain display text with `^RRGGBB` color codes and inline link markup tags removed.
    public var ragnarokStrippingMarkup: String {
        let parser = RichTextParser(
            defaultColor: RagnarokColor.textPrimary,
            linkColor: RagnarokColor.textAccent,
            resetsOnZeroColor: true
        )
        return parser.stripMarkup(self)
    }
}

extension View {
    /// Applies a crisp 4-way 1px outline around text (matching classic RO `DrawOutlinedText`).
    public func ragnarokTextOutline(
        color: Color = Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)),
        width: CGFloat = 1
    ) -> some View {
        modifier(TextOutlineModifier(color: color, width: width))
    }

    /// Applies a crisp hard drop shadow without blur (matching classic RO `(+1, +1)` text shadow).
    public func ragnarokTextShadow(
        color: Color = Color(#colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)),
        offset: CGSize = CGSize(width: 1, height: 1)
    ) -> some View {
        modifier(TextShadowModifier(color: color, offset: offset))
    }
}

// MARK: - Internal Modifiers

struct TextOutlineModifier: ViewModifier {
    let color: Color
    let width: CGFloat

    func body(content: Content) -> some View {
        content
            .background {
                let silhouette = color
                    .mask(content)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                ZStack {
                    silhouette.offset(x: -width, y: 0)
                    silhouette.offset(x: width, y: 0)
                    silhouette.offset(x: 0, y: -width)
                    silhouette.offset(x: 0, y: width)
                }
            }
    }
}

struct TextShadowModifier: ViewModifier {
    let color: Color
    let offset: CGSize

    func body(content: Content) -> some View {
        content
            .background {
                color
                    .mask(content)
                    .offset(offset)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

// MARK: - Internal Parser

struct RichTextDocument {
    let attributedString: AttributedString
    let links: [RagnarokTextLink]
}

struct RichTextParser {
    let defaultColor: Color
    let linkColor: Color
    let resetsOnZeroColor: Bool

    func parse(_ markup: String) -> RichTextDocument {
        var result = AttributedString()
        var links: [RagnarokTextLink] = []
        var activeColor = defaultColor
        var index = markup.startIndex

        while index < markup.endIndex {
            if markup[index] == "^", let parsed = parseHexColor(in: markup, from: index) {
                activeColor = parsed.color
                index = parsed.nextIndex
                continue
            }

            if markup[index] == "<", let tag = parseLinkTag(in: markup, from: index) {
                let linkIndex = links.count
                let link = RagnarokTextLink(
                    kind: tag.kind,
                    display: stripColorCodes(tag.display),
                    metadata: tag.metadata
                )
                links.append(link)

                let linkURL = URL(string: "ragnarok-ui://link/\(linkIndex)")
                appendColoredRuns(
                    from: tag.display,
                    initialColor: linkColor,
                    linkURL: linkURL,
                    underlined: true,
                    to: &result
                )
                index = tag.nextIndex
                continue
            }

            let runEnd = nextTokenStart(in: markup, after: index)
            var run = AttributedString(markup[index..<runEnd])
            run.foregroundColor = activeColor
            result.append(run)
            index = runEnd
        }

        return RichTextDocument(attributedString: result, links: links)
    }

    func stripColorCodes(_ text: String) -> String {
        var output = ""
        output.reserveCapacity(text.count)
        var index = text.startIndex

        while index < text.endIndex {
            if text[index] == "^", let parsed = parseHexColor(in: text, from: index) {
                index = parsed.nextIndex
                continue
            }
            output.append(text[index])
            index = text.index(after: index)
        }

        return output
    }

    func stripMarkup(_ text: String) -> String {
        var output = ""
        output.reserveCapacity(text.count)
        var index = text.startIndex

        while index < text.endIndex {
            if text[index] == "^", let parsed = parseHexColor(in: text, from: index) {
                index = parsed.nextIndex
                continue
            }
            if text[index] == "<", let tag = parseLinkTag(in: text, from: index) {
                output.append(stripColorCodes(tag.display))
                index = tag.nextIndex
                continue
            }
            output.append(text[index])
            index = text.index(after: index)
        }

        return output
    }

    private func appendColoredRuns(
        from text: String,
        initialColor: Color,
        linkURL: URL?,
        underlined: Bool,
        to result: inout AttributedString
    ) {
        var activeColor = initialColor
        var index = text.startIndex

        while index < text.endIndex {
            if text[index] == "^", let parsed = parseHexColor(in: text, from: index) {
                activeColor = parsed.color
                index = parsed.nextIndex
                continue
            }

            let nextCaret = text[text.index(after: index)...].firstIndex(of: "^") ?? text.endIndex
            var run = AttributedString(text[index..<nextCaret])
            run.foregroundColor = activeColor
            if let linkURL {
                run.link = linkURL
            }
            if underlined {
                run.underlineStyle = .single
            }
            result.append(run)
            index = nextCaret
        }
    }

    private func nextTokenStart(in text: String, after start: String.Index) -> String.Index {
        var cursor = text.index(after: start)
        while cursor < text.endIndex {
            let ch = text[cursor]
            if ch == "^" || ch == "<" {
                return cursor
            }
            cursor = text.index(after: cursor)
        }
        return text.endIndex
    }

    private func parseHexColor(in text: String, from start: String.Index) -> (color: Color, nextIndex: String.Index)? {
        guard text[start] == "^" else {
            return nil
        }

        var cursor = text.index(after: start)
        var hexValue: UInt32 = 0

        for _ in 0..<6 {
            guard cursor < text.endIndex, let digit = hexDigitValue(text[cursor]) else {
                return nil
            }
            hexValue = (hexValue << 4) | digit
            cursor = text.index(after: cursor)
        }

        if resetsOnZeroColor && hexValue == 0 {
            return (defaultColor, cursor)
        }

        let red = Double((hexValue >> 16) & 0xFF) / 255.0
        let green = Double((hexValue >> 8) & 0xFF) / 255.0
        let blue = Double(hexValue & 0xFF) / 255.0
        return (Color(red: red, green: green, blue: blue), cursor)
    }

    private func hexDigitValue(_ character: Character) -> UInt32? {
        guard let scalar = character.unicodeScalars.first, character.unicodeScalars.count == 1 else {
            return nil
        }
        switch scalar.value {
        case 0x30...0x39:
            return scalar.value - 0x30
        case 0x41...0x46:
            return scalar.value - 0x41 + 10
        case 0x61...0x66:
            return scalar.value - 0x61 + 10
        default:
            return nil
        }
    }

    private func parseLinkTag(
        in text: String,
        from start: String.Index
    ) -> (kind: RagnarokTextLink.Kind, display: String, metadata: String, nextIndex: String.Index)? {
        for kind in RagnarokTextLink.Kind.allCases {
            let openTag = "<\(kind.rawValue)>"
            guard text[start...].hasPrefix(openTag) else {
                continue
            }

            let contentStart = text.index(start, offsetBy: openTag.count)
            let closeTag = "</\(kind.rawValue)>"
            guard let closeRange = text[contentStart...].range(of: closeTag) else {
                return nil
            }

            let inner = text[contentStart..<closeRange.lowerBound]
            let display: String
            let metadata: String

            if let infoOpen = inner.range(of: "<INFO>") {
                display = String(inner[..<infoOpen.lowerBound])
                let metaSlice = inner[infoOpen.upperBound...]
                if let infoClose = metaSlice.range(of: "</INFO>") {
                    metadata = String(metaSlice[..<infoClose.lowerBound])
                } else {
                    metadata = String(metaSlice)
                }
            } else {
                display = String(inner)
                metadata = String(inner)
            }

            return (kind, display, metadata, closeRange.upperBound)
        }

        return nil
    }
}
