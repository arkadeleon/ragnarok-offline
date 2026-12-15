//
//  CommandsCategory.swift
//  RagnarokServerConfiguration
//
//  Created by Leon Li on 2026/12/11.
//

extension ConfigurationCategory {
    static let commands = ConfigurationCategory(
        id: "commands",
        title: String(localized: "category.commands.title", bundle: .module),
        systemImage: "terminal",
        sections: [
            Section(
                id: "commands.warp_movement",
                title: String(localized: "section.commands.warp_movement.title", bundle: .module),
                fields: [
                    commandField(
                        key: "mapmove",
                        appDefault: true,
                        title: String(localized: "field.groups_commands.mapmove.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mapmove.description", bundle: .module)
                    ),
                    commandField(
                        key: "go",
                        title: String(localized: "field.groups_commands.go.title", bundle: .module),
                        description: String(localized: "field.groups_commands.go.description", bundle: .module)
                    ),
                    commandField(
                        key: "load",
                        title: String(localized: "field.groups_commands.load.title", bundle: .module),
                        description: String(localized: "field.groups_commands.load.description", bundle: .module)
                    ),
                    commandField(
                        key: "jump",
                        title: String(localized: "field.groups_commands.jump.title", bundle: .module),
                        description: String(localized: "field.groups_commands.jump.description", bundle: .module)
                    ),
                    commandField(
                        key: "save",
                        title: String(localized: "field.groups_commands.save.title", bundle: .module),
                        description: String(localized: "field.groups_commands.save.description", bundle: .module)
                    ),
                    commandField(
                        key: "memo",
                        title: String(localized: "field.groups_commands.memo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.memo.description", bundle: .module)
                    ),
                    commandField(
                        key: "tonpc",
                        title: String(localized: "field.groups_commands.tonpc.title", bundle: .module),
                        description: String(localized: "field.groups_commands.tonpc.description", bundle: .module)
                    ),
                    commandField(
                        key: "speed",
                        title: String(localized: "field.groups_commands.speed.title", bundle: .module),
                        description: String(localized: "field.groups_commands.speed.description", bundle: .module)
                    ),
                    commandField(
                        key: "jumpto",
                        title: String(localized: "field.groups_commands.jumpto.title", bundle: .module),
                        description: String(localized: "field.groups_commands.jumpto.description", bundle: .module)
                    ),
                    commandField(
                        key: "follow",
                        title: String(localized: "field.groups_commands.follow.title", bundle: .module),
                        description: String(localized: "field.groups_commands.follow.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.loot_storage",
                title: String(localized: "section.commands.loot_storage.title", bundle: .module),
                fields: [
                    commandField(
                        key: "autoloot",
                        title: String(localized: "field.groups_commands.autoloot.title", bundle: .module),
                        description: String(localized: "field.groups_commands.autoloot.description", bundle: .module)
                    ),
                    commandField(
                        key: "alootid",
                        title: String(localized: "field.groups_commands.alootid.title", bundle: .module),
                        description: String(localized: "field.groups_commands.alootid.description", bundle: .module)
                    ),
                    commandField(
                        key: "autoloottype",
                        title: String(localized: "field.groups_commands.autoloottype.title", bundle: .module),
                        description: String(localized: "field.groups_commands.autoloottype.description", bundle: .module)
                    ),
                    commandField(
                        key: "storage",
                        title: String(localized: "field.groups_commands.storage.title", bundle: .module),
                        description: String(localized: "field.groups_commands.storage.description", bundle: .module)
                    ),
                    commandField(
                        key: "guildstorage",
                        title: String(localized: "field.groups_commands.guildstorage.title", bundle: .module),
                        description: String(localized: "field.groups_commands.guildstorage.description", bundle: .module)
                    ),
                    commandField(
                        key: "storeall",
                        title: String(localized: "field.groups_commands.storeall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.storeall.description", bundle: .module)
                    ),
                    commandField(
                        key: "stockall",
                        title: String(localized: "field.groups_commands.stockall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.stockall.description", bundle: .module)
                    ),
                    commandField(
                        key: "identify",
                        title: String(localized: "field.groups_commands.identify.title", bundle: .module),
                        description: String(localized: "field.groups_commands.identify.description", bundle: .module)
                    ),
                    commandField(
                        key: "identifyall",
                        title: String(localized: "field.groups_commands.identifyall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.identifyall.description", bundle: .module)
                    ),
                    commandField(
                        key: "repairall",
                        title: String(localized: "field.groups_commands.repairall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.repairall.description", bundle: .module)
                    ),
                    commandField(
                        key: "cart",
                        title: String(localized: "field.groups_commands.cart.title", bundle: .module),
                        description: String(localized: "field.groups_commands.cart.description", bundle: .module)
                    ),
                    commandField(
                        key: "cartlist",
                        title: String(localized: "field.groups_commands.cartlist.title", bundle: .module),
                        description: String(localized: "field.groups_commands.cartlist.description", bundle: .module)
                    ),
                    commandField(
                        key: "storagelist",
                        title: String(localized: "field.groups_commands.storagelist.title", bundle: .module),
                        description: String(localized: "field.groups_commands.storagelist.description", bundle: .module)
                    ),
                    commandField(
                        key: "itemlist",
                        title: String(localized: "field.groups_commands.itemlist.title", bundle: .module),
                        description: String(localized: "field.groups_commands.itemlist.description", bundle: .module)
                    ),
                    commandField(
                        key: "clearcart",
                        title: String(localized: "field.groups_commands.clearcart.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clearcart.description", bundle: .module)
                    ),
                    commandField(
                        key: "clearstorage",
                        title: String(localized: "field.groups_commands.clearstorage.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clearstorage.description", bundle: .module)
                    ),
                    commandField(
                        key: "cleargstorage",
                        title: String(localized: "field.groups_commands.cleargstorage.title", bundle: .module),
                        description: String(localized: "field.groups_commands.cleargstorage.description", bundle: .module)
                    ),
                    commandField(
                        key: "dropall",
                        title: String(localized: "field.groups_commands.dropall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.dropall.description", bundle: .module)
                    ),
                    commandField(
                        key: "itemreset",
                        title: String(localized: "field.groups_commands.itemreset.title", bundle: .module),
                        description: String(localized: "field.groups_commands.itemreset.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.info_display",
                title: String(localized: "section.commands.info_display.title", bundle: .module),
                fields: [
                    commandField(
                        key: "mobinfo",
                        title: String(localized: "field.groups_commands.mobinfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mobinfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "iteminfo",
                        title: String(localized: "field.groups_commands.iteminfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.iteminfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "whodrops",
                        title: String(localized: "field.groups_commands.whodrops.title", bundle: .module),
                        description: String(localized: "field.groups_commands.whodrops.description", bundle: .module)
                    ),
                    commandField(
                        key: "whereis",
                        title: String(localized: "field.groups_commands.whereis.title", bundle: .module),
                        description: String(localized: "field.groups_commands.whereis.description", bundle: .module)
                    ),
                    commandField(
                        key: "showmobs",
                        title: String(localized: "field.groups_commands.showmobs.title", bundle: .module),
                        description: String(localized: "field.groups_commands.showmobs.description", bundle: .module)
                    ),
                    commandField(
                        key: "mobsearch",
                        title: String(localized: "field.groups_commands.mobsearch.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mobsearch.description", bundle: .module)
                    ),
                    commandField(
                        key: "idsearch",
                        title: String(localized: "field.groups_commands.idsearch.title", bundle: .module),
                        description: String(localized: "field.groups_commands.idsearch.description", bundle: .module)
                    ),
                    commandField(
                        key: "skillid",
                        title: String(localized: "field.groups_commands.skillid.title", bundle: .module),
                        description: String(localized: "field.groups_commands.skillid.description", bundle: .module)
                    ),
                    commandField(
                        key: "skilltree",
                        title: String(localized: "field.groups_commands.skilltree.title", bundle: .module),
                        description: String(localized: "field.groups_commands.skilltree.description", bundle: .module)
                    ),
                    commandField(
                        key: "rates",
                        title: String(localized: "field.groups_commands.rates.title", bundle: .module),
                        description: String(localized: "field.groups_commands.rates.description", bundle: .module)
                    ),
                    commandField(
                        key: "showrate",
                        title: String(localized: "field.groups_commands.showrate.title", bundle: .module),
                        description: String(localized: "field.groups_commands.showrate.description", bundle: .module)
                    ),
                    commandField(
                        key: "exp",
                        title: String(localized: "field.groups_commands.exp.title", bundle: .module),
                        description: String(localized: "field.groups_commands.exp.description", bundle: .module)
                    ),
                    commandField(
                        key: "showexp",
                        title: String(localized: "field.groups_commands.showexp.title", bundle: .module),
                        description: String(localized: "field.groups_commands.showexp.description", bundle: .module)
                    ),
                    commandField(
                        key: "showzeny",
                        title: String(localized: "field.groups_commands.showzeny.title", bundle: .module),
                        description: String(localized: "field.groups_commands.showzeny.description", bundle: .module)
                    ),
                    commandField(
                        key: "showdelay",
                        title: String(localized: "field.groups_commands.showdelay.title", bundle: .module),
                        description: String(localized: "field.groups_commands.showdelay.description", bundle: .module)
                    ),
                    commandField(
                        key: "stats",
                        title: String(localized: "field.groups_commands.stats.title", bundle: .module),
                        description: String(localized: "field.groups_commands.stats.description", bundle: .module)
                    ),
                    commandField(
                        key: "refresh",
                        title: String(localized: "field.groups_commands.refresh.title", bundle: .module),
                        description: String(localized: "field.groups_commands.refresh.description", bundle: .module)
                    ),
                    commandField(
                        key: "commands",
                        title: String(localized: "field.groups_commands.commands.title", bundle: .module),
                        description: String(localized: "field.groups_commands.commands.description", bundle: .module)
                    ),
                    commandField(
                        key: "charcommands",
                        title: String(localized: "field.groups_commands.charcommands.title", bundle: .module),
                        description: String(localized: "field.groups_commands.charcommands.description", bundle: .module)
                    ),
                    commandField(
                        key: "help",
                        title: String(localized: "field.groups_commands.help.title", bundle: .module),
                        description: String(localized: "field.groups_commands.help.description", bundle: .module)
                    ),
                    commandField(
                        key: "servertime",
                        title: String(localized: "field.groups_commands.servertime.title", bundle: .module),
                        description: String(localized: "field.groups_commands.servertime.description", bundle: .module)
                    ),
                    commandField(
                        key: "uptime",
                        title: String(localized: "field.groups_commands.uptime.title", bundle: .module),
                        description: String(localized: "field.groups_commands.uptime.description", bundle: .module)
                    ),
                    commandField(
                        key: "version",
                        title: String(localized: "field.groups_commands.version.title", bundle: .module),
                        description: String(localized: "field.groups_commands.version.description", bundle: .module)
                    ),
                    commandField(
                        key: "mapinfo",
                        title: String(localized: "field.groups_commands.mapinfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mapinfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "camerainfo",
                        title: String(localized: "field.groups_commands.camerainfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.camerainfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "langtype",
                        title: String(localized: "field.groups_commands.langtype.title", bundle: .module),
                        description: String(localized: "field.groups_commands.langtype.description", bundle: .module)
                    ),
                    commandField(
                        key: "font",
                        title: String(localized: "field.groups_commands.font.title", bundle: .module),
                        description: String(localized: "field.groups_commands.font.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.recovery_defense",
                title: String(localized: "section.commands.recovery_defense.title", bundle: .module),
                fields: [
                    commandField(
                        key: "heal",
                        title: String(localized: "field.groups_commands.heal.title", bundle: .module),
                        description: String(localized: "field.groups_commands.heal.description", bundle: .module)
                    ),
                    commandField(
                        key: "healap",
                        title: String(localized: "field.groups_commands.healap.title", bundle: .module),
                        description: String(localized: "field.groups_commands.healap.description", bundle: .module)
                    ),
                    commandField(
                        key: "alive",
                        title: String(localized: "field.groups_commands.alive.title", bundle: .module),
                        description: String(localized: "field.groups_commands.alive.description", bundle: .module)
                    ),
                    commandField(
                        key: "resurrect",
                        confDefault: true,
                        title: String(localized: "field.groups_commands.resurrect.title", bundle: .module),
                        description: String(localized: "field.groups_commands.resurrect.description", bundle: .module)
                    ),
                    commandField(
                        key: "hide",
                        title: String(localized: "field.groups_commands.hide.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hide.description", bundle: .module)
                    ),
                    commandField(
                        key: "monsterignore",
                        title: String(localized: "field.groups_commands.monsterignore.title", bundle: .module),
                        description: String(localized: "field.groups_commands.monsterignore.description", bundle: .module)
                    ),
                    commandField(
                        key: "resetcooltime",
                        title: String(localized: "field.groups_commands.resetcooltime.title", bundle: .module),
                        description: String(localized: "field.groups_commands.resetcooltime.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.character_stats",
                title: String(localized: "section.commands.character_stats.title", bundle: .module),
                fields: [
                    commandField(
                        key: "jobchange",
                        title: String(localized: "field.groups_commands.jobchange.title", bundle: .module),
                        description: String(localized: "field.groups_commands.jobchange.description", bundle: .module)
                    ),
                    commandField(
                        key: "baselevelup",
                        title: String(localized: "field.groups_commands.baselevelup.title", bundle: .module),
                        description: String(localized: "field.groups_commands.baselevelup.description", bundle: .module)
                    ),
                    commandField(
                        key: "joblevelup",
                        title: String(localized: "field.groups_commands.joblevelup.title", bundle: .module),
                        description: String(localized: "field.groups_commands.joblevelup.description", bundle: .module)
                    ),
                    commandField(
                        key: "allskill",
                        title: String(localized: "field.groups_commands.allskill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.allskill.description", bundle: .module)
                    ),
                    commandField(
                        key: "questskill",
                        title: String(localized: "field.groups_commands.questskill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.questskill.description", bundle: .module)
                    ),
                    commandField(
                        key: "lostskill",
                        title: String(localized: "field.groups_commands.lostskill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.lostskill.description", bundle: .module)
                    ),
                    commandField(
                        key: "reset",
                        title: String(localized: "field.groups_commands.reset.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reset.description", bundle: .module)
                    ),
                    commandField(
                        key: "resetstat",
                        title: String(localized: "field.groups_commands.resetstat.title", bundle: .module),
                        description: String(localized: "field.groups_commands.resetstat.description", bundle: .module)
                    ),
                    commandField(
                        key: "resetskill",
                        title: String(localized: "field.groups_commands.resetskill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.resetskill.description", bundle: .module)
                    ),
                    commandField(
                        key: "feelreset",
                        title: String(localized: "field.groups_commands.feelreset.title", bundle: .module),
                        description: String(localized: "field.groups_commands.feelreset.description", bundle: .module)
                    ),
                    commandField(
                        key: "hatereset",
                        title: String(localized: "field.groups_commands.hatereset.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hatereset.description", bundle: .module)
                    ),
                    commandField(
                        key: "statuspoint",
                        title: String(localized: "field.groups_commands.statuspoint.title", bundle: .module),
                        description: String(localized: "field.groups_commands.statuspoint.description", bundle: .module)
                    ),
                    commandField(
                        key: "skillpoint",
                        title: String(localized: "field.groups_commands.skillpoint.title", bundle: .module),
                        description: String(localized: "field.groups_commands.skillpoint.description", bundle: .module)
                    ),
                    commandField(
                        key: "traitpoint",
                        title: String(localized: "field.groups_commands.traitpoint.title", bundle: .module),
                        description: String(localized: "field.groups_commands.traitpoint.description", bundle: .module)
                    ),
                    commandField(
                        key: "stat_all",
                        title: String(localized: "field.groups_commands.stat_all.title", bundle: .module),
                        description: String(localized: "field.groups_commands.stat_all.description", bundle: .module)
                    ),
                    commandField(
                        key: "trait_all",
                        title: String(localized: "field.groups_commands.trait_all.title", bundle: .module),
                        description: String(localized: "field.groups_commands.trait_all.description", bundle: .module)
                    ),
                    commandField(
                        key: "str",
                        title: String(localized: "field.groups_commands.str.title", bundle: .module),
                        description: String(localized: "field.groups_commands.str.description", bundle: .module)
                    ),
                    commandField(
                        key: "agi",
                        title: String(localized: "field.groups_commands.agi.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agi.description", bundle: .module)
                    ),
                    commandField(
                        key: "vit",
                        title: String(localized: "field.groups_commands.vit.title", bundle: .module),
                        description: String(localized: "field.groups_commands.vit.description", bundle: .module)
                    ),
                    commandField(
                        key: "int",
                        title: String(localized: "field.groups_commands.int.title", bundle: .module),
                        description: String(localized: "field.groups_commands.int.description", bundle: .module)
                    ),
                    commandField(
                        key: "dex",
                        title: String(localized: "field.groups_commands.dex.title", bundle: .module),
                        description: String(localized: "field.groups_commands.dex.description", bundle: .module)
                    ),
                    commandField(
                        key: "luk",
                        title: String(localized: "field.groups_commands.luk.title", bundle: .module),
                        description: String(localized: "field.groups_commands.luk.description", bundle: .module)
                    ),
                    commandField(
                        key: "pow",
                        title: String(localized: "field.groups_commands.pow.title", bundle: .module),
                        description: String(localized: "field.groups_commands.pow.description", bundle: .module)
                    ),
                    commandField(
                        key: "sta",
                        title: String(localized: "field.groups_commands.sta.title", bundle: .module),
                        description: String(localized: "field.groups_commands.sta.description", bundle: .module)
                    ),
                    commandField(
                        key: "wis",
                        title: String(localized: "field.groups_commands.wis.title", bundle: .module),
                        description: String(localized: "field.groups_commands.wis.description", bundle: .module)
                    ),
                    commandField(
                        key: "spl",
                        title: String(localized: "field.groups_commands.spl.title", bundle: .module),
                        description: String(localized: "field.groups_commands.spl.description", bundle: .module)
                    ),
                    commandField(
                        key: "con",
                        title: String(localized: "field.groups_commands.con.title", bundle: .module),
                        description: String(localized: "field.groups_commands.con.description", bundle: .module)
                    ),
                    commandField(
                        key: "crt",
                        title: String(localized: "field.groups_commands.crt.title", bundle: .module),
                        description: String(localized: "field.groups_commands.crt.description", bundle: .module)
                    ),
                    commandField(
                        key: "cloneequip",
                        title: String(localized: "field.groups_commands.cloneequip.title", bundle: .module),
                        description: String(localized: "field.groups_commands.cloneequip.description", bundle: .module)
                    ),
                    commandField(
                        key: "clonestat",
                        title: String(localized: "field.groups_commands.clonestat.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clonestat.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.items_economy",
                title: String(localized: "section.commands.items_economy.title", bundle: .module),
                fields: [
                    commandField(
                        key: "item",
                        title: String(localized: "field.groups_commands.item.title", bundle: .module),
                        description: String(localized: "field.groups_commands.item.description", bundle: .module)
                    ),
                    commandField(
                        key: "item2",
                        title: String(localized: "field.groups_commands.item2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.item2.description", bundle: .module)
                    ),
                    commandField(
                        key: "itembound",
                        title: String(localized: "field.groups_commands.itembound.title", bundle: .module),
                        description: String(localized: "field.groups_commands.itembound.description", bundle: .module)
                    ),
                    commandField(
                        key: "itembound2",
                        title: String(localized: "field.groups_commands.itembound2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.itembound2.description", bundle: .module)
                    ),
                    commandField(
                        key: "produce",
                        title: String(localized: "field.groups_commands.produce.title", bundle: .module),
                        description: String(localized: "field.groups_commands.produce.description", bundle: .module)
                    ),
                    commandField(
                        key: "delitem",
                        title: String(localized: "field.groups_commands.delitem.title", bundle: .module),
                        description: String(localized: "field.groups_commands.delitem.description", bundle: .module)
                    ),
                    commandField(
                        key: "refine",
                        title: String(localized: "field.groups_commands.refine.title", bundle: .module),
                        description: String(localized: "field.groups_commands.refine.description", bundle: .module)
                    ),
                    commandField(
                        key: "refineui",
                        title: String(localized: "field.groups_commands.refineui.title", bundle: .module),
                        description: String(localized: "field.groups_commands.refineui.description", bundle: .module)
                    ),
                    commandField(
                        key: "grade",
                        title: String(localized: "field.groups_commands.grade.title", bundle: .module),
                        description: String(localized: "field.groups_commands.grade.description", bundle: .module)
                    ),
                    commandField(
                        key: "enchantgradeui",
                        title: String(localized: "field.groups_commands.enchantgradeui.title", bundle: .module),
                        description: String(localized: "field.groups_commands.enchantgradeui.description", bundle: .module)
                    ),
                    commandField(
                        key: "setcard",
                        title: String(localized: "field.groups_commands.setcard.title", bundle: .module),
                        description: String(localized: "field.groups_commands.setcard.description", bundle: .module)
                    ),
                    commandField(
                        key: "zeny",
                        title: String(localized: "field.groups_commands.zeny.title", bundle: .module),
                        description: String(localized: "field.groups_commands.zeny.description", bundle: .module)
                    ),
                    commandField(
                        key: "cash",
                        title: String(localized: "field.groups_commands.cash.title", bundle: .module),
                        description: String(localized: "field.groups_commands.cash.description", bundle: .module)
                    ),
                    commandField(
                        key: "points",
                        title: String(localized: "field.groups_commands.points.title", bundle: .module),
                        description: String(localized: "field.groups_commands.points.description", bundle: .module)
                    ),
                    commandField(
                        key: "addfame",
                        title: String(localized: "field.groups_commands.addfame.title", bundle: .module),
                        description: String(localized: "field.groups_commands.addfame.description", bundle: .module)
                    ),
                    commandField(
                        key: "auction",
                        title: String(localized: "field.groups_commands.auction.title", bundle: .module),
                        description: String(localized: "field.groups_commands.auction.description", bundle: .module)
                    ),
                    commandField(
                        key: "mail",
                        title: String(localized: "field.groups_commands.mail.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mail.description", bundle: .module)
                    ),
                    commandField(
                        key: "roulette",
                        title: String(localized: "field.groups_commands.roulette.title", bundle: .module),
                        description: String(localized: "field.groups_commands.roulette.description", bundle: .module)
                    ),
                    commandField(
                        key: "limitedsale",
                        title: String(localized: "field.groups_commands.limitedsale.title", bundle: .module),
                        description: String(localized: "field.groups_commands.limitedsale.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.monsters_clones",
                title: String(localized: "section.commands.monsters_clones.title", bundle: .module),
                fields: [
                    commandField(
                        key: "monster",
                        title: String(localized: "field.groups_commands.monster.title", bundle: .module),
                        description: String(localized: "field.groups_commands.monster.description", bundle: .module)
                    ),
                    commandField(
                        key: "monstersmall",
                        title: String(localized: "field.groups_commands.monstersmall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.monstersmall.description", bundle: .module)
                    ),
                    commandField(
                        key: "monsterbig",
                        title: String(localized: "field.groups_commands.monsterbig.title", bundle: .module),
                        description: String(localized: "field.groups_commands.monsterbig.description", bundle: .module)
                    ),
                    commandField(
                        key: "summon",
                        title: String(localized: "field.groups_commands.summon.title", bundle: .module),
                        description: String(localized: "field.groups_commands.summon.description", bundle: .module)
                    ),
                    commandField(
                        key: "killmonster",
                        title: String(localized: "field.groups_commands.killmonster.title", bundle: .module),
                        description: String(localized: "field.groups_commands.killmonster.description", bundle: .module)
                    ),
                    commandField(
                        key: "killmonster2",
                        title: String(localized: "field.groups_commands.killmonster2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.killmonster2.description", bundle: .module)
                    ),
                    commandField(
                        key: "cleanarea",
                        title: String(localized: "field.groups_commands.cleanarea.title", bundle: .module),
                        description: String(localized: "field.groups_commands.cleanarea.description", bundle: .module)
                    ),
                    commandField(
                        key: "cleanmap",
                        title: String(localized: "field.groups_commands.cleanmap.title", bundle: .module),
                        description: String(localized: "field.groups_commands.cleanmap.description", bundle: .module)
                    ),
                    commandField(
                        key: "clone",
                        title: String(localized: "field.groups_commands.clone.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clone.description", bundle: .module)
                    ),
                    commandField(
                        key: "evilclone",
                        title: String(localized: "field.groups_commands.evilclone.title", bundle: .module),
                        description: String(localized: "field.groups_commands.evilclone.description", bundle: .module)
                    ),
                    commandField(
                        key: "slaveclone",
                        title: String(localized: "field.groups_commands.slaveclone.title", bundle: .module),
                        description: String(localized: "field.groups_commands.slaveclone.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.pets_homunculus",
                title: String(localized: "section.commands.pets_homunculus.title", bundle: .module),
                fields: [
                    commandField(
                        key: "makeegg",
                        title: String(localized: "field.groups_commands.makeegg.title", bundle: .module),
                        description: String(localized: "field.groups_commands.makeegg.description", bundle: .module)
                    ),
                    commandField(
                        key: "hatch",
                        title: String(localized: "field.groups_commands.hatch.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hatch.description", bundle: .module)
                    ),
                    commandField(
                        key: "petfriendly",
                        title: String(localized: "field.groups_commands.petfriendly.title", bundle: .module),
                        description: String(localized: "field.groups_commands.petfriendly.description", bundle: .module)
                    ),
                    commandField(
                        key: "pethungry",
                        title: String(localized: "field.groups_commands.pethungry.title", bundle: .module),
                        description: String(localized: "field.groups_commands.pethungry.description", bundle: .module)
                    ),
                    commandField(
                        key: "petrename",
                        title: String(localized: "field.groups_commands.petrename.title", bundle: .module),
                        description: String(localized: "field.groups_commands.petrename.description", bundle: .module)
                    ),
                    commandField(
                        key: "pettalk",
                        title: String(localized: "field.groups_commands.pettalk.title", bundle: .module),
                        description: String(localized: "field.groups_commands.pettalk.description", bundle: .module)
                    ),
                    commandField(
                        key: "makehomun",
                        title: String(localized: "field.groups_commands.makehomun.title", bundle: .module),
                        description: String(localized: "field.groups_commands.makehomun.description", bundle: .module)
                    ),
                    commandField(
                        key: "hominfo",
                        title: String(localized: "field.groups_commands.hominfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hominfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "homstats",
                        title: String(localized: "field.groups_commands.homstats.title", bundle: .module),
                        description: String(localized: "field.groups_commands.homstats.description", bundle: .module)
                    ),
                    commandField(
                        key: "homlevel",
                        title: String(localized: "field.groups_commands.homlevel.title", bundle: .module),
                        description: String(localized: "field.groups_commands.homlevel.description", bundle: .module)
                    ),
                    commandField(
                        key: "homfriendly",
                        title: String(localized: "field.groups_commands.homfriendly.title", bundle: .module),
                        description: String(localized: "field.groups_commands.homfriendly.description", bundle: .module)
                    ),
                    commandField(
                        key: "homhungry",
                        title: String(localized: "field.groups_commands.homhungry.title", bundle: .module),
                        description: String(localized: "field.groups_commands.homhungry.description", bundle: .module)
                    ),
                    commandField(
                        key: "homevolution",
                        title: String(localized: "field.groups_commands.homevolution.title", bundle: .module),
                        description: String(localized: "field.groups_commands.homevolution.description", bundle: .module)
                    ),
                    commandField(
                        key: "hommutate",
                        title: String(localized: "field.groups_commands.hommutate.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hommutate.description", bundle: .module)
                    ),
                    commandField(
                        key: "homshuffle",
                        title: String(localized: "field.groups_commands.homshuffle.title", bundle: .module),
                        description: String(localized: "field.groups_commands.homshuffle.description", bundle: .module)
                    ),
                    commandField(
                        key: "homtalk",
                        title: String(localized: "field.groups_commands.homtalk.title", bundle: .module),
                        description: String(localized: "field.groups_commands.homtalk.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.appearance_mounts",
                title: String(localized: "section.commands.appearance_mounts.title", bundle: .module),
                fields: [
                    commandField(
                        key: "stylist",
                        title: String(localized: "field.groups_commands.stylist.title", bundle: .module),
                        description: String(localized: "field.groups_commands.stylist.description", bundle: .module)
                    ),
                    commandField(
                        key: "hair_style",
                        title: String(localized: "field.groups_commands.hair_style.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hair_style.description", bundle: .module)
                    ),
                    commandField(
                        key: "hair_color",
                        title: String(localized: "field.groups_commands.hair_color.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hair_color.description", bundle: .module)
                    ),
                    commandField(
                        key: "dye",
                        title: String(localized: "field.groups_commands.dye.title", bundle: .module),
                        description: String(localized: "field.groups_commands.dye.description", bundle: .module)
                    ),
                    commandField(
                        key: "model",
                        title: String(localized: "field.groups_commands.model.title", bundle: .module),
                        description: String(localized: "field.groups_commands.model.description", bundle: .module)
                    ),
                    commandField(
                        key: "bodystyle",
                        title: String(localized: "field.groups_commands.bodystyle.title", bundle: .module),
                        description: String(localized: "field.groups_commands.bodystyle.description", bundle: .module)
                    ),
                    commandField(
                        key: "changelook",
                        title: String(localized: "field.groups_commands.changelook.title", bundle: .module),
                        description: String(localized: "field.groups_commands.changelook.description", bundle: .module)
                    ),
                    commandField(
                        key: "costume",
                        title: String(localized: "field.groups_commands.costume.title", bundle: .module),
                        description: String(localized: "field.groups_commands.costume.description", bundle: .module)
                    ),
                    commandField(
                        key: "changedress",
                        confDefault: true,
                        title: String(localized: "field.groups_commands.changedress.title", bundle: .module),
                        description: String(localized: "field.groups_commands.changedress.description", bundle: .module)
                    ),
                    commandField(
                        key: "changecharsex",
                        title: String(localized: "field.groups_commands.changecharsex.title", bundle: .module),
                        description: String(localized: "field.groups_commands.changecharsex.description", bundle: .module)
                    ),
                    commandField(
                        key: "changesex",
                        title: String(localized: "field.groups_commands.changesex.title", bundle: .module),
                        description: String(localized: "field.groups_commands.changesex.description", bundle: .module)
                    ),
                    commandField(
                        key: "mount_peco",
                        title: String(localized: "field.groups_commands.mount_peco.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mount_peco.description", bundle: .module)
                    ),
                    commandField(
                        key: "mount2",
                        title: String(localized: "field.groups_commands.mount2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mount2.description", bundle: .module)
                    ),
                    commandField(
                        key: "size",
                        title: String(localized: "field.groups_commands.size.title", bundle: .module),
                        description: String(localized: "field.groups_commands.size.description", bundle: .module)
                    ),
                    commandField(
                        key: "sizeall",
                        title: String(localized: "field.groups_commands.sizeall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.sizeall.description", bundle: .module)
                    ),
                    commandField(
                        key: "sizeguild",
                        title: String(localized: "field.groups_commands.sizeguild.title", bundle: .module),
                        description: String(localized: "field.groups_commands.sizeguild.description", bundle: .module)
                    ),
                    commandField(
                        key: "disguise",
                        title: String(localized: "field.groups_commands.disguise.title", bundle: .module),
                        description: String(localized: "field.groups_commands.disguise.description", bundle: .module)
                    ),
                    commandField(
                        key: "disguiseall",
                        title: String(localized: "field.groups_commands.disguiseall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.disguiseall.description", bundle: .module)
                    ),
                    commandField(
                        key: "disguiseguild",
                        title: String(localized: "field.groups_commands.disguiseguild.title", bundle: .module),
                        description: String(localized: "field.groups_commands.disguiseguild.description", bundle: .module)
                    ),
                    commandField(
                        key: "undisguise",
                        title: String(localized: "field.groups_commands.undisguise.title", bundle: .module),
                        description: String(localized: "field.groups_commands.undisguise.description", bundle: .module)
                    ),
                    commandField(
                        key: "undisguiseall",
                        title: String(localized: "field.groups_commands.undisguiseall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.undisguiseall.description", bundle: .module)
                    ),
                    commandField(
                        key: "undisguiseguild",
                        title: String(localized: "field.groups_commands.undisguiseguild.title", bundle: .module),
                        description: String(localized: "field.groups_commands.undisguiseguild.description", bundle: .module)
                    ),
                    commandField(
                        key: "fakename",
                        title: String(localized: "field.groups_commands.fakename.title", bundle: .module),
                        description: String(localized: "field.groups_commands.fakename.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.weather_effects",
                title: String(localized: "section.commands.weather_effects.title", bundle: .module),
                fields: [
                    commandField(
                        key: "day",
                        title: String(localized: "field.groups_commands.day.title", bundle: .module),
                        description: String(localized: "field.groups_commands.day.description", bundle: .module)
                    ),
                    commandField(
                        key: "night",
                        title: String(localized: "field.groups_commands.night.title", bundle: .module),
                        description: String(localized: "field.groups_commands.night.description", bundle: .module)
                    ),
                    commandField(
                        key: "snow",
                        title: String(localized: "field.groups_commands.snow.title", bundle: .module),
                        description: String(localized: "field.groups_commands.snow.description", bundle: .module)
                    ),
                    commandField(
                        key: "clouds",
                        title: String(localized: "field.groups_commands.clouds.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clouds.description", bundle: .module)
                    ),
                    commandField(
                        key: "clouds2",
                        title: String(localized: "field.groups_commands.clouds2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clouds2.description", bundle: .module)
                    ),
                    commandField(
                        key: "fog",
                        title: String(localized: "field.groups_commands.fog.title", bundle: .module),
                        description: String(localized: "field.groups_commands.fog.description", bundle: .module)
                    ),
                    commandField(
                        key: "fireworks",
                        title: String(localized: "field.groups_commands.fireworks.title", bundle: .module),
                        description: String(localized: "field.groups_commands.fireworks.description", bundle: .module)
                    ),
                    commandField(
                        key: "sakura",
                        title: String(localized: "field.groups_commands.sakura.title", bundle: .module),
                        description: String(localized: "field.groups_commands.sakura.description", bundle: .module)
                    ),
                    commandField(
                        key: "leaves",
                        title: String(localized: "field.groups_commands.leaves.title", bundle: .module),
                        description: String(localized: "field.groups_commands.leaves.description", bundle: .module)
                    ),
                    commandField(
                        key: "clearweather",
                        title: String(localized: "field.groups_commands.clearweather.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clearweather.description", bundle: .module)
                    ),
                    commandField(
                        key: "effect",
                        title: String(localized: "field.groups_commands.effect.title", bundle: .module),
                        description: String(localized: "field.groups_commands.effect.description", bundle: .module)
                    ),
                    commandField(
                        key: "misceffect",
                        title: String(localized: "field.groups_commands.misceffect.title", bundle: .module),
                        description: String(localized: "field.groups_commands.misceffect.description", bundle: .module)
                    ),
                    commandField(
                        key: "sound",
                        title: String(localized: "field.groups_commands.sound.title", bundle: .module),
                        description: String(localized: "field.groups_commands.sound.description", bundle: .module)
                    ),
                    commandField(
                        key: "option",
                        title: String(localized: "field.groups_commands.option.title", bundle: .module),
                        description: String(localized: "field.groups_commands.option.description", bundle: .module)
                    ),
                    commandField(
                        key: "spiritball",
                        title: String(localized: "field.groups_commands.spiritball.title", bundle: .module),
                        description: String(localized: "field.groups_commands.spiritball.description", bundle: .module)
                    ),
                    commandField(
                        key: "soulball",
                        title: String(localized: "field.groups_commands.soulball.title", bundle: .module),
                        description: String(localized: "field.groups_commands.soulball.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.quests",
                title: String(localized: "section.commands.quests.title", bundle: .module),
                fields: [
                    commandField(
                        key: "checkquest",
                        title: String(localized: "field.groups_commands.checkquest.title", bundle: .module),
                        description: String(localized: "field.groups_commands.checkquest.description", bundle: .module)
                    ),
                    commandField(
                        key: "setquest",
                        title: String(localized: "field.groups_commands.setquest.title", bundle: .module),
                        description: String(localized: "field.groups_commands.setquest.description", bundle: .module)
                    ),
                    commandField(
                        key: "completequest",
                        title: String(localized: "field.groups_commands.completequest.title", bundle: .module),
                        description: String(localized: "field.groups_commands.completequest.description", bundle: .module)
                    ),
                    commandField(
                        key: "erasequest",
                        title: String(localized: "field.groups_commands.erasequest.title", bundle: .module),
                        description: String(localized: "field.groups_commands.erasequest.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.social_party_guild",
                title: String(localized: "section.commands.social_party_guild.title", bundle: .module),
                fields: [
                    commandField(
                        key: "party",
                        title: String(localized: "field.groups_commands.party.title", bundle: .module),
                        description: String(localized: "field.groups_commands.party.description", bundle: .module)
                    ),
                    commandField(
                        key: "changeleader",
                        title: String(localized: "field.groups_commands.changeleader.title", bundle: .module),
                        description: String(localized: "field.groups_commands.changeleader.description", bundle: .module)
                    ),
                    commandField(
                        key: "partyoption",
                        title: String(localized: "field.groups_commands.partyoption.title", bundle: .module),
                        description: String(localized: "field.groups_commands.partyoption.description", bundle: .module)
                    ),
                    commandField(
                        key: "partysharelvl",
                        title: String(localized: "field.groups_commands.partysharelvl.title", bundle: .module),
                        description: String(localized: "field.groups_commands.partysharelvl.description", bundle: .module)
                    ),
                    commandField(
                        key: "partyrecall",
                        title: String(localized: "field.groups_commands.partyrecall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.partyrecall.description", bundle: .module)
                    ),
                    commandField(
                        key: "partyspy",
                        title: String(localized: "field.groups_commands.partyspy.title", bundle: .module),
                        description: String(localized: "field.groups_commands.partyspy.description", bundle: .module)
                    ),
                    commandField(
                        key: "guild",
                        title: String(localized: "field.groups_commands.guild.title", bundle: .module),
                        description: String(localized: "field.groups_commands.guild.description", bundle: .module)
                    ),
                    commandField(
                        key: "guildlevelup",
                        title: String(localized: "field.groups_commands.guildlevelup.title", bundle: .module),
                        description: String(localized: "field.groups_commands.guildlevelup.description", bundle: .module)
                    ),
                    commandField(
                        key: "changegm",
                        title: String(localized: "field.groups_commands.changegm.title", bundle: .module),
                        description: String(localized: "field.groups_commands.changegm.description", bundle: .module)
                    ),
                    commandField(
                        key: "breakguild",
                        title: String(localized: "field.groups_commands.breakguild.title", bundle: .module),
                        description: String(localized: "field.groups_commands.breakguild.description", bundle: .module)
                    ),
                    commandField(
                        key: "guildrecall",
                        title: String(localized: "field.groups_commands.guildrecall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.guildrecall.description", bundle: .module)
                    ),
                    commandField(
                        key: "guildspy",
                        title: String(localized: "field.groups_commands.guildspy.title", bundle: .module),
                        description: String(localized: "field.groups_commands.guildspy.description", bundle: .module)
                    ),
                    commandField(
                        key: "clanspy",
                        title: String(localized: "field.groups_commands.clanspy.title", bundle: .module),
                        description: String(localized: "field.groups_commands.clanspy.description", bundle: .module)
                    ),
                    commandField(
                        key: "marry",
                        title: String(localized: "field.groups_commands.marry.title", bundle: .module),
                        description: String(localized: "field.groups_commands.marry.description", bundle: .module)
                    ),
                    commandField(
                        key: "divorce",
                        title: String(localized: "field.groups_commands.divorce.title", bundle: .module),
                        description: String(localized: "field.groups_commands.divorce.description", bundle: .module)
                    ),
                    commandField(
                        key: "adopt",
                        title: String(localized: "field.groups_commands.adopt.title", bundle: .module),
                        description: String(localized: "field.groups_commands.adopt.description", bundle: .module)
                    ),
                    commandField(
                        key: "trade",
                        title: String(localized: "field.groups_commands.trade.title", bundle: .module),
                        description: String(localized: "field.groups_commands.trade.description", bundle: .module)
                    ),
                    commandField(
                        key: "duel",
                        title: String(localized: "field.groups_commands.duel.title", bundle: .module),
                        description: String(localized: "field.groups_commands.duel.description", bundle: .module)
                    ),
                    commandField(
                        key: "invite",
                        title: String(localized: "field.groups_commands.invite.title", bundle: .module),
                        description: String(localized: "field.groups_commands.invite.description", bundle: .module)
                    ),
                    commandField(
                        key: "accept",
                        title: String(localized: "field.groups_commands.accept.title", bundle: .module),
                        description: String(localized: "field.groups_commands.accept.description", bundle: .module)
                    ),
                    commandField(
                        key: "reject",
                        title: String(localized: "field.groups_commands.reject.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reject.description", bundle: .module)
                    ),
                    commandField(
                        key: "leave",
                        title: String(localized: "field.groups_commands.leave.title", bundle: .module),
                        description: String(localized: "field.groups_commands.leave.description", bundle: .module)
                    ),
                    commandField(
                        key: "noask",
                        title: String(localized: "field.groups_commands.noask.title", bundle: .module),
                        description: String(localized: "field.groups_commands.noask.description", bundle: .module)
                    ),
                    commandField(
                        key: "autotrade",
                        title: String(localized: "field.groups_commands.autotrade.title", bundle: .module),
                        description: String(localized: "field.groups_commands.autotrade.description", bundle: .module)
                    ),
                    commandField(
                        key: "me",
                        title: String(localized: "field.groups_commands.me.title", bundle: .module),
                        description: String(localized: "field.groups_commands.me.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.broadcast_channels",
                title: String(localized: "section.commands.broadcast_channels.title", bundle: .module),
                fields: [
                    commandField(
                        key: "broadcast",
                        title: String(localized: "field.groups_commands.broadcast.title", bundle: .module),
                        description: String(localized: "field.groups_commands.broadcast.description", bundle: .module)
                    ),
                    commandField(
                        key: "localbroadcast",
                        title: String(localized: "field.groups_commands.localbroadcast.title", bundle: .module),
                        description: String(localized: "field.groups_commands.localbroadcast.description", bundle: .module)
                    ),
                    commandField(
                        key: "kami",
                        title: String(localized: "field.groups_commands.kami.title", bundle: .module),
                        description: String(localized: "field.groups_commands.kami.description", bundle: .module)
                    ),
                    commandField(
                        key: "kamib",
                        title: String(localized: "field.groups_commands.kamib.title", bundle: .module),
                        description: String(localized: "field.groups_commands.kamib.description", bundle: .module)
                    ),
                    commandField(
                        key: "kamic",
                        title: String(localized: "field.groups_commands.kamic.title", bundle: .module),
                        description: String(localized: "field.groups_commands.kamic.description", bundle: .module)
                    ),
                    commandField(
                        key: "lkami",
                        title: String(localized: "field.groups_commands.lkami.title", bundle: .module),
                        description: String(localized: "field.groups_commands.lkami.description", bundle: .module)
                    ),
                    commandField(
                        key: "gmotd",
                        title: String(localized: "field.groups_commands.gmotd.title", bundle: .module),
                        description: String(localized: "field.groups_commands.gmotd.description", bundle: .module)
                    ),
                    commandField(
                        key: "channel",
                        title: String(localized: "field.groups_commands.channel.title", bundle: .module),
                        description: String(localized: "field.groups_commands.channel.description", bundle: .module)
                    ),
                    commandField(
                        key: "join",
                        title: String(localized: "field.groups_commands.join.title", bundle: .module),
                        description: String(localized: "field.groups_commands.join.description", bundle: .module)
                    ),
                    commandField(
                        key: "fontcolor",
                        title: String(localized: "field.groups_commands.fontcolor.title", bundle: .module),
                        description: String(localized: "field.groups_commands.fontcolor.description", bundle: .module)
                    ),
                    commandField(
                        key: "request",
                        title: String(localized: "field.groups_commands.request.title", bundle: .module),
                        description: String(localized: "field.groups_commands.request.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.pvp_gvg",
                title: String(localized: "section.commands.pvp_gvg.title", bundle: .module),
                fields: [
                    commandField(
                        key: "pvpon",
                        title: String(localized: "field.groups_commands.pvpon.title", bundle: .module),
                        description: String(localized: "field.groups_commands.pvpon.description", bundle: .module)
                    ),
                    commandField(
                        key: "pvpoff",
                        title: String(localized: "field.groups_commands.pvpoff.title", bundle: .module),
                        description: String(localized: "field.groups_commands.pvpoff.description", bundle: .module)
                    ),
                    commandField(
                        key: "gvgon",
                        title: String(localized: "field.groups_commands.gvgon.title", bundle: .module),
                        description: String(localized: "field.groups_commands.gvgon.description", bundle: .module)
                    ),
                    commandField(
                        key: "gvgoff",
                        title: String(localized: "field.groups_commands.gvgoff.title", bundle: .module),
                        description: String(localized: "field.groups_commands.gvgoff.description", bundle: .module)
                    ),
                    commandField(
                        key: "agitstart",
                        title: String(localized: "field.groups_commands.agitstart.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agitstart.description", bundle: .module)
                    ),
                    commandField(
                        key: "agitend",
                        title: String(localized: "field.groups_commands.agitend.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agitend.description", bundle: .module)
                    ),
                    commandField(
                        key: "agitstart2",
                        title: String(localized: "field.groups_commands.agitstart2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agitstart2.description", bundle: .module)
                    ),
                    commandField(
                        key: "agitend2",
                        title: String(localized: "field.groups_commands.agitend2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agitend2.description", bundle: .module)
                    ),
                    commandField(
                        key: "agitstart3",
                        title: String(localized: "field.groups_commands.agitstart3.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agitstart3.description", bundle: .module)
                    ),
                    commandField(
                        key: "agitend3",
                        title: String(localized: "field.groups_commands.agitend3.title", bundle: .module),
                        description: String(localized: "field.groups_commands.agitend3.description", bundle: .module)
                    ),
                    commandField(
                        key: "skillon",
                        title: String(localized: "field.groups_commands.skillon.title", bundle: .module),
                        description: String(localized: "field.groups_commands.skillon.description", bundle: .module)
                    ),
                    commandField(
                        key: "skilloff",
                        title: String(localized: "field.groups_commands.skilloff.title", bundle: .module),
                        description: String(localized: "field.groups_commands.skilloff.description", bundle: .module)
                    ),
                    commandField(
                        key: "killable",
                        title: String(localized: "field.groups_commands.killable.title", bundle: .module),
                        description: String(localized: "field.groups_commands.killable.description", bundle: .module)
                    ),
                    commandField(
                        key: "killer",
                        title: String(localized: "field.groups_commands.killer.title", bundle: .module),
                        description: String(localized: "field.groups_commands.killer.description", bundle: .module)
                    ),
                    commandField(
                        key: "ksprotection",
                        title: String(localized: "field.groups_commands.ksprotection.title", bundle: .module),
                        description: String(localized: "field.groups_commands.ksprotection.description", bundle: .module)
                    ),
                    commandField(
                        key: "allowks",
                        title: String(localized: "field.groups_commands.allowks.title", bundle: .module),
                        description: String(localized: "field.groups_commands.allowks.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.moderation",
                title: String(localized: "section.commands.moderation.title", bundle: .module),
                fields: [
                    commandField(
                        key: "who",
                        title: String(localized: "field.groups_commands.who.title", bundle: .module),
                        description: String(localized: "field.groups_commands.who.description", bundle: .module)
                    ),
                    commandField(
                        key: "who2",
                        title: String(localized: "field.groups_commands.who2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.who2.description", bundle: .module)
                    ),
                    commandField(
                        key: "who3",
                        title: String(localized: "field.groups_commands.who3.title", bundle: .module),
                        description: String(localized: "field.groups_commands.who3.description", bundle: .module)
                    ),
                    commandField(
                        key: "whomap",
                        title: String(localized: "field.groups_commands.whomap.title", bundle: .module),
                        description: String(localized: "field.groups_commands.whomap.description", bundle: .module)
                    ),
                    commandField(
                        key: "whomap2",
                        title: String(localized: "field.groups_commands.whomap2.title", bundle: .module),
                        description: String(localized: "field.groups_commands.whomap2.description", bundle: .module)
                    ),
                    commandField(
                        key: "whomap3",
                        title: String(localized: "field.groups_commands.whomap3.title", bundle: .module),
                        description: String(localized: "field.groups_commands.whomap3.description", bundle: .module)
                    ),
                    commandField(
                        key: "whogm",
                        title: String(localized: "field.groups_commands.whogm.title", bundle: .module),
                        description: String(localized: "field.groups_commands.whogm.description", bundle: .module)
                    ),
                    commandField(
                        key: "users",
                        title: String(localized: "field.groups_commands.users.title", bundle: .module),
                        description: String(localized: "field.groups_commands.users.description", bundle: .module)
                    ),
                    commandField(
                        key: "where",
                        title: String(localized: "field.groups_commands.where.title", bundle: .module),
                        description: String(localized: "field.groups_commands.where.description", bundle: .module)
                    ),
                    commandField(
                        key: "recall",
                        title: String(localized: "field.groups_commands.recall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.recall.description", bundle: .module)
                    ),
                    commandField(
                        key: "recallall",
                        title: String(localized: "field.groups_commands.recallall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.recallall.description", bundle: .module)
                    ),
                    commandField(
                        key: "refreshall",
                        title: String(localized: "field.groups_commands.refreshall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.refreshall.description", bundle: .module)
                    ),
                    commandField(
                        key: "raise",
                        title: String(localized: "field.groups_commands.raise.title", bundle: .module),
                        description: String(localized: "field.groups_commands.raise.description", bundle: .module)
                    ),
                    commandField(
                        key: "raisemap",
                        title: String(localized: "field.groups_commands.raisemap.title", bundle: .module),
                        description: String(localized: "field.groups_commands.raisemap.description", bundle: .module)
                    ),
                    commandField(
                        key: "kick",
                        title: String(localized: "field.groups_commands.kick.title", bundle: .module),
                        description: String(localized: "field.groups_commands.kick.description", bundle: .module)
                    ),
                    commandField(
                        key: "kickall",
                        title: String(localized: "field.groups_commands.kickall.title", bundle: .module),
                        description: String(localized: "field.groups_commands.kickall.description", bundle: .module)
                    ),
                    commandField(
                        key: "kill",
                        title: String(localized: "field.groups_commands.kill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.kill.description", bundle: .module)
                    ),
                    commandField(
                        key: "doom",
                        title: String(localized: "field.groups_commands.doom.title", bundle: .module),
                        description: String(localized: "field.groups_commands.doom.description", bundle: .module)
                    ),
                    commandField(
                        key: "doommap",
                        title: String(localized: "field.groups_commands.doommap.title", bundle: .module),
                        description: String(localized: "field.groups_commands.doommap.description", bundle: .module)
                    ),
                    commandField(
                        key: "nuke",
                        title: String(localized: "field.groups_commands.nuke.title", bundle: .module),
                        description: String(localized: "field.groups_commands.nuke.description", bundle: .module)
                    ),
                    commandField(
                        key: "fullstrip",
                        title: String(localized: "field.groups_commands.fullstrip.title", bundle: .module),
                        description: String(localized: "field.groups_commands.fullstrip.description", bundle: .module)
                    ),
                    commandField(
                        key: "jail",
                        title: String(localized: "field.groups_commands.jail.title", bundle: .module),
                        description: String(localized: "field.groups_commands.jail.description", bundle: .module)
                    ),
                    commandField(
                        key: "jailfor",
                        title: String(localized: "field.groups_commands.jailfor.title", bundle: .module),
                        description: String(localized: "field.groups_commands.jailfor.description", bundle: .module)
                    ),
                    commandField(
                        key: "unjail",
                        title: String(localized: "field.groups_commands.unjail.title", bundle: .module),
                        description: String(localized: "field.groups_commands.unjail.description", bundle: .module)
                    ),
                    commandField(
                        key: "jailtime",
                        title: String(localized: "field.groups_commands.jailtime.title", bundle: .module),
                        description: String(localized: "field.groups_commands.jailtime.description", bundle: .module)
                    ),
                    commandField(
                        key: "mute",
                        title: String(localized: "field.groups_commands.mute.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mute.description", bundle: .module)
                    ),
                    commandField(
                        key: "mutearea",
                        title: String(localized: "field.groups_commands.mutearea.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mutearea.description", bundle: .module)
                    ),
                    commandField(
                        key: "unmute",
                        title: String(localized: "field.groups_commands.unmute.title", bundle: .module),
                        description: String(localized: "field.groups_commands.unmute.description", bundle: .module)
                    ),
                    commandField(
                        key: "ban",
                        title: String(localized: "field.groups_commands.ban.title", bundle: .module),
                        description: String(localized: "field.groups_commands.ban.description", bundle: .module)
                    ),
                    commandField(
                        key: "unban",
                        title: String(localized: "field.groups_commands.unban.title", bundle: .module),
                        description: String(localized: "field.groups_commands.unban.description", bundle: .module)
                    ),
                    commandField(
                        key: "char_ban",
                        title: String(localized: "field.groups_commands.char_ban.title", bundle: .module),
                        description: String(localized: "field.groups_commands.char_ban.description", bundle: .module)
                    ),
                    commandField(
                        key: "char_unban",
                        title: String(localized: "field.groups_commands.char_unban.title", bundle: .module),
                        description: String(localized: "field.groups_commands.char_unban.description", bundle: .module)
                    ),
                    commandField(
                        key: "char_block",
                        title: String(localized: "field.groups_commands.char_block.title", bundle: .module),
                        description: String(localized: "field.groups_commands.char_block.description", bundle: .module)
                    ),
                    commandField(
                        key: "char_unblock",
                        title: String(localized: "field.groups_commands.char_unblock.title", bundle: .module),
                        description: String(localized: "field.groups_commands.char_unblock.description", bundle: .module)
                    ),
                    commandField(
                        key: "accinfo",
                        title: String(localized: "field.groups_commands.accinfo.title", bundle: .module),
                        description: String(localized: "field.groups_commands.accinfo.description", bundle: .module)
                    ),
                    commandField(
                        key: "email",
                        title: String(localized: "field.groups_commands.email.title", bundle: .module),
                        description: String(localized: "field.groups_commands.email.description", bundle: .module)
                    ),
                    commandField(
                        key: "vip",
                        title: String(localized: "field.groups_commands.vip.title", bundle: .module),
                        description: String(localized: "field.groups_commands.vip.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.reload",
                title: String(localized: "section.commands.reload.title", bundle: .module),
                fields: [
                    commandField(
                        key: "reload",
                        title: String(localized: "field.groups_commands.reload.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reload.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadachievementdb",
                        title: String(localized: "field.groups_commands.reloadachievementdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadachievementdb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadatcommand",
                        title: String(localized: "field.groups_commands.reloadatcommand.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadatcommand.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadattendancedb",
                        title: String(localized: "field.groups_commands.reloadattendancedb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadattendancedb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadbarterdb",
                        title: String(localized: "field.groups_commands.reloadbarterdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadbarterdb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadbattleconf",
                        title: String(localized: "field.groups_commands.reloadbattleconf.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadbattleconf.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadcashdb",
                        title: String(localized: "field.groups_commands.reloadcashdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadcashdb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadinstancedb",
                        title: String(localized: "field.groups_commands.reloadinstancedb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadinstancedb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloaditemdb",
                        title: String(localized: "field.groups_commands.reloaditemdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloaditemdb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadlogconf",
                        title: String(localized: "field.groups_commands.reloadlogconf.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadlogconf.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadmobdb",
                        title: String(localized: "field.groups_commands.reloadmobdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadmobdb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadmotd",
                        title: String(localized: "field.groups_commands.reloadmotd.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadmotd.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadmsgconf",
                        title: String(localized: "field.groups_commands.reloadmsgconf.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadmsgconf.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadpcdb",
                        title: String(localized: "field.groups_commands.reloadpcdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadpcdb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadquestdb",
                        title: String(localized: "field.groups_commands.reloadquestdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadquestdb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadscript",
                        title: String(localized: "field.groups_commands.reloadscript.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadscript.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadskilldb",
                        title: String(localized: "field.groups_commands.reloadskilldb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadskilldb.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadstatusdb",
                        title: String(localized: "field.groups_commands.reloadstatusdb.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadstatusdb.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.npc_debug",
                title: String(localized: "section.commands.npc_debug.title", bundle: .module),
                fields: [
                    commandField(
                        key: "hidenpc",
                        title: String(localized: "field.groups_commands.hidenpc.title", bundle: .module),
                        description: String(localized: "field.groups_commands.hidenpc.description", bundle: .module)
                    ),
                    commandField(
                        key: "shownpc",
                        title: String(localized: "field.groups_commands.shownpc.title", bundle: .module),
                        description: String(localized: "field.groups_commands.shownpc.description", bundle: .module)
                    ),
                    commandField(
                        key: "loadnpc",
                        title: String(localized: "field.groups_commands.loadnpc.title", bundle: .module),
                        description: String(localized: "field.groups_commands.loadnpc.description", bundle: .module)
                    ),
                    commandField(
                        key: "unloadnpc",
                        title: String(localized: "field.groups_commands.unloadnpc.title", bundle: .module),
                        description: String(localized: "field.groups_commands.unloadnpc.description", bundle: .module)
                    ),
                    commandField(
                        key: "unloadnpcfile",
                        title: String(localized: "field.groups_commands.unloadnpcfile.title", bundle: .module),
                        description: String(localized: "field.groups_commands.unloadnpcfile.description", bundle: .module)
                    ),
                    commandField(
                        key: "reloadnpcfile",
                        title: String(localized: "field.groups_commands.reloadnpcfile.title", bundle: .module),
                        description: String(localized: "field.groups_commands.reloadnpcfile.description", bundle: .module)
                    ),
                    commandField(
                        key: "npcmove",
                        title: String(localized: "field.groups_commands.npcmove.title", bundle: .module),
                        description: String(localized: "field.groups_commands.npcmove.description", bundle: .module)
                    ),
                    commandField(
                        key: "npctalk",
                        title: String(localized: "field.groups_commands.npctalk.title", bundle: .module),
                        description: String(localized: "field.groups_commands.npctalk.description", bundle: .module)
                    ),
                    commandField(
                        key: "addwarp",
                        title: String(localized: "field.groups_commands.addwarp.title", bundle: .module),
                        description: String(localized: "field.groups_commands.addwarp.description", bundle: .module)
                    ),
                    commandField(
                        key: "mapflag",
                        title: String(localized: "field.groups_commands.mapflag.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mapflag.description", bundle: .module)
                    ),
                    commandField(
                        key: "addperm",
                        title: String(localized: "field.groups_commands.addperm.title", bundle: .module),
                        description: String(localized: "field.groups_commands.addperm.description", bundle: .module)
                    ),
                    commandField(
                        key: "rmvperm",
                        title: String(localized: "field.groups_commands.rmvperm.title", bundle: .module),
                        description: String(localized: "field.groups_commands.rmvperm.description", bundle: .module)
                    ),
                    commandField(
                        key: "adjgroup",
                        title: String(localized: "field.groups_commands.adjgroup.title", bundle: .module),
                        description: String(localized: "field.groups_commands.adjgroup.description", bundle: .module)
                    ),
                    commandField(
                        key: "set",
                        title: String(localized: "field.groups_commands.set.title", bundle: .module),
                        description: String(localized: "field.groups_commands.set.description", bundle: .module)
                    ),
                    commandField(
                        key: "setbattleflag",
                        title: String(localized: "field.groups_commands.setbattleflag.title", bundle: .module),
                        description: String(localized: "field.groups_commands.setbattleflag.description", bundle: .module)
                    ),
                    commandField(
                        key: "useskill",
                        title: String(localized: "field.groups_commands.useskill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.useskill.description", bundle: .module)
                    ),
                    commandField(
                        key: "displayskill",
                        title: String(localized: "field.groups_commands.displayskill.title", bundle: .module),
                        description: String(localized: "field.groups_commands.displayskill.description", bundle: .module)
                    ),
                    commandField(
                        key: "displayskillcast",
                        title: String(localized: "field.groups_commands.displayskillcast.title", bundle: .module),
                        description: String(localized: "field.groups_commands.displayskillcast.description", bundle: .module)
                    ),
                    commandField(
                        key: "displayskillunit",
                        title: String(localized: "field.groups_commands.displayskillunit.title", bundle: .module),
                        description: String(localized: "field.groups_commands.displayskillunit.description", bundle: .module)
                    ),
                    commandField(
                        key: "displaystatus",
                        title: String(localized: "field.groups_commands.displaystatus.title", bundle: .module),
                        description: String(localized: "field.groups_commands.displaystatus.description", bundle: .module)
                    ),
                    commandField(
                        key: "gat",
                        title: String(localized: "field.groups_commands.gat.title", bundle: .module),
                        description: String(localized: "field.groups_commands.gat.description", bundle: .module)
                    ),
                    commandField(
                        key: "send",
                        title: String(localized: "field.groups_commands.send.title", bundle: .module),
                        description: String(localized: "field.groups_commands.send.description", bundle: .module)
                    ),
                    commandField(
                        key: "macrochecker",
                        title: String(localized: "field.groups_commands.macrochecker.title", bundle: .module),
                        description: String(localized: "field.groups_commands.macrochecker.description", bundle: .module)
                    ),
                    commandField(
                        key: "mapexit",
                        title: String(localized: "field.groups_commands.mapexit.title", bundle: .module),
                        description: String(localized: "field.groups_commands.mapexit.description", bundle: .module)
                    ),
                ]
            ),
            Section(
                id: "commands.permissions",
                title: String(localized: "section.commands.permissions.title", bundle: .module),
                fields: [
                    permissionField(
                        key: "all_commands",
                        title: String(localized: "field.groups_permissions.all_commands.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.all_commands.description", bundle: .module)
                    ),
                    permissionField(
                        key: "any_warp",
                        title: String(localized: "field.groups_permissions.any_warp.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.any_warp.description", bundle: .module)
                    ),
                    permissionField(
                        key: "skill_unconditional",
                        title: String(localized: "field.groups_permissions.skill_unconditional.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.skill_unconditional.description", bundle: .module)
                    ),
                    permissionField(
                        key: "item_unconditional",
                        title: String(localized: "field.groups_permissions.item_unconditional.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.item_unconditional.description", bundle: .module)
                    ),
                    permissionField(
                        key: "all_skill",
                        title: String(localized: "field.groups_permissions.all_skill.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.all_skill.description", bundle: .module)
                    ),
                    permissionField(
                        key: "all_equipment",
                        title: String(localized: "field.groups_permissions.all_equipment.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.all_equipment.description", bundle: .module)
                    ),
                    permissionField(
                        key: "bypass_max_stat",
                        title: String(localized: "field.groups_permissions.bypass_max_stat.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.bypass_max_stat.description", bundle: .module)
                    ),
                    permissionField(
                        key: "show_bossmobs",
                        title: String(localized: "field.groups_permissions.show_bossmobs.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.show_bossmobs.description", bundle: .module)
                    ),
                    permissionField(
                        key: "view_hpmeter",
                        title: String(localized: "field.groups_permissions.view_hpmeter.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.view_hpmeter.description", bundle: .module)
                    ),
                    permissionField(
                        key: "view_equipment",
                        title: String(localized: "field.groups_permissions.view_equipment.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.view_equipment.description", bundle: .module)
                    ),
                    permissionField(
                        key: "can_trade",
                        confDefault: true,
                        title: String(localized: "field.groups_permissions.can_trade.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.can_trade.description", bundle: .module)
                    ),
                    permissionField(
                        key: "can_party",
                        confDefault: true,
                        title: String(localized: "field.groups_permissions.can_party.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.can_party.description", bundle: .module)
                    ),
                    permissionField(
                        key: "attendance",
                        confDefault: true,
                        title: String(localized: "field.groups_permissions.attendance.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.attendance.description", bundle: .module)
                    ),
                    permissionField(
                        key: "can_trade_bounded",
                        title: String(localized: "field.groups_permissions.can_trade_bounded.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.can_trade_bounded.description", bundle: .module)
                    ),
                    permissionField(
                        key: "trade_unconditional",
                        title: String(localized: "field.groups_permissions.trade_unconditional.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.trade_unconditional.description", bundle: .module)
                    ),
                    permissionField(
                        key: "disable_pvm",
                        title: String(localized: "field.groups_permissions.disable_pvm.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.disable_pvm.description", bundle: .module)
                    ),
                    permissionField(
                        key: "disable_pvp",
                        title: String(localized: "field.groups_permissions.disable_pvp.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.disable_pvp.description", bundle: .module)
                    ),
                    permissionField(
                        key: "disable_commands_when_dead",
                        title: String(localized: "field.groups_permissions.disable_commands_when_dead.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.disable_commands_when_dead.description", bundle: .module)
                    ),
                    permissionField(
                        key: "command_enable",
                        title: String(localized: "field.groups_permissions.command_enable.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.command_enable.description", bundle: .module)
                    ),
                    permissionField(
                        key: "use_check",
                        title: String(localized: "field.groups_permissions.use_check.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.use_check.description", bundle: .module)
                    ),
                    permissionField(
                        key: "use_changemaptype",
                        title: String(localized: "field.groups_permissions.use_changemaptype.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.use_changemaptype.description", bundle: .module)
                    ),
                    permissionField(
                        key: "bypass_stat_onclone",
                        title: String(localized: "field.groups_permissions.bypass_stat_onclone.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.bypass_stat_onclone.description", bundle: .module)
                    ),
                    permissionField(
                        key: "join_chat",
                        title: String(localized: "field.groups_permissions.join_chat.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.join_chat.description", bundle: .module)
                    ),
                    permissionField(
                        key: "kick_chat",
                        title: String(localized: "field.groups_permissions.kick_chat.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.kick_chat.description", bundle: .module)
                    ),
                    permissionField(
                        key: "channel_admin",
                        title: String(localized: "field.groups_permissions.channel_admin.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.channel_admin.description", bundle: .module)
                    ),
                    permissionField(
                        key: "receive_requests",
                        title: String(localized: "field.groups_permissions.receive_requests.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.receive_requests.description", bundle: .module)
                    ),
                    permissionField(
                        key: "hide_session",
                        title: String(localized: "field.groups_permissions.hide_session.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.hide_session.description", bundle: .module)
                    ),
                    permissionField(
                        key: "who_display_aid",
                        title: String(localized: "field.groups_permissions.who_display_aid.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.who_display_aid.description", bundle: .module)
                    ),
                    permissionField(
                        key: "hack_info",
                        title: String(localized: "field.groups_permissions.hack_info.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.hack_info.description", bundle: .module)
                    ),
                    permissionField(
                        key: "macro_detect",
                        title: String(localized: "field.groups_permissions.macro_detect.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.macro_detect.description", bundle: .module)
                    ),
                    permissionField(
                        key: "macro_register",
                        title: String(localized: "field.groups_permissions.macro_register.title", bundle: .module),
                        description: String(localized: "field.groups_permissions.macro_register.description", bundle: .module)
                    ),
                ]
            ),
        ]
    )

    private static func commandField(
        key: String,
        confDefault: Bool = false,
        appDefault: Bool? = nil,
        title: String,
        description: String
    ) -> ConfigurationField {
        ConfigurationField(
            target: .groupsCommands,
            key: key,
            sourceFile: "groups.yml",
            kind: .bool(format: .trueFalse),
            confDefault: .bool(confDefault),
            appDefault: appDefault.map { .bool($0) },
            title: title,
            description: description
        )
    }

    private static func permissionField(
        key: String,
        confDefault: Bool = false,
        appDefault: Bool? = nil,
        title: String,
        description: String
    ) -> ConfigurationField {
        ConfigurationField(
            target: .groupsPermissions,
            key: key,
            sourceFile: "groups.yml",
            kind: .bool(format: .trueFalse),
            confDefault: .bool(confDefault),
            appDefault: appDefault.map { .bool($0) },
            title: title,
            description: description
        )
    }
}
