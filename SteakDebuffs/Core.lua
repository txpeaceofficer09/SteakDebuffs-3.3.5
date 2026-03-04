local frame = CreateFrame("Frame", "SteakDebuffBarsAnchor", UIParent)

frame:SetSize(200, 20)
frame:SetPoint("CENTER", -300, 0)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

local bars = {}
local combatStartTime = 0
local inCombat = false
local BAR_WIDTH, BAR_HEIGHT = 200, 20
local SPACING = 2


local function CreateBar(parent, index)
	local bar = CreateFrame("StatusBar", nil, parent)
	bar:SetSize(200, 18)
	bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -(index - 1) * 20)
	bar:SetStatusBarTexture("Interface\\TARGETINGFRAME\\UI-StatusBar")
	bar:SetStatusBarColor(0.5, 0.5, 1)
	bar:SetMinMaxValues(0, 1)

	-- ICON
	bar.icon = bar:CreateTexture(nil, "ARTWORK")
	bar.icon:SetSize(18, 18)
	bar.icon:SetPoint("LEFT", bar, "LEFT", -20, 0)
	bar.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

	-- BACKGROUND
	bar.bg = bar:CreateTexture(nil, "BACKGROUND")
	bar.bg:SetAllPoints()
	bar.bg:SetTexture(0, 0, 0, 0.5)

	-- TEXT
	bar.text = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	bar.text:SetFont("Interface\\SteakDebuffs\\Audiowide-Regular.ttf", 8, "OUTLINE")
	bar.text:SetPoint("LEFT", bar, "LEFT", 2, 0)

	-- TIME
	bar.time = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	bar.time:SetFont("Interface\\SteakDebuffs\\Audiowide-Regular.ttf", 8, "OUTLINE")
	bar.time:SetPoint("RIGHT", bar, "RIGHT", -2, 0)

	return bar
end

local function UpdateDebuffBars()
	for _, bar in ipairs(bars) do
		bar:Hide()
	end

	if not UnitExists("target") then return end

	local unit = UnitInVehicle("player") and "vehicle" or "player"

	local index = 1

	for i = 1, 40 do
		local name, rank, icon, count, debuffType, duration, expirationTime, caster, isStealable = UnitDebuff("target", i)

		if not name then break end

		if caster == unit then
			local bar = bars[index] or CreateBar(frame, index)
			bars[index] = bar

			if count >= 1 then
				bar.text:SetText(name.." ["..count.."]")
			else
				bar.text:SetText(name)
			end

			bar.duration = duration
			bar.expiration = expirationTime
			bar.stacks = count
			bar.name = name

			bar.icon:SetTexture(icon)

			bar:SetMinMaxValues(0, duration)
			bar:SetValue(expirationTime - GetTime())

			bar:Show()
			index = index + 1
		end
	end
end

local function OnUpdate(self, elapsed)
	for _, bar in ipairs(bars) do
		if bar:IsShown() then
			local remaining = bar.expiration - GetTime()
			if remaining <= 0 then
				bar:Hide()
			else
				bar:SetValue(remaining)
				bar.time:SetText(string.format("%.1f", remaining))
			end
		end
	end
end

local function OnEvent(self, event, unit)
	--if event == "PLAYER_TARGET_CHANGED" or unit == "target" then
		UpdateDebuffBars()
	--end
end

frame:RegisterEvent("UNIT_AURA")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("UNIT_ENTERED_VEHICLE")
frame:RegisterEvent("UNIT_EXITED_VEHICLE")

frame:SetScript("OnUpdate", OnUpdate)
frame:SetScript("OnEvent", OnEvent)
