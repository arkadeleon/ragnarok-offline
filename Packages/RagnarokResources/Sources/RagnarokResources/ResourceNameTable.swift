//
//  AliasTable.swift
//  RagnarokResources
//
//  Created by Leon Li on 2025/10/30.
//

import Foundation
import RagnarokCore

final public class ResourceNameTable: Resource {
    let resourceNamesByAlias: [String : String]

    init(resourceNamesByAlias: [String : String] = [:]) {
        self.resourceNamesByAlias = resourceNamesByAlias
    }

    public func resourceName(forAlias alias: String) -> String? {
        resourceNamesByAlias[alias]
    }
}

extension ResourceManager {
    public func resourceNameTable() async -> ResourceNameTable {
        await cache.resource(forIdentifier: "ResourceNameTable") { [self] in
            let data: Data
            do {
                data = try await contentsOfResource(at: ["data", "resnametable.txt"])
            } catch {
                logger.warning("\(error)")
                return ResourceNameTable()
            }

            let contents = String(koreanBytes: data)
            let lines = contents.components(separatedBy: "\r\n")

            var resourceNamesByAlias: [String : String] = [:]

            for line in lines {
                if line.trimmingCharacters(in: .whitespaces).starts(with: "//") {
                    continue
                }

                let columns = line.split(separator: "#")
                if columns.count >= 2 {
                    let alias = String(columns[0])
                    let resourceName = String(columns[1])
                    resourceNamesByAlias[alias] = resourceName
                }
            }

            return ResourceNameTable(resourceNamesByAlias: resourceNamesByAlias)
        }
    }
}
