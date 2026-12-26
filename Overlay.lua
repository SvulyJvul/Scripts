task.spawn(function()
	local TEXT = "Made by Error101_s in discord"
	local KICK = "why are you trying to remove my credits >:("
	local WARN = { "Don't remove my credits!", "Remove my credits again and you get kicked!" }

	local env = (getgenv and getgenv()) or _G
	if env.OverlayOn == game.JobId then return end
	env.OverlayOn = game.JobId

	local Players = game:GetService("Players")
	while not Players.LocalPlayer do task.wait(0.1) end
	local lp = Players.LocalPlayer

	local gui, label, line, was, lastAt, tall, private
	local function height()
		local cam = workspace.CurrentCamera
		return cam and cam.ViewportSize.Y or 1080
	end
	local count = 0
	local function look()
		return { gui.Parent, gui.Enabled, gui.DisplayOrder, label.Parent, label.Text, label.Visible, label.TextTransparency, label.TextSize, label.TextScaled,
			label.TextColor3, label.Position, label.Size, label.AnchorPoint, label.Rotation, label.ZIndex, label.MaxVisibleGraphemes, label.ClipsDescendants,
			line.Parent, line.Transparency, line.Color, line.Thickness }
	end
	local function put()
		if gui then pcall(gui.Destroy, gui) end
		tall = height()
		local size = math.clamp(math.floor(tall * 0.02 + 0.5), 14, 44)
		gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Overlay", false, 60
		label = Instance.new("TextLabel")
		label.Name, label.Text, label.TextSize, label.Font = "Line", TEXT, size, Enum.Font.SourceSansSemibold
		label.TextColor3, label.TextTransparency, label.BackgroundTransparency = Color3.new(1, 1, 1), 0.1, 1
		label.TextXAlignment, label.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Bottom
		label.AnchorPoint, label.Position, label.Size = Vector2.new(0, 1), UDim2.new(0, 10, 1, -8), UDim2.fromOffset(size * 16, size + 4)
		label.Active, label.Interactable, label.AutoLocalize = false, false, false
		line = Instance.new("UIStroke")
		line.Thickness, line.Transparency, line.Parent = math.max(1, size / 14), 0.35, label
		label.Parent = gui
		local ok, hui = pcall(function() return gethui() end)
		private = ok and typeof(hui) == "Instance" and hui ~= lp:FindFirstChildOfClass("PlayerGui") and not hui:IsDescendantOf(lp)
		gui.Parent = ok and typeof(hui) == "Instance" and hui or lp:WaitForChild("PlayerGui")
		was = look()
	end
	local function same()
		local now = look()
		for n = 1, 21 do if now[n] ~= was[n] then return false, n end end
		return true
	end

	put()
	game:GetService("RunService").Heartbeat:Connect(function()
		local fine, what = same()
		if fine then
			if height() ~= tall then put() end
			return
		end
		put()
		-- games clear or hide every gui in PlayerGui (menus, cutscenes, respawns): the credits come back, and nobody gets blamed.
		-- Only a changed text or look, or a gui taken out of the executor's own folder, is somebody removing them.
		if what <= 4 and not private then return end
		if lastAt and os.clock() - lastAt > 120 then count = 0 end
		if lastAt and os.clock() - lastAt < 2 then return end
		lastAt = os.clock()
		count += 1
		if count > #WARN then return lp:Kick(KICK) end
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Warning " .. count .. "/" .. #WARN, Text = WARN[count], Duration = 6 })
		end)
	end)
end)
