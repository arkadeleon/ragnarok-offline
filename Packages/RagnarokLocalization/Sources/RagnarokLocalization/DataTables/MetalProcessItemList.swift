//
//  MetalProcessItemList.swift
//  RagnarokLocalization
//
//  Created by Leon Li on 2026/12/27.
//

import Foundation

final public class MetalProcessItemList: Sendable {
    let requiredMaterialsByItemID: [Int : [String]]

    public init(locale: Locale = .current) {
        guard let url = Bundle.module.url(forResource: "MetalProcessItemList", withExtension: "json", locale: locale) else {
            self.requiredMaterialsByItemID = [:]
            return
        }

        do {
            let decoder = JSONDecoder()
            let data = try Data(contentsOf: url)
            self.requiredMaterialsByItemID = try decoder.decode([Int : [String]].self, from: data)
        } catch {
            self.requiredMaterialsByItemID = [:]
        }
    }

    public func localizedRequiredMaterials(forItemID itemID: Int) -> [String] {
        requiredMaterialsByItemID[itemID] ?? []
    }
}
