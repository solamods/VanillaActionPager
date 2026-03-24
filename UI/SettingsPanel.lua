local addonName, ns = ...

ns.SettingsPanel = {}

local frame = nil

local function CreateDropdown(parent, label, modifier, yOffset)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(250, 40)
    container:SetPoint("TOPLEFT", parent, "TOPLEFT", 20, yOffset)

    local text = container:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("LEFT", container, "LEFT", 0, 0)
    text:SetText(label)

    local dropdown = CreateFrame("Frame", "VAPDropdown" .. modifier, container, "UIDropDownMenuTemplate")
    dropdown:SetPoint("LEFT", text, "RIGHT", 10, -2)

    UIDropDownMenu_SetWidth(dropdown, 80)

    local function Initialize(self, level)
        local info = UIDropDownMenu_CreateInfo()

        -- "Off" option
        info.text = "Off"
        info.value = 0
        info.checked = (ns.GetMapping(modifier) == 0)
        info.func = function()
            ns.SetMapping(modifier, 0)
            UIDropDownMenu_SetText(dropdown, "Off")
        end
        UIDropDownMenu_AddButton(info, level)

        -- Bar pages 2-6
        for page = 2, ns.MAX_PAGE do
            info = UIDropDownMenu_CreateInfo()
            info.text = "Bar " .. page
            info.value = page
            info.checked = (ns.GetMapping(modifier) == page)
            info.func = function()
                ns.SetMapping(modifier, page)
                UIDropDownMenu_SetText(dropdown, "Bar " .. page)
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end

    UIDropDownMenu_Initialize(dropdown, Initialize)

    local current = ns.GetMapping(modifier)
    if current == 0 then
        UIDropDownMenu_SetText(dropdown, "Off")
    else
        UIDropDownMenu_SetText(dropdown, "Bar " .. current)
    end

    return container
end

function ns.SettingsPanel:Create()
    if frame then return frame end

    frame = CreateFrame("Frame", "VanillaActionPagerSettings", UIParent, "BackdropTemplate")
    frame:SetSize(320, 280)
    frame:SetPoint("CENTER")
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetFrameStrata("DIALOG")

    -- Title
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -16)
    title:SetText("VanillaActionPager")

    -- Close button
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)

    -- Enable checkbox
    local enableCheck = CreateFrame("CheckButton", "VAPEnableCheck", frame, "UICheckButtonTemplate")
    enableCheck:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -44)
    enableCheck.text = enableCheck:GetFontString() or _G[enableCheck:GetName() .. "Text"]
    if enableCheck.text then
        enableCheck.text:SetText("Enabled")
    end
    enableCheck:SetChecked(ns.IsEnabled())
    enableCheck:SetScript("OnClick", function(self)
        ns.SetEnabled(self:GetChecked())
    end)

    -- Modifier dropdowns
    CreateDropdown(frame, "Shift:", "SHIFT", -80)
    CreateDropdown(frame, "Ctrl:",  "CTRL",  -120)
    CreateDropdown(frame, "Alt:",   "ALT",   -160)

    -- Restore page dropdown
    local restoreContainer = CreateFrame("Frame", nil, frame)
    restoreContainer:SetSize(250, 40)
    restoreContainer:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -200)

    local restoreText = restoreContainer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    restoreText:SetPoint("LEFT", restoreContainer, "LEFT", 0, 0)
    restoreText:SetText("Default bar:")

    local restoreDropdown = CreateFrame("Frame", "VAPRestoreDropdown", restoreContainer, "UIDropDownMenuTemplate")
    restoreDropdown:SetPoint("LEFT", restoreText, "RIGHT", 10, -2)
    UIDropDownMenu_SetWidth(restoreDropdown, 80)

    UIDropDownMenu_Initialize(restoreDropdown, function(self, level)
        for page = 1, ns.MAX_PAGE do
            local info = UIDropDownMenu_CreateInfo()
            info.text = "Bar " .. page
            info.value = page
            info.checked = (ns.GetRestorePage() == page)
            info.func = function()
                ns.SetRestorePage(page)
                UIDropDownMenu_SetText(restoreDropdown, "Bar " .. page)
            end
            UIDropDownMenu_AddButton(info, level)
        end
    end)
    UIDropDownMenu_SetText(restoreDropdown, "Bar " .. ns.GetRestorePage())

    -- Escape to close
    tinsert(UISpecialFrames, frame:GetName())

    frame:Hide()
    return frame
end

function ns.SettingsPanel:Toggle()
    local panel = ns.SettingsPanel:Create()
    if panel:IsShown() then
        panel:Hide()
    else
        panel:Show()
    end
end
