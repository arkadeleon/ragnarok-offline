//
//  NPCShopRequest.swift
//  RagnarokNetwork
//
//  Created by Leon Li on 2026/9/16.
//

public enum NPCShopDealType: UInt8, Sendable {
    case buy = 0
    case sell = 1
}

public struct NPCShopPurchase: Sendable {
    public let itemID: Int
    public let amount: Int

    public init(itemID: Int, amount: Int) {
        self.itemID = itemID
        self.amount = amount
    }
}

public struct NPCShopSale: Sendable {
    public let index: Int
    public let amount: Int

    public init(index: Int, amount: Int) {
        self.index = index
        self.amount = amount
    }
}
