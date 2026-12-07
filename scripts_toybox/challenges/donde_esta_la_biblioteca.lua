local function playerInit(_, pl)
    if(ToyboxMod.GAME.Challenge==ToyboxMod.CHALLENGE_DONDE_ESTA_LA_BIBLIOTECA) then
        pl:AddSmeltedTrinket(ToyboxMod.TRINKET_LIBRARY_CARD, true)
    end
end
ToyboxMod:AddCallback(ModCallbacks.MC_PLAYER_INIT_POST_LEVEL_INIT_STATS, playerInit, PlayerType.PLAYER_BETHANY)