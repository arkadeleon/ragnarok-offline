//
//  LuaValue+Korean.swift
//  RagnarokScript
//
//  Created by Leon Li on 2026/12/6.
//

import RagnarokCore
import RagnarokLua

extension LuaValue {
    var koreanStringValue: String? {
        string(using: .dosKorean) ?? stringValue
    }
}
