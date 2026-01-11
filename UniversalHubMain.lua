if not game:IsLoaded() then game.Loaded:Wait() end
local P,RS,UIS,Stats=game:GetService("Players"),game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("Stats")
local LP=P.LocalPlayer

local gui=Instance.new("ScreenGui",LP.PlayerGui)
gui.ResetOnSpawn=false

local float=Instance.new("TextButton",gui)
float.Size=UDim2.new(0,46,0,46)
float.Position=UDim2.new(0,20,0.5,-23)
float.Text=""
float.Active=true
float.Draggable=true
float.AutoButtonColor=false

local fstroke=Instance.new("UIStroke",float)
fstroke.Thickness=2

local main=Instance.new("Frame",gui)
main.Size=UDim2.new(0,520,0,360)
main.Position=UDim2.new(0.5,-260,0.5,-180)
main.BackgroundColor3=Color3.fromRGB(18,18,18)
main.Visible=false
main.Active=true
main.Draggable=true

float.MouseButton1Click:Connect(function()
	main.Visible=not main.Visible
end)

local stroke=Instance.new("UIStroke",main)
stroke.Thickness=2

local title=Instance.new("TextLabel",main)
title.Size=UDim2.new(1,0,0,42)
title.BackgroundTransparency=1
title.Text="UNIVERSAL HUB"
title.Font=Enum.Font.GothamBold
title.TextScaled=true

local info=Instance.new("TextLabel",main)
info.Position=UDim2.new(0,0,0,42)
info.Size=UDim2.new(1,0,0,22)
info.BackgroundTransparency=1
info.TextColor3=Color3.fromRGB(180,180,180)
info.TextScaled=true

RS.RenderStepped:Connect(function()
	local c=Color3.fromHSV((tick()%6)/6,1,1)
	float.BackgroundColor3=c
	fstroke.Color=c
	stroke.Color=c
	title.TextColor3=c
	local fps=math.floor(1/RS.RenderStepped:Wait())
	local ping=Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	info.Text="FPS: "..fps.." | Ping: "..math.floor(ping)
end)

local tabs=Instance.new("Frame",main)
tabs.Position=UDim2.new(0,0,0,64)
tabs.Size=UDim2.new(0,120,1,-64)
tabs.BackgroundColor3=Color3.fromRGB(22,22,22)

local content=Instance.new("Frame",main)
content.Position=UDim2.new(0,120,0,64)
content.Size=UDim2.new(1,-120,1,-64)
content.BackgroundTransparency=1

local pages={}
local function Page(n)
	local f=Instance.new("Frame",content)
	f.Size=UDim2.new(1,0,1,0)
	f.Visible=false
	pages[n]=f
	return f
end

local function Tab(n,y)
	local b=Instance.new("TextButton",tabs)
	b.Size=UDim2.new(1,0,0,40)
	b.Position=UDim2.new(0,0,0,y)
	b.Text=n
	b.BackgroundColor3=Color3.fromRGB(30,30,30)
	b.TextColor3=Color3.new(1,1,1)
	b.MouseButton1Click:Connect(function()
		for _,p in pairs(pages) do p.Visible=false end
		pages[n].Visible=true
	end)
end

local function Btn(p,t,y)
	local b=Instance.new("TextButton",p)
	b.Size=UDim2.new(0,260,0,34)
	b.Position=UDim2.new(0,20,0,y)
	b.Text=t
	b.BackgroundColor3=Color3.fromRGB(35,35,35)
	b.TextColor3=Color3.new(1,1,1)
	return b
end

local mainPage=Page("Main")
local tpPage=Page("Teleport")
mainPage.Visible=true

Tab("Main",0)
Tab("Teleport",45)

local esp,fly,noclip,god=false,false,false,false
local bv,bg

RS.Heartbeat:Connect(function()
	if god and LP.Character and LP.Character:FindFirstChild("Humanoid") then
		local h=LP.Character.Humanoid
		h.MaxHealth=math.huge
		h.Health=h.MaxHealth
	end
end)

RS.Stepped:Connect(function()
	if noclip and LP.Character then
		for _,v in pairs(LP.Character:GetDescendants()) do
			if v:IsA("BasePart") then v.CanCollide=false end
		end
	end
end)

RS.RenderStepped:Connect(function()
	if fly and bv and bg then
		local d=Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then d+=workspace.CurrentCamera.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then d-=workspace.CurrentCamera.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then d-=workspace.CurrentCamera.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then d+=workspace.CurrentCamera.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then d+=Vector3.new(0,1,0) end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then d-=Vector3.new(0,1,0) end
		bv.Velocity=d*80
		bg.CFrame=workspace.CurrentCamera.CFrame
	end
end)

local function Fly(on)
	local c=LP.Character
	if not c or not c:FindFirstChild("HumanoidRootPart") then return end
	if on then
		bv=Instance.new("BodyVelocity",c.HumanoidRootPart)
		bv.MaxForce=Vector3.new(9e9,9e9,9e9)
		bg=Instance.new("BodyGyro",c.HumanoidRootPart)
		bg.MaxTorque=Vector3.new(9e9,9e9,9e9)
	else
		if bv then bv:Destroy() end
		if bg then bg:Destroy() end
	end
end

Btn(mainPage,"FLY : OFF",20).MouseButton1Click:Connect(function(b)
	fly=not fly
	b.Text="FLY : "..(fly and"ON"or"OFF")
	Fly(fly)
end)

Btn(mainPage,"NOCLIP : OFF",70).MouseButton1Click:Connect(function(b)
	noclip=not noclip
	b.Text="NOCLIP : "..(noclip and"ON"or"OFF")
end)

Btn(mainPage,"GODMODE : OFF",120).MouseButton1Click:Connect(function(b)
	god=not god
	b.Text="GODMODE : "..(god and"ON"or"OFF")
end)

Btn(tpPage,"TP NEXT PLAYER",20).MouseButton1Click:Connect(function()
	for _,p in pairs(P:GetPlayers()) do
		if p~=LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			LP.Character.HumanoidRootPart.CFrame=p.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,3)
			break
		end
	end
end)
