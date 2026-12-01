-- STAND OUT HUB v0.4 | Delta Android
-- Independent tutorial/story switches + on-screen objective detection.
-- NOTE: This build detects visible quest text only. It does NOT yet move,
-- attack, interact with NPCs, or complete quests automatically.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local guiParent = CoreGui
pcall(function()
    if typeof(gethui) == "function" then guiParent = gethui() end
end)

local old = guiParent:FindFirstChild("StandOutHub")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(17,17,19),
    panel = Color3.fromRGB(29,29,32),
    panel2 = Color3.fromRGB(42,42,46),
    yellow = Color3.fromRGB(255,205,45),
    white = Color3.fromRGB(245,245,245),
    muted = Color3.fromRGB(165,165,170),
    green = Color3.fromRGB(85,210,125),
    red = Color3.fromRGB(220,90,80)
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "StandOutHub", ResetOnSpawn = false,
    IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, guiParent)

local main = make("Frame", {
    Name = "Main", Size = UDim2.new(0,520,0,330),
    Position = UDim2.new(0.5,-260,0.5,-165),
    BackgroundColor3 = C.bg, BorderSizePixel = 0
}, gui)
make("UICorner",{CornerRadius=UDim.new(0,12)},main)
make("UIStroke",{Color=C.yellow,Thickness=1.5,Transparency=0.12},main)

local scale = make("UIScale",{Scale=1},main)
local function resize()
    local cam = workspace.CurrentCamera
    if cam then
        local v = cam.ViewportSize
        scale.Scale = math.clamp(math.min(v.X/560,v.Y/390),0.58,1)
    end
end
resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

local top = make("Frame",{
    Size=UDim2.new(1,0,0,45),BackgroundColor3=C.panel,BorderSizePixel=0
},main)
make("UICorner",{CornerRadius=UDim.new(0,12)},top)
make("TextLabel",{
    Size=UDim2.new(1,-130,1,0),Position=UDim2.new(0,14,0,0),
    BackgroundTransparency=1,Text="STAND OUT HUB  v0.5",
    TextColor3=C.yellow,TextSize=18,Font=Enum.Font.GothamBold,
    TextXAlignment=Enum.TextXAlignment.Left
},top)

local status = make("TextLabel",{
    Size=UDim2.new(0,92,1,0),Position=UDim2.new(1,-132,0,0),
    BackgroundTransparency=1,Text="READY",TextColor3=C.green,
    TextSize=10,Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Right
},top)

local hide = make("TextButton",{
    Size=UDim2.new(0,30,0,28),Position=UDim2.new(1,-38,0,8),
    BackgroundColor3=C.panel2,Text="—",TextColor3=C.yellow,
    TextSize=18,Font=Enum.Font.GothamBold,BorderSizePixel=0
},top)
make("UICorner",{CornerRadius=UDim.new(0,7)},hide)

local mini = make("TextButton",{
    Name="ShowHubButton",Size=UDim2.new(0,52,0,52),
    Position=UDim2.new(0,18,0.55,0),BackgroundColor3=C.yellow,
    Text="SO",TextColor3=C.bg,TextSize=17,Font=Enum.Font.GothamBlack,
    BorderSizePixel=0,Visible=false,ZIndex=20
},gui)
make("UICorner",{CornerRadius=UDim.new(1,0)},mini)
make("UIStroke",{Color=C.white,Thickness=1.2},mini)
hide.Activated:Connect(function() main.Visible=false; mini.Visible=true end)
mini.Activated:Connect(function() main.Visible=true; mini.Visible=false end)

-- Drag main panel from its title bar.
local dragging, dragStart, startPos = false, nil, nil
top.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true; dragStart=input.Position; startPos=main.Position
        input.Changed:Connect(function()
            if input.UserInputState==Enum.UserInputState.End then dragging=false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement) then
        local d=input.Position-dragStart
        main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)

local body = make("Frame",{
    Size=UDim2.new(1,-20,1,-58),Position=UDim2.new(0,10,0,51),
    BackgroundColor3=C.panel,BorderSizePixel=0
},main)
make("UICorner",{CornerRadius=UDim.new(0,9)},body)

local function label(text,y,color,size)
    return make("TextLabel",{
        Size=UDim2.new(1,-24,0,24),Position=UDim2.new(0,12,0,y),
        BackgroundTransparency=1,Text=text,TextColor3=color or C.white,
        TextSize=size or 13,Font=Enum.Font.GothamBold,
        TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd
    },body)
end

label("PROGRESSION",10,C.yellow,14)

local tutorialOn, storyOn = false, false
local tutorialButton, storyButton
local function toggleButton(y, initial, callback)
    local b=make("TextButton",{
        Size=UDim2.new(0,64,0,30),Position=UDim2.new(1,-78,0,y),
        BackgroundColor3=initial and C.yellow or C.panel2,
        Text=initial and "ON" or "OFF",
        TextColor3=initial and C.bg or C.white,
        TextSize=11,Font=Enum.Font.GothamBold,BorderSizePixel=0
    },body)
    make("UICorner",{CornerRadius=UDim.new(1,0)},b)
    b.Activated:Connect(function()
        local newState = b.Text ~= "ON"
        b.Text = newState and "ON" or "OFF"
        b.BackgroundColor3 = newState and C.yellow or C.panel2
        b.TextColor3 = newState and C.bg or C.white
        callback(newState)
    end)
    return b
end

label("Auto Tutorial",42,C.white,13)
tutorialButton=toggleButton(39,false,function(v)
    tutorialOn=v
end)
label("Auto Story",82,C.white,13)
storyButton=toggleButton(79,false,function(v)
    storyOn=v
end)

make("Frame",{
    Size=UDim2.new(1,-24,0,1),Position=UDim2.new(0,12,0,120),
    BackgroundColor3=C.panel2,BorderSizePixel=0
},body)
label("LIVE OBJECTIVE DETECTION",130,C.yellow,12)
local tutorialStatus=label("Tutorial: waiting for visible objective...",158,C.muted,11)
local storyStatus=label("Story: waiting for visible objective...",184,C.muted,11)
local modeStatus=label("Both features are OFF.",216,C.muted,11)
local note=make("TextLabel",{
    Size=UDim2.new(1,-24,0,43),Position=UDim2.new(0,12,1,-51),
    BackgroundColor3=C.panel2,Text="v0.5 adds a UI scanner. It does not yet move, fight, or interact.",
    TextColor3=C.muted,TextSize=10,Font=Enum.Font.Gotham,
    TextWrapped=true,BorderSizePixel=0
},body)
make("UICorner",{CornerRadius=UDim.new(0,7)},note)

-- Scan visible UI text. This is deliberately read-only and does not invoke
-- game remotes, simulate combat, or manipulate character movement.
local function collectVisibleText()
    local found={}
    local roots={}
    pcall(function() table.insert(roots,player:FindFirstChildOfClass("PlayerGui")) end)
    table.insert(roots,guiParent)
    for _,root in ipairs(roots) do
        if root then
            for _,obj in ipairs(root:GetDescendants()) do
                if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible then
                    local t=obj.Text
                    if type(t)=="string" and #t>0 then
                        table.insert(found,t:gsub("%s+"," "))
                    end
                end
            end
        end
    end
    return table.concat(found," | ")
end

local function clip(s,n)
    s=(s or ""):gsub("[%c]"," ")
    if #s>n then return s:sub(1,n-3).."..." end
    return s
end

local function detectTutorial(all)
    local lower=all:lower()
    if lower:find("defeat the cop",1,true) then
        return "Trouble Up the Road — Defeat the Cop"
    elseif lower:find("press [q] to dash",1,true) or lower:find("press q to dash",1,true) then
        return "Movement — Sprint and Dash"
    elseif lower:find("trouble up the road",1,true) then
        return "Trouble Up the Road — follow the arrow"
    elseif lower:find("talk to jodio",1,true) or lower:find("jodio",1,true) then
        return "Tutorial — Talk to Jodio"
    elseif lower:find("hey ya",1,true) then
        return "Tutorial — Hey Ya! objective visible"
    end
    return "No recognized tutorial objective visible"
end

local function detectStory(all)
    local lower=all:lower()
    local candidates={"meryl","rohan","hidden vault","diamond","diamotch","hospital","megayacht"}
    for _,word in ipairs(candidates) do
        if lower:find(word,1,true) then
            return "Visible story text: "..word
        end
    end
    -- Generic fallback: show visible quest-like text if present.
    for textPart in all:gmatch("[^|]+") do
        local t=textPart:match("^%s*(.-)%s*$")
        local l=t:lower()
        if l:find("quest",1,true) or l:find("objective",1,true) or l:find("chapter",1,true) then
            return clip(t,58)
        end
    end
    return "No recognized story objective visible"
end


-- Diagnostic scanner: reports visible game UI text and its hierarchy.
-- It is read-only; it does not call game remotes or perform gameplay actions.
local scanButton = make("TextButton",{
    Size=UDim2.new(0,58,0,28),Position=UDim2.new(1,-200,0,8),
    BackgroundColor3=C.panel2,Text="SCAN UI",TextColor3=C.yellow,
    TextSize=10,Font=Enum.Font.GothamBold,BorderSizePixel=0
},top)
make("UICorner",{CornerRadius=UDim.new(0,7)},scanButton)

local diag = make("Frame",{
    Name="DiagnosticPanel",Size=UDim2.new(0,360,0,300),
    Position=UDim2.new(1,10,0,0),BackgroundColor3=C.bg,
    BorderSizePixel=0,Visible=false,ZIndex=30
},main)
make("UICorner",{CornerRadius=UDim.new(0,10)},diag)
make("UIStroke",{Color=C.yellow,Thickness=1.2},diag)
make("TextLabel",{
    Size=UDim2.new(1,-90,0,34),Position=UDim2.new(0,10,0,4),
    BackgroundTransparency=1,Text="VISIBLE GAME UI TEXT",
    TextColor3=C.yellow,TextSize=13,Font=Enum.Font.GothamBold,
    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=31
},diag)
local diagClose=make("TextButton",{
    Size=UDim2.new(0,28,0,26),Position=UDim2.new(1,-34,0,7),
    BackgroundColor3=C.panel2,Text="X",TextColor3=C.white,
    TextSize=12,Font=Enum.Font.GothamBold,BorderSizePixel=0,ZIndex=31
},diag)
make("UICorner",{CornerRadius=UDim.new(0,6)},diagClose)
local diagCopy=make("TextButton",{
    Size=UDim2.new(0,74,0,26),Position=UDim2.new(1,-116,0,7),
    BackgroundColor3=C.yellow,Text="COPY",TextColor3=C.bg,
    TextSize=10,Font=Enum.Font.GothamBold,BorderSizePixel=0,ZIndex=31
},diag)
make("UICorner",{CornerRadius=UDim.new(0,6)},diagCopy)
local diagScroll=make("ScrollingFrame",{
    Size=UDim2.new(1,-16,1,-48),Position=UDim2.new(0,8,0,40),
    BackgroundColor3=C.panel,BorderSizePixel=0,
    ScrollBarThickness=5,CanvasSize=UDim2.new(0,0,0,0),
    AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=31
},diag)
make("UICorner",{CornerRadius=UDim.new(0,7)},diagScroll)
local diagText=make("TextLabel",{
    Size=UDim2.new(1,-12,0,0),AutomaticSize=Enum.AutomaticSize.Y,
    Position=UDim2.new(0,6,0,5),BackgroundTransparency=1,
    Text="Tap SCAN UI to inspect visible game text.",
    TextColor3=C.white,TextSize=10,Font=Enum.Font.Code,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
    TextWrapped=true,ZIndex=32
},diagScroll)
local lastReport=""
local function runUiScan()
    local pg=player:FindFirstChildOfClass("PlayerGui")
    local rows={}
    if pg then
        for _,obj in ipairs(pg:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                local ok,visible=pcall(function()
                    return obj.Visible and obj.Text and obj.Text:gsub("%s+"," ")
                end)
                if ok and visible and #visible>0 then
                    local path=obj.Name
                    local parent=obj.Parent
                    local depth=0
                    while parent and parent~=pg and depth<5 do
                        path=parent.Name.."/"..path
                        parent=parent.Parent
                        depth=depth+1
                    end
                    table.insert(rows,"["..path.."] "..tostring(visible):sub(1,180))
                end
            end
        end
    end
    table.sort(rows)
    if #rows==0 then
        lastReport="No visible TextLabel/TextButton text found in PlayerGui.\nTry opening the quest/tutorial panel and scan again."
    else
        lastReport="STAND OUT HUB v0.5 UI SCAN\nVisible text items: "..#rows.."\n\n"..table.concat(rows,"\n")
    end
    diagText.Text=lastReport
    diagScroll.CanvasPosition=Vector2.new(0,0)
end
scanButton.Activated:Connect(function()
    diag.Visible=not diag.Visible
    if diag.Visible then runUiScan() end
end)
diagClose.Activated:Connect(function() diag.Visible=false end)
diagCopy.Activated:Connect(function()
    local copied=false
    if type(setclipboard)=="function" then
        copied=pcall(setclipboard,lastReport)
    elseif type(toclipboard)=="function" then
        copied=pcall(toclipboard,lastReport)
    end
    diagCopy.Text=copied and "COPIED" or "NO CLIP"
    task.delay(1.5,function()
        if diagCopy and diagCopy.Parent then diagCopy.Text="COPY" end
    end)
end)

task.spawn(function()
    while gui.Parent do
        local all=collectVisibleText()
        local t=detectTutorial(all)
        local s=detectStory(all)
        tutorialStatus.Text="Tutorial: "..clip(t,64)
        storyStatus.Text="Story: "..clip(s,64)
        if tutorialOn and storyOn then
            modeStatus.Text="Both switches ON — detection only."
            modeStatus.TextColor3=C.yellow
        elseif tutorialOn then
            modeStatus.Text="Auto Tutorial ON — detection only."
            modeStatus.TextColor3=C.green
        elseif storyOn then
            modeStatus.Text="Auto Story ON — detection only."
            modeStatus.TextColor3=C.green
        else
            modeStatus.Text="Both features are OFF."
            modeStatus.TextColor3=C.muted
        end
        task.wait(1)
    end
end)

status.Text="v0.4"
