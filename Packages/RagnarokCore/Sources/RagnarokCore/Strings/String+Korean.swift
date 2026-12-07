//
//  String+Korean.swift
//  RagnarokCore
//
//  Created by Leon Li on 2024/4/1.
//

import Foundation

extension String {
    /// Decodes raw bytes as CP949, falling back to ISO Latin-1 if the byte sequence is not valid CP949.
    public init(koreanBytes bytes: some Collection<UInt8>) {
        if let string = CP949.decode(bytes) {
            self = string
        } else {
            self = String(bytes: bytes, encoding: .isoLatin1) ?? ""
        }
    }
}
