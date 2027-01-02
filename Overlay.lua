task.spawn(function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local StarterGui = game:GetService("StarterGui")

	local player = Players.LocalPlayer
	while not player do
		task.wait()
		player = Players.LocalPlayer
	end

	local env = getgenv and getgenv() or _G
	if env.OverlayTagsOn == game.JobId then return end
	env.OverlayTagsOn = game.JobId

	local TESTER = { name = "Tester", color = Color3.fromRGB(226, 155, 16), edge = Color3.fromRGB(120, 74, 0) }
	local roles = {
		[10798240125] = { name = "Lonercone", job = "Audio/texture/model maker", color = Color3.fromRGB(0, 132, 220), edge = Color3.fromRGB(0, 62, 112) },
		[4119203927] = { name = "Scripter", color = Color3.fromRGB(205, 52, 52), edge = Color3.fromRGB(104, 16, 16) },
	}
	for _, id in {
		8029999470, 11884341061, 11348624296, 11329447218, 11763937277, 5110940331, 3860537838, 5263453949, 8990132032, 11934556693,
		7070952339, 10029707647, 11940617199, 5450019616, 7769708400, 293598013, 7802760769, 4163337391, 1404086794, 11966870617, 12333422207,
	} do
		roles[id] = TESTER
	end

	local function make(class, props, parent)
		local object = Instance.new(class)
		for key, value in props do object[key] = value end
		object.Parent = parent
		return object
	end

	local hidden = gethui and gethui()
	local function home() return hidden or player:WaitForChild("PlayerGui") end
	local function viewHeight()
		local camera = workspace.CurrentCamera
		return camera and camera.ViewportSize.Y or 1080
	end

	local screen, line, stroke, built, shot

	local function snapshot()
		return {
			screen.Parent, screen.Enabled, screen.DisplayOrder, line.Parent,
			line.Text, line.Visible, line.TextTransparency, line.TextColor3, line.TextSize, line.Size, line.Position,
			line.AnchorPoint, line.BackgroundTransparency, line.Font, line.TextXAlignment, line.TextYAlignment, line.ZIndex,
			stroke.Parent, stroke.Thickness, stroke.Transparency, stroke.Color,
		}
	end

	local function build()
		if screen then pcall(screen.Destroy, screen) end
		built = viewHeight()
		local size = math.clamp(math.round(built * 0.02), 14, 44)
		screen = make("ScreenGui", { Name = "Overlay", DisplayOrder = 60, ResetOnSpawn = false })
		line = make("TextLabel", {
			Name = "Line", Text = "Made by Error101_s in discord", AutoLocalize = false, BackgroundTransparency = 1,
			TextColor3 = Color3.new(1, 1, 1), TextTransparency = 0.1, TextSize = size, Font = Enum.Font.SourceSansSemibold,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom,
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -8), Size = UDim2.fromOffset(size * 16, size + 4),
		}, screen)
		stroke = make("UIStroke", { Thickness = math.max(1, size / 14), Transparency = 0.35 }, line)
		screen.Parent = home()
		shot = snapshot()
	end

	local strikes, struckAt = 0, 0
	local function strike()
		local now = os.clock()
		if now - struckAt < 2 then return end
		if now - struckAt > 120 then strikes = 0 end
		strikes, struckAt = strikes + 1, now
		if strikes >= 3 then
			player:Kick("why are you trying to remove my credits >:(")
			return
		end
		pcall(StarterGui.SetCore, StarterGui, "SendNotification", {
			Title = "Warning " .. strikes .. "/2",
			Text = strikes == 1 and "Don't remove my credits!" or "Remove my credits again and you get kicked!",
			Duration = 6,
		})
	end

	local function watch()
		if viewHeight() ~= built then return build() end
		local ok, now = pcall(snapshot)
		if ok then
			local changed, tampered = false, false
			for i = 1, 21 do
				if now[i] ~= shot[i] then
					changed = true
					if i > 4 or hidden then tampered = true end
				end
			end
			if not changed then return end
			build()
			if tampered then strike() end
		else
			build()
			strike()
		end
	end

	local tags = {}

	local function label(parent, words, size)
		local text = make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, Text = words, TextColor3 = Color3.new(1, 1, 1), TextSize = size }, parent)
		make("UIStroke", { Color = Color3.new(), Thickness = 1.5 }, text)
		return text
	end

	local function sign(role)
		local board = make("BillboardGui", {
			Name = "OverlayTag", Size = UDim2.fromOffset(340, 52), StudsOffsetWorldSpace = Vector3.new(0, 1.6, 0),
			SizeOffset = Vector2.new(0, 1.25), MaxDistance = 80, ResetOnSpawn = false,
		})
		local pill = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, role.job and -24 or -3), AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 24), BackgroundColor3 = role.color, BorderSizePixel = 0,
		}, board)
		make("UICorner", { CornerRadius = UDim.new(0, 7) }, pill)
		make("UIStroke", { Color = role.edge, Thickness = 2 }, pill)
		make("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, pill)
		local name = label(pill, role.name, 16)
		name.AutomaticSize, name.Size = Enum.AutomaticSize.X, UDim2.fromScale(0, 1)
		if role.job then
			local job = label(board, role.job, 15)
			job.Position, job.Size = UDim2.fromOffset(0, 32), UDim2.new(1, 0, 0, 18)
		end
		board.Parent = home()
		return board
	end

	local function otherTag(head)
		local gui = player:FindFirstChild("PlayerGui")
		for _, child in gui and gui:GetChildren() or {} do
			if (child.Name == "BphoneTester" or child.Name == "PortalGunTag") and child:IsA("BillboardGui") and child.Enabled and child.Adornee == head then return true end
		end
		return false
	end

	local function firstPerson()
		local camera = workspace.CurrentCamera
		return camera ~= nil and (camera.CFrame.Position - camera.Focus.Position).Magnitude < 1
	end

	local function refresh()
		for who, board in tags do
			if who.Parent ~= Players then
				board:Destroy()
				tags[who] = nil
			end
		end
		for _, who in Players:GetPlayers() do
			local role = roles[who.UserId]
			if role then
				local head = who.Character and who.Character:FindFirstChild("Head")
				local board = tags[who]
				if head and (not board or not board.Parent) then
					if board then board:Destroy() end
					board = sign(role)
					tags[who] = board
				end
				if board then
					board.Adornee = head
					board.Enabled = head ~= nil and not otherTag(head) and not (who == player and firstPerson())
				end
			end
		end
	end

	build()
	local waited = 0
	RunService.Heartbeat:Connect(function(step)
		watch()
		waited += step
		if waited < 0.25 then return end
		waited = 0
		refresh()
	end)
end)
