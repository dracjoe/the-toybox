--[[
    Plague of Agnosia

    Pills can no longer be identified (all effects display with ???)
]]

---@param player EntityPlayer
local function unidentifyUsedPill(_, effect, player, flags, color)
    if(ToyboxMod:isPlagueActive("AGNOSIA")) then
        ToyboxMod:unidentifyPill(color)
    end
end
ToyboxMod:AddPriorityCallback(ModCallbacks.MC_USE_PILL, CallbackPriority.LATE, unidentifyUsedPill)

---@param pickup EntityPickup
local function unidentifySpawnedPill(_, pickup)
    if(ToyboxMod:isPlagueActive("AGNOSIA")) then
        ToyboxMod:unidentifyPill(pickup.SubType & (~PillColor.PILL_GIANT_FLAG))
    end
end
ToyboxMod:AddPriorityCallback(ModCallbacks.MC_POST_PICKUP_INIT, CallbackPriority.LATE, unidentifySpawnedPill, PickupVariant.PICKUP_PILL)