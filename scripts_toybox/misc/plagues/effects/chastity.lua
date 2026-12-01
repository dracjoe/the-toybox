---@param ent GridEntity
local function mango(_, ent)
    if(not ToyboxMod:isPlagueActive("CHASTITY")) then return end

    local door = ent and ent:ToDoor()
    if(door and door.TargetRoomType == RoomType.ROOM_TREASURE) then
        if(door:GetVariant() == DoorVariant.DOOR_LOCKED) then
            door:SetVariant(DoorVariant.DOOR_LOCKED_DOUBLE)
            door:PostInit()
        end
        if(door:GetVariant() == DoorVariant.DOOR_LOCKED_DOUBLE) then
            local lockSprite = door:GetExtraSprite()
            lockSprite:Load("gfx_tb/grid/door_doublelock_chastity.anm2", true)
            lockSprite:Play((door.State == 3) and "OneChain" or "TwoChains", true)

            door.ExtraVisible = true
        end
    end
end
ToyboxMod:AddCallback(ToyboxMod.CUSTOM_CALLBACKS.POST_GRID_INIT, mango, GridEntityType.GRID_DOOR)

local function chainsGlow(_, door)
    if(not ToyboxMod:isPlagueActive("CHASTITY")) then return end
    if(door:GetVariant() ~= DoorVariant.DOOR_LOCKED_DOUBLE) then return end

    local extraSprite = door:GetExtraSprite()
    local desiredColor = Color(0.9,1,0.9,1,0.1,0,0.15)
    local lerp = (math.sin(math.rad(ToyboxMod.GAME:GetFrameCount() * 360 / 60)) + 1) / 2
    extraSprite.Color = Color.Lerp(Color.Default, desiredColor, lerp)
end
ToyboxMod:AddCallback(ModCallbacks.MC_POST_GRID_ENTITY_DOOR_UPDATE, chainsGlow, GridEntityType.GRID_DOOR)