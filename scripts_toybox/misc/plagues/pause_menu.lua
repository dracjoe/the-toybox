--TODO: Not this
--TODO: Make the widget like the main menu one instead
--TODO: Make a new sub-menu by pressing CTRL, displays the plagues and a slightly more detailed description?

local WIDGET_SPRITE = Sprite("gfx_tb/ui/ui_plague_widget_pause.anm2", true)
WIDGET_SPRITE:Play("Idle", true)

local TEXT_FONT = Font()
TEXT_FONT:Load("font/teammeatfont12.fnt")
local TEXT_COLOR = KColor(62/255, 55/255, 53/255, 1)

local TITLE_SCALE = 0.75
local BODY_SCALE = 0.5

local SELECTED_PLAGUE = 0

local function pauseRender(_, bodySprite, statSprite)
    local renderPos = Isaac.WorldToRenderPosition(Vector(490,130))
    WIDGET_SPRITE:SetFrame("Idle", 0)
    WIDGET_SPRITE:Render(renderPos)

    local activePlagues = {}
    local plagues = ToyboxMod:getExtraData("ACTIVE_PLAGUES") or {}
    local numPlagues = 0
    for id, active in ipairs(plagues) do
        if(active) then
            numPlagues = numPlagues + 1
            table.insert(activePlagues, id)
        end
    end

    SELECTED_PLAGUE = ToyboxMod:clamp(SELECTED_PLAGUE, 1, numPlagues) or 0

    if(Input.IsActionTriggered(ButtonAction.ACTION_MENULEFT, 0)) then
        SELECTED_PLAGUE = (SELECTED_PLAGUE - 2) % numPlagues + 1
    elseif(Input.IsActionTriggered(ButtonAction.ACTION_MENURIGHT, 0)) then
        SELECTED_PLAGUE = SELECTED_PLAGUE % numPlagues + 1
    end

    local centerWidth = 50

    local textPos = renderPos + Vector(28, 7 + 8 * (1 - TITLE_SCALE))
    local scrollText = tostring(SELECTED_PLAGUE).."/"..tostring(numPlagues)

    WIDGET_SPRITE:SetFrame("Arrows", 0)
    WIDGET_SPRITE:Render(textPos + Vector(3, 9 * TITLE_SCALE))

    TEXT_FONT:DrawStringScaled(scrollText, textPos.X, textPos.Y, TITLE_SCALE, TITLE_SCALE, TEXT_COLOR, 50, true)

    WIDGET_SPRITE:SetFrame("Arrows", 1)
    WIDGET_SPRITE:Render(textPos + Vector(centerWidth - 4, 7 * TITLE_SCALE))

    local bodyPos = renderPos + Vector(15, 27)

    local currentPlagueData = ToyboxMod.PLAGUE_DATA[activePlagues[SELECTED_PLAGUE]]
    TEXT_FONT:DrawStringScaled(currentPlagueData.ID, bodyPos.X, bodyPos.Y, BODY_SCALE, BODY_SCALE, TEXT_COLOR)
end
ToyboxMod:AddCallback(ModCallbacks.MC_POST_PAUSE_SCREEN_RENDER, pauseRender)