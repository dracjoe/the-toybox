ToyboxMod.PLAGUE_PREFIX = "Plague of "

ToyboxMod.PLAGUE_DATA = {
    {
        ID = "IMPOTENCE",
        Name = "Impotence [[WIP]]",
        Tooltip = "More balanced items",
        Description = {
            "Offensive items become rarer the more you have"
        }
    },
    {
        ID = "MISFORTUNE",
        Name = "Misfortune",
        Tooltip = "Luck down, diminished luck",
        Description = {
            "-1 Luck",
            "x0.8 Luck"
        }
    },
    {
        ID = "CHASTITY",
        Name = "Chastity",
        Tooltip = "Double-locked treasures",
        Description = {
            "Treasure rooms require 2 keys",
        }
    },
    {
        ID = "FUTILITY",
        Name = "Futility [[WIP]]",
        Tooltip = "No champion drops",
        Description = {
            "No champion drops",
        }
    },
    {
        ID = "STEEL",
        Name = "Steel [[WIP]]",
        Tooltip = "Armored bosses",
        Description = {
            "Bosses have armor",
        }
    },
    {
        ID = "VIOLENCE",
        Name = "Violence [[WIP]]",
        Tooltip = "Stronger champions",
        Description = {
            "More champion HP and damage",
            "Minions inherit champion color"
        }
    },
    {
        ID = "THE_SCAPEGOAT",
        Name = "the Scapegoat [[WIP]]",
        Tooltip = "Damage reduces faith",
        Description = {
            "Taking damage reduces deal chance",
            "Can trigger multiple times"
        }
    },
    {
        ID = "MASS",
        Name = "Mass [[WIP]]",
        Tooltip = "Items reduce speed",
        Description = {
            "All items grant -0.02 Speed",
        }
    },
    {
        ID = "RAGE",
        Name = "Rage [[WIP]]",
        Tooltip = "Pickups may become trolls",
        Description = {
            "At 5+ bombs/keys, bomb/key pickups may become trolls on contact"
        }
    },
    {
        ID = "HYSTERIA",
        Name = "Hysteria [[WIP]]",
        Tooltip = "Diminished tears",
        Description = {
            "x0.9 multiplier for all fire rate modifiers",
        }
    },
    {
        ID = "AGNOSIA",
        Name = "Agnosia",
        Tooltip = "Unidentifiable pills",
        Description = {
            "Pill effects cannot be identified",
        }
    },
}

ToyboxMod.PLAGUES = {}
for id, data in ipairs(ToyboxMod.PLAGUE_DATA) do
    ToyboxMod.PLAGUES[data.ID] = id
end

ToyboxMod.ACTIVE_PLAGUES = {}
for i, _ in ipairs(ToyboxMod.PLAGUE_DATA) do
    ToyboxMod.ACTIVE_PLAGUES[i] = false
end

---@param plagueId string
---@return boolean
function ToyboxMod:isPlagueActive(plagueId)
    local data = ToyboxMod:getExtraDataTable()
    data.ACTIVE_PLAGUES = data.ACTIVE_PLAGUES or {}
    return data.ACTIVE_PLAGUES[ToyboxMod.PLAGUES[plagueId]]
end

---@param plagueId string
---@param setValue boolean?
function ToyboxMod:togglePlague(plagueId, setValue)
    local data = ToyboxMod:getExtraDataTable()
    data.ACTIVE_PLAGUES = data.ACTIVE_PLAGUES or {}

    if(setValue ~= nil) then
        data.ACTIVE_PLAGUES[ToyboxMod.PLAGUES[plagueId]] = setValue
    else
        data.ACTIVE_PLAGUES[ToyboxMod.PLAGUES[plagueId]] = not data.ACTIVE_PLAGUES[ToyboxMod.PLAGUES[plagueId]]
    end
end

function ToyboxMod:hasPlaguesActive()
    local data = ToyboxMod:getExtraDataTable()
    data.ACTIVE_PLAGUES = data.ACTIVE_PLAGUES or {}

    local count = 0
    for _, active in pairs(data.ACTIVE_PLAGUES) do
        if(active) then
            count = count + 1
        end
    end

    return (count ~= 0), count
end