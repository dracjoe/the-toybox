--TODO: Add visual feedback for a plague being completed already
--TODO: Add visual feedback for all plagues being completed (maybe the paper could be bloody and shi like Delirium)
--TODO: Add visuals for character menu widget

local MENU_SPRITE = Sprite("gfx_tb/ui/ui_plague_menu.anm2", true)

local WIDGET_SPRITE = Sprite("gfx_tb/ui/ui_plague_widget.anm2", true)
WIDGET_SPRITE:Play("Idle", true)
WIDGET_SPRITE:GetLayer("blood"):GetBlendMode():SetMode(BlendType.OVERLAY)
WIDGET_SPRITE:SetLayerFrame(4, 0)

local TEXT_FONT = Font()
TEXT_FONT:Load("font/teammeatfont12.fnt")
local TEXT_COLOR = KColor(150/255, 144/255, 143/255, 1)
local TEXT_COLOR_LIGHT = KColor(169/255, 163/255, 161/255, 1)
local TEXT_COLOR_DARK = KColor(63/255, 51/255, 53/255, 1)
local TEXT_COLOR_DARKLESS = KColor(120/255, 108/255, 107/255, 1)
local TEXT_COLOR_RED = KColor(198/255, 21/255, 21/255, 1)

local RENDER_SEED = 1130569326 --Random()

local HEIGHT_TOP_SPRITE = 112 + 16
local HEIGHT_TOP_REAL = 48
local HEIGHTS_MIDDLE = {
    {Height = 32, Frames = {4}}, {Height = 64, Frames = {2,3}}, {Height = 128, Frames = {0,1}},
}
local HEIGHT_BOTTOM_SPRITE = 112
local HEIGHT_BOTTOM_REAL = 48

local FONT_SCALE = 1
local FONT_SCALE_TOOLTIP = 0.8
local FONT_SCALE_SECTION = 1.2
local FONT_LINE_HEIGHT = TEXT_FONT:GetBaselineHeight()
local FONT_LINE_SPACING = 1
local FONT_COMMANDS_SPACING = 5
local FONT_CURSE_SPACING = 5
local FONT_SECTION_SPACING = 10

local SPECIAL_MENU_BUTTONS = {
    {"Confirm", 1*(FONT_SCALE*FONT_LINE_HEIGHT)+0*FONT_COMMANDS_SPACING},
    {"Select all", 2*(FONT_SCALE*FONT_LINE_HEIGHT)+1*FONT_COMMANDS_SPACING},
    {"Deselect all", 3*(FONT_SCALE*FONT_LINE_HEIGHT)+2*FONT_COMMANDS_SPACING},
}

local MENU_PLAGUE_DATA = {}
for i, _ in ipairs(ToyboxMod.PLAGUE_DATA) do
    local offset = #SPECIAL_MENU_BUTTONS*(FONT_SCALE*FONT_LINE_HEIGHT)+(#SPECIAL_MENU_BUTTONS-1)*FONT_COMMANDS_SPACING+FONT_SECTION_SPACING
    MENU_PLAGUE_DATA[i] = {false, offset+i*((FONT_SCALE+FONT_SCALE_TOOLTIP)*FONT_LINE_HEIGHT+FONT_LINE_SPACING)+(i-1)*FONT_CURSE_SPACING}
end

local MENU_ID = 40
local MENU_SELECTED_ELEMENT = 1-#SPECIAL_MENU_BUTTONS
local MENU_MOVE_FRAMES = 0

---@param id integer
---@param val boolean? The value to set, flips the value between true/false if nil
local function togglePlagueMenuEffect(id, val)
    if(val == nil) then
        MENU_PLAGUE_DATA[id][1] = not MENU_PLAGUE_DATA[id][1]
    else
        MENU_PLAGUE_DATA[id][1] = val
    end
end

local function setAllPlagueMenuToggles(val)
    for i, _ in ipairs(ToyboxMod.PLAGUE_DATA) do
        MENU_PLAGUE_DATA[i][1] = val
    end
end

local function getViewPos()
    return Vector(-1610, -900)
end
local function getRenderPos()
    return MenuManager.GetViewPosition() - getViewPos()
end

local function renderBackingPaper(basePos, desiredHeight, randomSeed)
    local final_width = HEIGHT_TOP_REAL + HEIGHT_BOTTOM_REAL
    local widths = { {"PaperTop", 0, HEIGHT_TOP_SPRITE} }

    local rng = ToyboxMod:generateRng(randomSeed)
    while( final_width < desiredHeight ) do
        local max_choice = #HEIGHTS_MIDDLE
        for i = 1, #HEIGHTS_MIDDLE do
            if(HEIGHTS_MIDDLE[i].Height > (desiredHeight - final_width)) then
                max_choice = i
                break
            end
        end

        local choice = HEIGHTS_MIDDLE[rng:RandomInt(1, max_choice)]
        final_width = final_width + choice.Height

        table.insert(widths, {"PaperMiddle", choice.Frames[rng:RandomInt(1, #choice.Frames)], choice.Height})
    end
    table.insert(widths, {"PaperBottom", 0, HEIGHT_BOTTOM_SPRITE})

    local renderPos = basePos
    for _, data in ipairs(widths) do
        --print(data[1], data[2], data[3])
        MENU_SPRITE:SetFrame(data[1], data[2])

        MENU_SPRITE:Render(renderPos)
        renderPos = renderPos + Vector(0, data[3])
    end
    --print("-")
end

local function getSelectedPos()
    if(MENU_SELECTED_ELEMENT <= 0) then
        return SPECIAL_MENU_BUTTONS[MENU_SELECTED_ELEMENT + #SPECIAL_MENU_BUTTONS][2]
    else
        return MENU_PLAGUE_DATA[MENU_SELECTED_ELEMENT][2] + 5
    end
end

local function updateMenu()
    if(MenuManager.GetActiveMenu() == MainMenuType.CHARACTER) then
        if(Input.IsActionTriggered(ButtonAction.ACTION_DROP, 0)) then
            MenuManager.SetActiveMenu(MENU_ID)
            ToyboxMod.SFX:Play(SoundEffect.SOUND_BOOK_PAGE_TURN_12)
        end
    end
    if(MenuManager.GetActiveMenu() == MENU_ID) then
        if(Input.IsActionTriggered(ButtonAction.ACTION_MENUBACK, 0)) then
            MenuManager.SetActiveMenu(MainMenuType.CHARACTER)
            ToyboxMod.SFX:Play(SoundEffect.SOUND_BOOK_PAGE_TURN_12)

            MENU_SELECTED_ELEMENT = 1
        end
        if(Input.IsActionTriggered(ButtonAction.ACTION_MENUCONFIRM, 0)) then
            if(MENU_SELECTED_ELEMENT <= 0) then
                if(MENU_SELECTED_ELEMENT == -2) then -- confirm
                    MenuManager.SetActiveMenu(MainMenuType.CHARACTER)
                    ToyboxMod.SFX:Play(SoundEffect.SOUND_BOOK_PAGE_TURN_12)

                    MENU_SELECTED_ELEMENT = 1
                elseif(MENU_SELECTED_ELEMENT == -1 or MENU_SELECTED_ELEMENT == 0) then -- select/deselect all
                    setAllPlagueMenuToggles((MENU_SELECTED_ELEMENT == -1))
                end
            else
                togglePlagueMenuEffect(MENU_SELECTED_ELEMENT)
            end
        end

        local pressedUp = Input.IsActionPressed(ButtonAction.ACTION_MENUUP, 0)
        local pressedDown = Input.IsActionPressed(ButtonAction.ACTION_MENUDOWN, 0)
        local maxElements = #SPECIAL_MENU_BUTTONS + #MENU_PLAGUE_DATA
        if(pressedUp or pressedDown) then
            MENU_MOVE_FRAMES = MENU_MOVE_FRAMES + 1
            if(MENU_MOVE_FRAMES == 1 or (MENU_MOVE_FRAMES >= 30 and MENU_MOVE_FRAMES % 4 == 0)) then
                local move_dir = pressedUp and -1 or 1

                MENU_SELECTED_ELEMENT = (MENU_SELECTED_ELEMENT + #SPECIAL_MENU_BUTTONS + move_dir - 1) % maxElements + 1
                MENU_SELECTED_ELEMENT = MENU_SELECTED_ELEMENT - #SPECIAL_MENU_BUTTONS
            end
        else
            MENU_MOVE_FRAMES = 0
        end

        local clamp_lower = 50
        local clamp_upper = 80
        local extraOffset = getSelectedPos()
        extraOffset = ToyboxMod:clamp(extraOffset, clamp_lower, MENU_PLAGUE_DATA[#MENU_PLAGUE_DATA][2] - clamp_upper) - clamp_lower

        local desiredViewPos = getViewPos() - Vector(0, extraOffset)

        MenuManager.SetViewPosition(MenuManager.GetViewPosition() + desiredViewPos / 10)
    end
end

local function renderCurseLogic(renderPos)
    local box_width = 1000

    for i, data in ipairs(SPECIAL_MENU_BUTTONS) do
        local pos = renderPos + Vector(0, data[2])

        if(data[1]=="Confirm") then
            local numPlagues = 0
            for _, active in ipairs(MENU_PLAGUE_DATA) do
                if(active[1]) then
                    numPlagues = numPlagues + 1
                end
            end

            local color = ToyboxMod:kcolorLerp(TEXT_COLOR_DARK, TEXT_COLOR_RED, numPlagues/#MENU_PLAGUE_DATA)
            TEXT_FONT:DrawStringScaled("("..tostring(numPlagues).." selected)", pos.X+TEXT_FONT:GetStringWidth("Confirm ")*FONT_SCALE, pos.Y, FONT_SCALE, FONT_SCALE, color)
        end
        TEXT_FONT:DrawStringScaled(data[1], pos.X, pos.Y, FONT_SCALE, FONT_SCALE, TEXT_COLOR_DARK)
    end
    for i, data in ipairs(MENU_PLAGUE_DATA) do
        local pos = renderPos + Vector(0, data[2])

        local curseData = ToyboxMod.PLAGUE_DATA[i]

        local title = (ToyboxMod.PLAGUE_PREFIX .. curseData.Name)
        local tooltip = "\""..curseData.Tooltip.."\""
        TEXT_FONT:DrawStringScaled(title, pos.X, pos.Y, FONT_SCALE, FONT_SCALE, data[1] and TEXT_COLOR_DARK or TEXT_COLOR)
        pos.Y = pos.Y + FONT_SCALE * FONT_LINE_HEIGHT
        TEXT_FONT:DrawStringScaled(tooltip, pos.X, pos.Y, FONT_SCALE_TOOLTIP, FONT_SCALE_TOOLTIP, data[1] and TEXT_COLOR_DARKLESS or TEXT_COLOR_LIGHT)

        if(data[1]) then
            local maxWidth = math.max(TEXT_FONT:GetStringWidth(title) * FONT_SCALE, TEXT_FONT:GetStringWidth(tooltip) * FONT_SCALE_TOOLTIP)

            local posOffset = Vector(maxWidth, 0) + pos
            MENU_SPRITE:SetFrame("Checkmark", 0)
            MENU_SPRITE:Render(posOffset + Vector(15, 1))
        end
    end

    MENU_SPRITE:SetFrame("Cursor", 0)
    MENU_SPRITE:Render(Vector(renderPos.X-14, renderPos.Y+getSelectedPos()+8))
end

local function renderCharacterMenuTag()
    local renderPos = Isaac.WorldToMenuPosition(MainMenuType.CHARACTER, Vector(15, 174))

    local numPlagues = 0
    for _, data in ipairs(MENU_PLAGUE_DATA) do
        if(data[1]) then
            numPlagues = numPlagues + 1
        end
    end
    local allActive = (numPlagues == #MENU_PLAGUE_DATA)

    --WIDGET_SPRITE:SetLayerFrame(0, (allActive and 1 or 0))
    WIDGET_SPRITE:SetLayerFrame(0, 1) -- worn paper looks cooler by default
    WIDGET_SPRITE:SetLayerFrame(1, (numPlagues//10))
    WIDGET_SPRITE:SetLayerFrame(2, (numPlagues%10))
    WIDGET_SPRITE:SetLayerFrame(3, (allActive and 1 or 0))

    WIDGET_SPRITE:Render(renderPos)
end

local function renderMenu()
    local renderPos = getRenderPos()

    renderBackingPaper(renderPos, MENU_PLAGUE_DATA[#MENU_PLAGUE_DATA][2], RENDER_SEED)

    renderPos = renderPos + Vector(140, HEIGHT_TOP_SPRITE - HEIGHT_TOP_REAL)
    renderCurseLogic(renderPos)

    renderCharacterMenuTag()
end

local function mainMenuRender(_)
    updateMenu()
    renderMenu()
end
ToyboxMod:AddPriorityCallback(ModCallbacks.MC_MAIN_MENU_RENDER, CallbackPriority.IMPORTANT, mainMenuRender)

local function gameStarted(_, isContinued)
    if(not isContinued) then
        local data = ToyboxMod:getExtraDataTable()

        data.ACTIVE_PLAGUES = {}

        for i, active in ipairs(MENU_PLAGUE_DATA) do
            data.ACTIVE_PLAGUES[i] = active[1]
        end
    end

    setAllPlagueMenuToggles(false)
end
ToyboxMod:AddPriorityCallback(ModCallbacks.MC_POST_GAME_STARTED, CallbackPriority.IMPORTANT-1, gameStarted)

function ToyboxMod:printActivePlagues()
    local data = ToyboxMod:getExtraDataTable()
    data.ACTIVE_PLAGUES = data.ACTIVE_PLAGUES or {}
    for i, active in ipairs(data.ACTIVE_PLAGUES) do
        print(ToyboxMod.PLAGUE_DATA[i].ID, active)
    end
end