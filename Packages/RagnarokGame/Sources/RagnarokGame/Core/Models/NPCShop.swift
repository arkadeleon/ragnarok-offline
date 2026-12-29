//
//  NPCShop.swift
//  RagnarokGame
//
//  Created by Leon Li on 2026/9/16.
//

import RagnarokNetwork
import RagnarokPackets

enum NPCShop: Equatable, Sendable {
    case buy([NPCShopBuyItem])
    case sell([NPCShopSellItem])

    init(from packet: PACKET_ZC_PC_PURCHASE_ITEMLIST) {
        self = .buy(packet.items.map(NPCShopBuyItem.init))
    }

    init(from packet: PACKET_ZC_PC_SELL_ITEMLIST) {
        self = .sell(packet.items.map(NPCShopSellItem.init))
    }
}
