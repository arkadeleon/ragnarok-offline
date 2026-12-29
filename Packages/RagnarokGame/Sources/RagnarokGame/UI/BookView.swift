//
//  BookView.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/12/25.
//

import RagnarokCore
import RagnarokLocalization
import RagnarokNetwork
import SwiftUI

struct BookView: View {
    var book: Book

    @Environment(GameContext.self) private var gameContext
    @Environment(PlaySession.self) private var playSession
    @Environment(\.gameLayout) private var gameLayout

    @State private var currentPage = 1

    var body: some View {
        GameWindow {
            ScrollView {
                Text(AttributedString(description: currentPageText, defaultColor: .gameLabel))
                    .font(.game())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
            }
            .frame(height: contentHeight)
            .background(pageBackgroundColor)
        } bottomBar: {
            GameBottomBar {
                Button {
                    if currentPage > 1 {
                        currentPage -= 1
                    }
                } label: {
                    Text(gameContext.messageStringTable.localizedMessageString(forID: 1297))
                        .padding(.horizontal, 8)
                }
                .buttonStyle(.game)
                .frame(height: 20)
                .disabled(currentPage <= 1)

                Button {
                    if currentPage < pageCount {
                        currentPage += 1
                    }
                } label: {
                    Text(gameContext.messageStringTable.localizedMessageString(forID: 1298))
                        .padding(.horizontal, 8)
                }
                .buttonStyle(.game)
                .frame(height: 20)
                .disabled(currentPage >= pageCount)

                Button {
                    playSession.closeBook()
                } label: {
                    Text(gameContext.messageStringTable.localizedMessageString(forID: 1299))
                        .padding(.horizontal, 8)
                }
                .buttonStyle(.game)
                .frame(height: 20)
            }
        }
        .gameWindowTitle(Text(verbatim: "\(bookTitle) ( \(currentPage) / \(pageCount) )"))
        .gameWindowCloseAction {
            playSession.closeBook()
        }
        .frame(width: windowWidth)
        .onAppear {
            currentPage = (1...pageCount).contains(book.page) ? book.page : 1
        }
        .onChange(of: book) {
            currentPage = (1...pageCount).contains(book.page) ? book.page : 1
        }
    }

    private var bookContent: BookContent? {
        gameContext.bookTable.localizedBookContent(forBookID: book.bookID)
    }

    private var bookTitle: String {
        gameContext.itemInfoTable.localizedIdentifiedItemName(forItemID: book.bookID) ?? "\(book.bookID)"
    }

    private var pageCount: Int {
        bookContent?.pageCount ?? 1
    }

    private var currentPageText: String {
        guard let bookContent else {
            return ""
        }
        let index = currentPage - 1
        guard bookContent.pages.indices.contains(index) else {
            return ""
        }
        return bookContent.pages[index]
    }

    private var pageBackgroundColor: Color {
        if let hexString = bookContent?.backgroundColor?.dropFirst(), let hex = Int(hexString, radix: 16) {
            Color(hex: hex)
        } else {
            Color(#colorLiteral(red: 0.9372549020, green: 0.9568627451, blue: 0.9411764706, alpha: 1))
        }
    }

    private var windowWidth: CGFloat {
        let availableWidth = gameLayout.size.width - gameLayout.safeAreaInsets.leading - gameLayout.safeAreaInsets.trailing - 32
        return min(600, max(availableWidth, 280))
    }

    private var contentHeight: CGFloat {
        let availableHeight = gameLayout.size.height - gameLayout.safeAreaInsets.top - gameLayout.safeAreaInsets.bottom - 120
        return min(375, max(availableHeight, 180))
    }
}

#Preview {
    BookView(book: Book(bookID: 11010, page: 1))
        .observeGameLayout()
        .environment(GameContext.testing)
        .environment(PlaySession.testing)
}
