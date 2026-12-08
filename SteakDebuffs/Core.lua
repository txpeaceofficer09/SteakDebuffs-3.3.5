SteakDebuffBarsDB = {
	["p"] = "TOPLEFT",
	["x"] = 200,
	["y"] = 200,
	["lock"] = false
}

SteakDebuffBars = {
	bars = {},
	combatStartTime = 0,
	inCombat = false,
	barWidth = 200,
	barHeight = 20,
	barTexture = "Interface\\TARGETINGFRAME\\UI-StatusBar",
	barSpacing = 2,
	iconSize = 20,
	fontSize = 8,
	fontFile = "Interface\\AddOns\\SteakDebuffs\\Audiowide-Regular.ttf",
	events = {
		"UNIT_AURA",
		"PLAYER_TARGET_CHANGED",
		--"UNIT_ENTERED_VEHICLE",
		--"UNIT_EXITED_VEHICLE"
	},
	Init = function(self)
		if self.initialized then return end
		self.initialized = true

		self.frame = CreateFrame("Frame", "SteakDebuffBarsAnchor", UIParent)

		self.frame:SetSize(200, 20)
		self.frame:SetPoint("CENTER", -300, 0)
		self.frame:SetMovable(true)
		self.frame:EnableMouse(true)
		self.frame:RegisterForDrag("LeftButton")

		self.frame:SetScript("OnMouseDown", function(self, button)
			self:StartMoving()
		end)

		self.frame:SetScript("OnMouseUp", function(self, button)
			SteakDebuffBarsDB.p, _, _, SteakDebuffBarsDB.x, SteakDebuffBarsDB.y = self:GetPoint()

			self:StopMovingOrSizing()
		end)


		for _, event in ipairs(self.events) do
			self.frame:RegisterEvent(event)
		end

		self.frame:SetScript("OnEvent", function(_, event, ...)
			if self[event] then
				self[event](self, ...)
			end
		end)

		self.frame:SetScript("OnUpdate", function(_, elapsed)
			self:OnUpdate(elapsed)
		end)
	end,
	CreateBar = function(self, parent, index)
		local bar = CreateFrame("StatusBar", nil, parent)
		bar:SetSize(self.barWidth, self.barHeight)
		bar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -((index - 1) * (self.barHeight + self.barSpacing)))
		bar:SetStatusBarTexture(self.barTexture)
		bar:SetStatusBarColor(0.5, 0.5, 1)
		bar:SetMinMaxValues(0, 1)

		bar.icon = bar:CreateTexture(nil, "ARTWORK")
		bar.icon:SetSize(self.iconSize, self.iconSize)
		bar.icon:SetPoint("LEFT", bar, "LEFT", -20, 0)
		bar.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

		bar.bg = bar:CreateTexture(nil, "BACKGROUND")
		bar.bg:SetAllPoints()
		bar.bg:SetTexture(0, 0, 0, 0.5)

		bar.text = bar:CreateFontString(nil, "OVERLAY")
		bar.text:SetFont(self.fontFile, self.fontSize, "OUTLINE")
		bar.text:SetPoint("LEFT", bar, "LEFT", 2, 0)

		bar.time = bar:CreateFontString(nil, "OVERLAY")
		bar.time:SetFont(self.fontFile, self.fontSize, "OUTLINE")
		bar.time:SetPoint("RIGHT", bar, "RIGHT", -2, 0)

		return bar
	end,
	UpdateDebuffBars = function(self)
		for _, bar in ipairs(self.bars) do
			bar:Hide()
		end

		if not UnitExists("target") then return end
		local unit = UnitInVehicle("player") and "vehicle" or "player"

		local index = 1

		for i = 1, 40 do
			local name, rank, icon, count, debuffType, duration, expirationTime, caster, isStealable = UnitDebuff("target", i)

			if not name then break end

			if caster and UnitIsUnit(caster, unit) then
				local bar = self.bars[index] or self:CreateBar(self.frame, index)
				self.bars[index] = bar

				if count >= 1 then
					bar.text:SetText(name.." ["..count.."]")
				else
					bar.text:SetText(name)
				end

				bar.duration = duration or 0
				bar.expiration = expirationTime or 0
				bar.stacks = count
				bar.name = name

				bar.icon:SetTexture(icon)

				if duration and duration > 0 and expirationTime and expirationTime > 0 then
					local remaining = math.max(0, expirationTime - GetTime())

					bar:SetMinMaxValues(0, duration)
					bar:SetValue(remaining)
					bar.time:SetText(("%.1f"):format(remaining))
				else
					bar:SetMinMaxValues(0, 1)
					bar:SetValue(1)
					bar.time:SetText("")
				end

				--bar:SetMinMaxValues(0, duration)
				--bar:SetValue(expirationTime - GetTime())

				bar:Show()
				index = index + 1
			end
		end
	end,
	OnUpdate = function(self, elapsed)
		for _, bar in ipairs(self.bars) do
			if bar:IsShown() then
				if bar.expiration and bar.expiration > 0 then
					local remaining = math.max(0, bar.expiration - GetTime())

					if remaining <= 0 then
						bar:Hide()
					else
						bar:SetValue(remaining)
						bar.time:SetText(("%.1f"):format(remaining))
					end
				end
			end
		end
	end,
	UNIT_AURA = function(self, unit)
		if unit == "target" then
			self:UpdateDebuffBars()
		end
	end,
	PLAYER_TARGET_CHANGED = function(self)
		self:UpdateDebuffBars()
	end,
	VARIABLES_LOADED = function(self)
		local frame = self and self.frame or self
                if not frame then frame = SteakDebuffBars.frame end

                if SteakDebuffBarsDB.lock == true then
                        frame:EnableMouse(false)
                        frame:SetMovable(false)
                else
                        frame:EnableMouse(true)
                        frame:SetMovable(true)
                end

                frame:SetPoint(SteakDebuffBarsDB.p, UIParent, SteakDebuffBarsDB.p, SteakDebuffBarsDB.x, SteakDebuffBarsDB.y)
	end
	--[[
	UNIT_ENTERED_VEHICLE = function(self, unit)
		self:UpdateDebuffBars()
	end,
	UNIT_EXITED_VEHICLE = function(self, unit)
		self:UpdateDebuffBars()
	end
	]]
}

SteakDebuffBars:Init()
