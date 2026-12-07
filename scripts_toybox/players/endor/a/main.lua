local VALID_ROOMTYPES = {
    [RoomType.ROOM_TREASURE] = true,
    [RoomType.ROOM_BOSS] = true,
}

local BIRTHRIGHT_GOLD_ROOMS = {
    [RoomType.ROOM_BOSS] = true,
}

local function addPedestalTrinkets(_, pickup)
    if(not PlayerManager.AnyoneIsPlayerType(ToyboxMod.PLAYER_ENDOR_A)) then return end

    local roomType = ToyboxMod.GAME:GetRoom():GetType()

    local hasBirthright = PlayerManager.AnyPlayerTypeHasCollectible(ToyboxMod.PLAYER_ENDOR_A, CollectibleType.COLLECTIBLE_BIRTHRIGHT)
    if(not hasBirthright and not VALID_ROOMTYPES[roomType]) then return end

    local pool = ToyboxMod.GAME:GetItemPool()

    local trinket = pool:GetTrinket()
    if(hasBirthright and BIRTHRIGHT_GOLD_ROOMS[roomType]) then
        trinket = trinket | TrinketType.TRINKET_GOLDEN_FLAG
    end

    return {ID = trinket, Smelt = true}
end
ToyboxMod:AddCallback(ToyboxMod.CUSTOM_CALLBACKS.ADD_PEDESTAL_TRINKETS, addPedestalTrinkets)