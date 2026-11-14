-- Kor'kron Hub: the Kor'kron mods for everyone, in ring order. The Hub needs this list for the mods you don't
-- have (what they do, where to get them) and for installed ones that don't register with the Hub yet (an older
-- version: `slash` opens it). A mod without a `url` isn't published yet: only players who have it see it.
-- Other mods appear in the ring only by registering themselves.
local _, Hub = ...

Hub.CATALOG = {
    {
        id = "KorkronRoster", name = "Roster", icon = "Interface\\Icons\\INV_BannerPVP_01", slash = "KORKRONROSTER",
        about = "The guild roster with everyone's professions and recipes, a crafter search, PvP standings and work orders.",
        url = "https://github.com/grimscar/KorkronRoster",
    },
    {
        id = "KorkronLoot", name = "Loot", icon = "Interface\\Icons\\INV_Misc_Bag_10_Red", slash = "KORKRONLOOT",
        about = "Soft reserve loot for guild raids: two reserves each, reserve roll-offs, Main Spec over Off Spec.",
        url = "https://github.com/grimscar/KorkronLoot",
    },
    {
        id = "KorkronPlanner", name = "Planner", icon = "Interface\\Icons\\INV_Misc_Book_11", slash = "KORKRONPLANNER",
        about = "Your build from the guild planner: the next talent to take, gear upgrades, your stats and damage.",
        url = "https://github.com/korkronguard/KorkronPlanner",
    },
    {
        id = "KorkronHealHelper", name = "Heal Helper", icon = "Interface\\Icons\\Spell_Nature_MagicImmunity",
        slash = "KORKRONHEALHELPER",
        about = "Healer frames with click-casting and a \"which rank?\" helper for mana-efficient healing.",
        url = "https://github.com/grimscar/KorkronHealHelper",
    },
    {
        id = "KorkronTabletop", name = "Tabletop", icon = "Interface\\Icons\\INV_Misc_Dice_02", slash = "KORKRONTABLETOP",
        about = "Tabletop roleplaying on fifth edition rules: character sheets from your WoW character, dice, checks and DM tools.",
        url = "https://github.com/grimscar/KorkronTabletop",
    },
    {
        id = "KorkronEnmity", name = "Enmity", icon = "Interface\\Icons\\Ability_Warrior_Sunder", slash = "KORKRONENMITY",
        about = "An enmity list for fights: every enemy near you with your threat on it, its health, its cast and a letter your group shares. Click one to target it.",
        url = "https://github.com/grimscar/KorkronEnmity",
    },
}
