--[[
    Plague of Misfortune

    -1 Luck passively
    All Luck modifiers are 20% less effective (+1 Luck -> +0.8 Luck) (effectively just a passive x0.8 Luck multiplier)
]]

local LUCK_MULT = 0.8
local LUCK_DOWN = 1

---@param pl EntityPlayer
---@param flag CacheFlag
local function evalCache(_, pl, flag)
    if(not ToyboxMod:isPlagueActive("MISFORTUNE")) then return end

    pl.Luck = pl.Luck * LUCK_MULT - LUCK_DOWN
end
ToyboxMod:AddPriorityCallback(ModCallbacks.MC_EVALUATE_CACHE, CallbackPriority.LATE+1, evalCache, CacheFlag.CACHE_LUCK)