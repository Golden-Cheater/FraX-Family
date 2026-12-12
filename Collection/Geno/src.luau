local fenv:any = getfenv(0)
local ref:any = fenv.cloneref or function(i:any) return i end
local plrs = ref(game:GetService("Players"))
local uis = ref(game:GetService("UserInputService"))
local tweens = ref(game:GetService("TweenService"))
local lighting = ref(game:GetService("Lighting"))
local studio = ref(game:GetService("RunService")):IsStudio()
local coregui = ref(game:GetService("CoreGui"))
local workspace = ref(game:GetService("Workspace"))

local env:any = fenv.getgenv and fenv.getgenv() or _G

local mousebtn,touch,mousemove = Enum.UserInputType.MouseButton1,Enum.UserInputType.Touch,Enum.UserInputType.MouseMovement
local mobile = uis.TouchEnabled and not uis.KeyboardEnabled

local lib:any = {}
lib.Origin = -60

local magma = {
  Window = Color3.fromRGB(31,25,25),
  Title_Bg = Color3.fromRGB(20,16,17),
  Bar_Line = Color3.fromRGB(224,103,58),
  Btn = Color3.fromRGB(45,36,36),
  Btn_Hover = Color3.fromRGB(62,45,42),
  Btn_Press = Color3.fromRGB(224,103,58),
  Checkbox = Color3.fromRGB(20,16,17),
  Checkbox_Fill = Color3.fromRGB(224,103,58),
  Slider_Track = Color3.fromRGB(45,36,36),
  Slider_Fill = Color3.fromRGB(224,103,58),
  Input = Color3.fromRGB(20,16,17),
  Dropdown_Item = Color3.fromRGB(45,36,36),
  Dropdown_Item_Hover = Color3.fromRGB(224,103,58),
  ScrollBar = Color3.fromRGB(224,103,58),
  Text = Color3.fromRGB(246,239,235),
  Dim = Color3.fromRGB(171,157,151),
  Mob = Color3.fromRGB(20,16,17),
  Mob_Btn = Color3.fromRGB(45,36,36),
  Mob_Text = Color3.fromRGB(224,103,58),
}

local themes:any = {
  Current = "Magma",
  Presets = {
    Magma = magma,
  },
}
local tracked:{[any]:{[string]:string}} = setmetatable({},{__mode = "k"})::any
local function Pal():any return themes.Presets[themes.Current] end

lib.Theme = {}

function lib.Theme:Add(name:string,palette:{[string]:any})
  local base:{[string]:any} = {}
  for k,v in magma do base[k] = v end
  for k,v in palette do base[k] = v end
  themes.Presets[name] = base
  return {Set = function() lib.Theme:Set(name) end}
end

lib.Theme:Add("Moss",{
  Window = Color3.fromRGB(27,35,30),
  Title_Bg = Color3.fromRGB(17,24,20),
  Bar_Line = Color3.fromRGB(126,177,133),
  Btn = Color3.fromRGB(38,49,42),
  Btn_Hover = Color3.fromRGB(51,65,55),
  Btn_Press = Color3.fromRGB(126,177,133),
  Checkbox = Color3.fromRGB(17,24,20),
  Checkbox_Fill = Color3.fromRGB(126,177,133),
  Slider_Track = Color3.fromRGB(38,49,42),
  Slider_Fill = Color3.fromRGB(126,177,133),
  Input = Color3.fromRGB(17,24,20),
  Dropdown_Item = Color3.fromRGB(38,49,42),
  Dropdown_Item_Hover = Color3.fromRGB(126,177,133),
  ScrollBar = Color3.fromRGB(126,177,133),
  Text = Color3.fromRGB(240,246,240),
  Dim = Color3.fromRGB(157,174,160),
  Mob = Color3.fromRGB(17,24,20),
  Mob_Btn = Color3.fromRGB(38,49,42),
  Mob_Text = Color3.fromRGB(126,177,133),
})

lib.Theme:Add("Volcano",{
  Window = Color3.fromRGB(34,25,24),
  Title_Bg = Color3.fromRGB(22,16,17),
  Bar_Line = Color3.fromRGB(235,91,45),
  Btn = Color3.fromRGB(49,35,33),
  Btn_Hover = Color3.fromRGB(68,44,39),
  Btn_Press = Color3.fromRGB(255,112,48),
  Checkbox = Color3.fromRGB(22,16,17),
  Checkbox_Fill = Color3.fromRGB(255,112,48),
  Slider_Track = Color3.fromRGB(49,35,33),
  Slider_Fill = Color3.fromRGB(255,112,48),
  Input = Color3.fromRGB(22,16,17),
  Dropdown_Item = Color3.fromRGB(49,35,33),
  Dropdown_Item_Hover = Color3.fromRGB(255,112,48),
  ScrollBar = Color3.fromRGB(255,112,48),
  Text = Color3.fromRGB(250,241,235),
  Dim = Color3.fromRGB(177,151,140),
  Mob = Color3.fromRGB(22,16,17),
  Mob_Btn = Color3.fromRGB(49,35,33),
  Mob_Text = Color3.fromRGB(255,112,48),
})

function lib.Theme:Set(name:string)
  local theme = themes.Presets[name]
  if not theme then return end
  themes.Current = name
  for inst,roles in tracked do
    for prop,role in roles do
      local value = theme[role]
      if value ~= nil then (inst::any)[prop] = value end
    end
  end
end

local function Props(inst:any,props:{[string]:any})
  local theme = Pal()
  local roles = tracked[inst]
  for k,v in props do
    if k == "C" or k == "S" or k == "Parent" then continue end
    if string.sub(k,-6) == "Color3" then
      local color = type(v) == "string" and theme[v]
      if color then
        roles = roles or {}
        roles[k] = v
        inst[k] = color
      else
        if roles then roles[k] = nil end
        inst[k] = v
      end
    else
      inst[k] = v
    end
  end
  if roles then tracked[inst] = roles end
  if props.C then
    local c = inst:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
    c.CornerRadius = UDim.new(0,props.C)
    c.Parent = inst
  end
  if props.S then
    local s = inst:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
    s.Scale = props.S
    s.Parent = inst
  end
  if props.Parent then inst.Parent = props.Parent end
end

local function New(class:string,props:{[string]:any}?,children:{Instance}?):any
  local inst:any = Instance.new(class)
  if props then Props(inst,props) end
  if children then
    for _,child in children do child.Parent = inst end
  end
  return inst
end
lib.New = New

function lib.Set(inst:any,props:{[string]:any})
  Props(inst,props)
  return inst
end

local active:{[any]:any} = {}
local function Cancel(inst:any)
  local t = active[inst]
  if t then
    active[inst] = nil
    t:Cancel()
  end
end
local function Twn(inst:any,goal:{[string]:any},dur:number,style:any?,dir:any?):any
  Cancel(inst)
  local tw = tweens:Create(inst,TweenInfo.new(dur,style or Enum.EasingStyle.Quad,dir or Enum.EasingDirection.Out),goal)
  active[inst] = tw
  tw.Completed:Once(function()
    if active[inst] == tw then active[inst] = nil end
  end)
  tw:Play()
  return tw
end

local function Hover(trigger:any,target:any,hoverRole:string?,normalRole:string?)
  local hover = hoverRole or "Btn_Hover"
  local normal = normalRole or "Btn"
  trigger.MouseEnter:Connect(function()
    Twn(target,{BackgroundColor3 = Pal()[hover]},.1)
  end)
  trigger.MouseLeave:Connect(function()
    Twn(target,{BackgroundColor3 = Pal()[normal]},.1)
  end)
end

local function ParseColor(...:any):Color3?
  local a,b,c = ...
  if typeof(a) == "Color3" then return a end
  local r:any,g:any,bl:any
  if type(a) == "number" then
    r,g,bl = a,b,c
  elseif type(a) == "string" then
    local s = (string.gsub(a,"%s",""))
    local hex = string.match(s,"^#?(%x%x%x%x%x%x)$") or string.match(s,"^0[xX](%x%x%x%x%x%x)$")
    if not hex then
      local x,y,z = string.match(s,"^#(%x)(%x)(%x)$")
      if x then hex = x..x..y..y..z..z end
    end
    if hex then
      return Color3.fromRGB(tonumber(string.sub(hex,1,2),16)::number,tonumber(string.sub(hex,3,4),16)::number,tonumber(string.sub(hex,5,6),16)::number)
    end
    local inner = string.match(s,"%((.-)%)") or s
    local nums:{number} = {}
    for n in string.gmatch(inner,"%d*%.?%d+") do
      table.insert(nums,tonumber(n)::number)
    end
    r,g,bl = nums[1],nums[2],nums[3]
  end
  if type(r) ~= "number" or type(g) ~= "number" or type(bl) ~= "number" then return nil end
  if math.max(r,g,bl) <= 1 then return Color3.new(r,g,bl) end
  return Color3.fromRGB(math.clamp(r,0,255),math.clamp(g,0,255),math.clamp(bl,0,255))
end

local function Handle(read:()->any):any
  local h:any = {}
  setmetatable(h,{
    __index = function(_,k) if k == "Value" then return read() end return nil end,
    __tostring = function() return tostring(read()) end,
    __concat = function(a:any,b:any) return tostring(a)..tostring(b) end,
  })
  function h:Get() return self end
  return h
end

local curscale = 1
local function Scale():number
  local cam = workspace.CurrentCamera
  curscale = math.max((cam and cam.ViewportSize.Y or 1080)/1080,.8)
  return curscale
end

local layout:{any} = {}
local nextx:number? = nil
local top = 1

local function Apply()
  local s = Scale()
  for _,w in layout do
    w.frame.Position = UDim2.new(.5,w.x*s,0,w.y*s)
    w.ui.Scale = s
  end
end

local conn:RBXScriptConnection? = nil
local function Hook()
  if conn then conn:Disconnect() end
  local cam = workspace.CurrentCamera
  conn = cam and cam:GetPropertyChangedSignal("ViewportSize"):Connect(Apply) or nil
end
Hook()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
  Hook()
  Apply()
end)

local function Resolve():Instance?
  if studio then
    local lplr = plrs.LocalPlayer
    return lplr and lplr:WaitForChild("PlayerGui",5)
  end
  local gethui:any = fenv.gethui
  if typeof(gethui) == "function" then
    local res,hui = pcall(gethui)
    if res and typeof(hui) == "Instance" then return hui end
  end
  local lplr = plrs.LocalPlayer
  return (lplr and lplr:FindFirstChild("PlayerGui")) or coregui
end

local keyconn:any = nil
local blur:any = nil
local bluron = false

local function Show(gui:any,state:boolean)
  local gui = env.__FraX
  for _,v in gui:GetChildren() do
    if v ~= env.__FraXMobile then
      if v:IsA("GuiObject") then
        v.Visible = state
      end
    end
  end
  if blur then
    blur:Destroy()
    blur = nil
  end
  if state and bluron then
    blur = New("BlurEffect",{Size = 10,Parent = lighting})
  end
end
env.__FraXShown = true
local function Mobile(parent:Instance)
  local frame = New("Frame",{
    Name = "FraX Controls",
    Size = UDim2.fromOffset(58,38),
    Position = UDim2.fromScale(0,.5),
    AnchorPoint = Vector2.new(0,.5),
    BackgroundColor3 = "Mob",
    BorderSizePixel = 0,
    --C = 2,
    Parent = parent
  })
  env.__FraXMobile = frame
  local switch = New("TextButton",{
    Size = UDim2.new(1,0,0,16),
    Position = UDim2.fromOffset(0,2),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = "Switch UI",
    Font = Enum.Font.GothamMedium,
    TextColor3 = "Text",
    TextScaled = true,
    Parent = frame
  })
  New("UITextSizeConstraint",{MaxTextSize = 11,Parent = switch})
  local lock = New("TextButton",{
    Size = UDim2.new(1,0,0,16),
    Position = UDim2.fromOffset(0,20),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = "Lock",
    Font = Enum.Font.GothamMedium,
    TextColor3 = "Text",
    TextScaled = true,
    Parent = frame
  })
  New("UITextSizeConstraint",{MaxTextSize = 11,Parent = lock})

  local locked,dragged,grabbing = false,false,false
  local function Grab(i:InputObject)
    local t = i.UserInputType
    if locked or grabbing or (t ~= mousebtn and t ~= touch) then return end
    grabbing = true
    dragged = false
    local p0,pos0 = i.Position,frame.Position
    local move:any,done:any
    move = uis.InputChanged:Connect(function(mv:InputObject)
      if mv.UserInputType == mousemove or mv.UserInputType == touch then
        local dx,dy = mv.Position.X-p0.X,mv.Position.Y-p0.Y
        if dragged or dx*dx+dy*dy > 36 then
          dragged = true
          frame.Position = UDim2.new(pos0.X.Scale,pos0.X.Offset+dx,pos0.Y.Scale,pos0.Y.Offset+dy)
        end
      end
    end)
    done = uis.InputEnded:Connect(function(e:InputObject)
      if e.UserInputType == t then
        move:Disconnect()
        done:Disconnect()
        grabbing = false
      end
    end)
  end
  frame.InputBegan:Connect(Grab)
  switch.InputBegan:Connect(Grab)
  lock.InputBegan:Connect(Grab)

  switch.Activated:Connect(function()
    if dragged then
      dragged = false
      return
    end
    env.__FraXShown = not env.__FraXShown
    Show(cur,env.__FraXShown)
  end)
  lock.Activated:Connect(function()
    if dragged then
      dragged = false
      return
    end
    locked = not locked
    lock.Text = locked and "Unlock" or "Lock"
  end)
end

local function GetGui():any
  local ui = env.__FraX
  if typeof(ui) ~= "Instance" or not ui.Parent then
    ui = New("ScreenGui",{
      Name = "FraX Framework",
      ResetOnSpawn = false,
      IgnoreGuiInset = true,
      ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
      DisplayOrder = 1e9,
      Parent = Resolve(),
    })
    env.__FraX = ui
    ui.Destroying:Once(function()
      if env.__FraX == ui then env.__FraX = nil end
      table.clear(layout)
      nextx = nil
      top = 1
      bluron = false
      if keyconn then
        keyconn:Disconnect()
        keyconn = nil
      end
      if blur then
        blur:Destroy()
        blur = nil
      end
      env.__FraXMobile = nil
    end)
  end
  if mobile then
    local m = env.__FraXMobile
    if typeof(m) ~= "Instance" or not m.Parent or m.Parent ~= ui then Mobile(ui) end
  end
  return ui
end

function lib:Destroy()
  local gui = env.__FraX
  if typeof(gui) == "Instance" then gui:Destroy() end
  env.__FraX = nil
end

local box:any = {}
box.__index = box

local function Host(self:any):Instance
  local h = self._host
  if not h then
    h = self._make()
    self._host = h
  end
  return h
end

local function Row(self:any,class:string?,rp:number?,bare:boolean?):any
  self._n += 1
  local props:{[string]:any} = {
    Size = UDim2.new(1,0,0,22),
    BorderSizePixel = 0,
    LayoutOrder = self._n,
  }
  if bare then
    props.BackgroundTransparency = 1
  else
    props.BackgroundColor3 = "Btn"
    props.C = 3
  end
  local is = class == "TextButton" or class == "TextLabel"
  if is then
    props.Text = ""
    props.Font = Enum.Font.GothamMedium
    props.TextSize = 13
    props.TextColor3 = "Text"
    props.TextXAlignment = Enum.TextXAlignment.Left
    props.TextTruncate = Enum.TextTruncate.AtEnd
    if class == "TextButton" then props.AutoButtonColor = false end
  end
  props.Parent = Host(self)
  local row = New(class or "Frame",props)
  if is then New("UIPadding",{PaddingLeft = UDim.new(0,5),PaddingRight = UDim.new(0,rp or 0),Parent = row}) end
  return row
end

function box:Label(text:string)
  local row = Row(self,"TextLabel",0,true)
  Props(row,{Text = text,TextColor3 = "Dim"})
  local h = Handle(function() return row.Text end)
  function h:Set(t:any) row.Text = tostring(t) return self end
  function h:Color(...:any)
    local c = ParseColor(...)
    if c then Props(row,{TextColor3 = c}) end
    return self
  end
  return h
end

function box:Button(text:string,cb:any)
  local row = Row(self,"TextButton")
  row.Text = text
  Hover(row,row)
  row.MouseButton1Down:Connect(function() Twn(row,{BackgroundColor3 = Pal().Btn_Press},.06) end)
  row.MouseButton1Up:Connect(function()
    Twn(row,{BackgroundColor3 = uis.MouseEnabled and Pal().Btn_Hover or Pal().Btn},.14)
  end)
  row.Activated:Connect(function()
    if cb then task.spawn(cb) end
  end)
  local h = Handle(function() return row.Text end)
  function h:Title(t:string) row.Text = t return self end
  function h:Action()
    if cb then task.spawn(cb) end
    return self
  end
  return h
end

function box:Checkbox(text:string,cb:any,opts:any)
  local row = Row(self,"TextButton",22)
  row.Text = text
  Hover(row,row)
  local mark = New("Frame",{
    Size = UDim2.fromOffset(14,14),
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.new(1,11,.5,0),
    BackgroundColor3 = "Checkbox",
    BorderSizePixel = 0,
    C = 3,
    Parent = row,
  })
  local dot = New("Frame",{
    Size = UDim2.fromOffset(0,0),
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.fromScale(.5,.5),
    BackgroundColor3 = "Checkbox_Fill",
    BorderSizePixel = 0,
    C = 2,
    Parent = mark,
  })
  local state = false
  local function Set(v:boolean,silent:boolean?,instant:boolean?)
    state = v
    local size = v and UDim2.fromOffset(8,8) or UDim2.fromOffset(0,0)
    if instant then
      Cancel(dot)
      dot.Size = size
    else
      Twn(dot,{Size = size},.14,v and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
    end
    if not silent and cb then task.spawn(cb,v) end
  end
  Set(type(opts) == "table" and opts.Default == true,true,true)
  row.Activated:Connect(function() Set(not state) end)
  local h = Handle(function() return state end)
  function h:Set(v:any) Set(v == true,true) return self end
  function h:Title(t:string) row.Text = t return self end
  return h
end

function box:Slider(text:string,cb:any,opts:any)
  local opts:any = type(opts) == "table" and opts or {}
  local min:number,max:number,step:number = opts.Min or 0,opts.Max or 100,opts.Decimals or 1
  local title = text

  local row = Row(self,nil,0,true)
  local bar = New("CanvasGroup",{Name = "Bar",Size = UDim2.fromScale(1,1),BackgroundColor3 = "Slider_Track",BorderSizePixel = 0,C = 3,Parent = row})
  local fill = New("Frame",{Name = "Fill",Size = UDim2.fromScale(0,1),BackgroundColor3 = "Slider_Fill",BorderSizePixel = 0,Parent = bar})
  local lab = New("TextLabel",{
    Name = "Label",
    Size = UDim2.fromScale(1,1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Center,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = row,
  })

  local function Snap(v:number):number
    v = math.clamp(v,min,max)
    if step > 0 then
      local s = min+math.floor((v-min)/step+.5)*step
      if s > max or math.abs(max-v) <= math.abs(s-v) then s = max end
      v = s
    end
    return math.round(v*1e4)/1e4
  end
  local value = Snap(opts.Default or min)
  local function Ratio(v:number):number return (v-min)/math.max(max-min,1e-9) end
  local function Label() lab.Text = title..": "..tostring(value) end
  local function Place(ratio:number,dur:number,style:any?)
    Twn(fill,{Size = UDim2.fromScale(ratio,1)},dur,style)
  end
  local function Draw()
    Cancel(fill)
    fill.Size = UDim2.fromScale(Ratio(value),1)
    Label()
  end
  Draw()

  local function Move(x:number)
    local a = math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1)
    local v = Snap(min+(max-min)*a)
    local changed = v ~= value
    value = v
    Label()
    local stop = Ratio(v)
    Place(stop+(a-stop)*.3,.07)
    if changed and cb then task.spawn(cb,v) end
  end

  row.InputBegan:Connect(function(i:InputObject)
    local t = i.UserInputType
    if t ~= mousebtn and t ~= touch then return end
    local sf:any = row:FindFirstAncestorOfClass("ScrollingFrame")
    if sf then sf.ScrollingEnabled = false end
    Move(i.Position.X)
    local move:any,done:any
    move = uis.InputChanged:Connect(function(m:InputObject)
      if m == i or m.UserInputType == mousemove or m.UserInputType == touch then Move(m.Position.X) end
    end)
    done = uis.InputEnded:Connect(function(e:InputObject)
      if e.UserInputType ~= t then return end
      move:Disconnect()
      done:Disconnect()
      if sf then sf.ScrollingEnabled = true end
      Place(Ratio(value),.24,Enum.EasingStyle.Back)
    end)
  end)

  local h = Handle(function() return value end)
  function h:Set(v:number)
    value = Snap(v)
    Label()
    Place(Ratio(value),.16)
    return self
  end
  function h:Min(n:number) min = n value = Snap(value) Draw() return self end
  function h:Max(n:number) max = n value = Snap(value) Draw() return self end
  function h:Decimals(n:number) step = n value = Snap(value) Draw() return self end
  function h:Title(t:string) title = t Label() return self end
  return h
end

function box:Dropdown(text:string,opts:any,cb:any)
  local items:{any} = {}
  local src:any = type(opts) == "table" and (opts.Column or opts) or {}
  for _,opt in src do table.insert(items,opt) end

  local title,sel:any = text,nil
  local row = Row(self)
  row.AutomaticSize = Enum.AutomaticSize.Y
  New("UIListLayout",{SortOrder = Enum.SortOrder.LayoutOrder,Padding = UDim.new(0,0),Parent = row})
  local head = New("TextButton",{
    Size = UDim2.new(1,0,0,22),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = text,
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    LayoutOrder = 1,
    Parent = row,
  })
  New("UIPadding",{PaddingLeft = UDim.new(0,5),PaddingRight = UDim.new(0,18),Parent = head})
  Hover(head,row,"Dropdown_Item_Hover","Dropdown_Item")
  local arrow = New("ImageLabel",{
    Size = UDim2.fromOffset(12,12),
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.new(1,9,.5,0),
    BackgroundTransparency = 1,
    Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=80941587669802",
    Rotation = 0,
    Parent = head,
  })
  local list = New("Frame",{Size = UDim2.new(1,0,0,0),AutomaticSize = Enum.AutomaticSize.Y,BackgroundTransparency = 1,BorderSizePixel = 0,Visible = false,LayoutOrder = 2,Parent = row})
  New("UIListLayout",{SortOrder = Enum.SortOrder.LayoutOrder,Padding = UDim.new(0,1),Parent = list})
  New("UIPadding",{PaddingLeft = UDim.new(0,3),PaddingRight = UDim.new(0,3),PaddingBottom = UDim.new(0,3),Parent = list})

  local btns:{[any]:any} = {}
  local built,order = false,0
  local function Draw()
    head.Text = sel ~= nil and (title..": "..tostring(sel)) or title
  end
  local function Select(v:any,silent:boolean?)
    sel = v
    Draw()
    if not silent and cb then task.spawn(cb,v) end
  end
  local function Open(state:boolean)
    list.Visible = state
    Twn(arrow,{Rotation = state and 180 or 0},.15)
  end
  local function Make(opt:any)
    if btns[opt] then return end
    order += 1
    local b = New("TextButton",{
      Size = UDim2.new(1,0,0,20),
      BackgroundColor3 = "Dropdown_Item",
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      AutoButtonColor = false,
      Text = tostring(opt),
      Font = Enum.Font.GothamMedium,
      TextSize = 13,
      TextColor3 = "Dim",
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      LayoutOrder = order,
      C = 3,
      Parent = list,
    })
    New("UIPadding",{PaddingLeft = UDim.new(0,6),Parent = b})
    b.MouseEnter:Connect(function() Twn(b,{BackgroundColor3 = Pal().Dropdown_Item_Hover,BackgroundTransparency = 0,TextColor3 = Pal().Text},.1) end)
    b.MouseLeave:Connect(function() Twn(b,{BackgroundTransparency = 1,TextColor3 = Pal().Dim},.1) end)
    b.Activated:Connect(function()
      Select(opt)
      Open(false)
    end)
    btns[opt] = b
  end
  head.Activated:Connect(function()
    if not built then
      built = true
      for _,opt in items do Make(opt) end
    end
    Open(not list.Visible)
  end)

  local function Each(args:{any},fn:(any)->())
    for _,a in args do
      if type(a) == "table" then
        for _,x in a do fn(x) end
      else
        fn(a)
      end
    end
  end

  local h = Handle(function() return sel == nil and "" or sel end)
  function h:Add(...:any)
    Each({...},function(opt:any)
      if table.find(items,opt) then return end
      table.insert(items,opt)
      if built then Make(opt) end
    end)
    return self
  end
  function h:Remove(...:any)
    Each({...},function(opt:any)
      local i = table.find(items,opt)
      if not i then return end
      table.remove(items,i)
      local b = btns[opt]
      if b then
        Cancel(b)
        b:Destroy()
        btns[opt] = nil
      end
      if sel == opt then
        sel = nil
        Draw()
      end
    end)
    return self
  end
  function h:Fetch() return table.clone(items) end
  function h:Set(opt:any) Select(opt,true) return self end
  function h:Title(t:string) title = t Draw() return self end
  return h
end

function box:Input(text:string,cb:any)
  local row = Row(self)
  local lab = New("TextLabel",{
    Size = UDim2.new(.4,-5,1,0),
    Position = UDim2.fromOffset(5,0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Text = text,
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = row,
  })
  local box = New("TextBox",{
    Size = UDim2.new(.6,-5,1,-6),
    Position = UDim2.new(.4,1,0,3),
    BackgroundColor3 = "Input",
    BorderSizePixel = 0,
    PlaceholderText = "",
    PlaceholderColor3 = "Dim",
    Text = "",
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ClipsDescendants = true,
    C = 3,
    Parent = row,
  })
  New("UIPadding",{PaddingLeft = UDim.new(0,4),PaddingRight = UDim.new(0,4),Parent = box})
  box.FocusLost:Connect(function()
    if cb then task.spawn(cb,box.Text) end
  end)
  local h = Handle(function() return box.Text end)
  function h:Title(t:string) lab.Text = t return self end
  function h:Text(t:string) box.Text = t return self end
  function h:Placeholder(t:string) box.PlaceholderText = t return self end
  return h
end

function box:Folder(title:string,open:boolean?)
  self._n += 1
  local is = open == true

  local f = New("Frame",{Size = UDim2.new(1,0,0,0),AutomaticSize = Enum.AutomaticSize.Y,BackgroundTransparency = 1,BorderSizePixel = 0,LayoutOrder = self._n,Parent = Host(self)})
  New("UIListLayout",{SortOrder = Enum.SortOrder.LayoutOrder,Padding = UDim.new(0,0),Parent = f})

  local head = New("TextButton",{
    Size = UDim2.new(1,0,0,22),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = title,
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    LayoutOrder = 1,
    Parent = f,
  })
  New("UIPadding",{PaddingLeft = UDim.new(0,5),PaddingRight = UDim.new(0,18),Parent = head})
  local arrow = New("ImageLabel",{
    Size = UDim2.fromOffset(12,12),
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.new(1,9,.5,0),
    BackgroundTransparency = 1,
    Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=80941587669802",
    Rotation = is and 180 or 0,
    Parent = head,
  })

  local inner = New("Frame",{Size = UDim2.new(1,0,0,0),AutomaticSize = Enum.AutomaticSize.Y,BackgroundTransparency = 1,BorderSizePixel = 0,Visible = is,LayoutOrder = 2,Parent = f})
  New("UIListLayout",{SortOrder = Enum.SortOrder.LayoutOrder,Padding = UDim.new(0,3),Parent = inner})

  local folder:any = setmetatable({_n = 0,_host = inner},box)
  function folder:Action(state:boolean?)
    if state == nil then is = not is else is = state == true end
    inner.Visible = is
    Twn(arrow,{Rotation = is and 180 or 0},.15)
    return self
  end
  head.Activated:Connect(function() folder:Action() end)
  return folder
end

function lib:Window(title:string,options:{[string]:any}?)
  local opts:any = options or {}
  local size:Vector2 = opts.Size or Vector2.new(120,125)
  local scale = Scale()

  local x:number = (nextx and (nextx+25) or (-size.X/2+lib.Origin))+(opts.X or 0)
  local y:number = opts.Y or 5
  nextx = x+size.X

  local gui = GetGui()
  top += 1
  local main = New("Frame",{
    Name = "Holder",
    Size = UDim2.fromOffset(size.X,32),
    Position = UDim2.new(.5,x*scale,0,y*scale),
    BackgroundColor3 = "Window",
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = top,
    C = 3,
    Parent = gui,
  })
  local ui = New("UIScale",{Scale = scale,Parent = main})

  local header = New("Frame",{
    Name = "Header",
    Size = UDim2.new(1,0,0,18),
    BackgroundColor3 = "Title_Bg",
    BorderSizePixel = 0,
    C = 3,
    Parent = main,
  })
  New("Frame",{
    Name = "Flat",
    Size = UDim2.new(1,0,0,1),
    Position = UDim2.new(0,0,1,-1),
    BackgroundColor3 = "Title_Bg",
    BorderSizePixel = 0,
    Parent = header,
  })
  New("Frame",{
    Name = "Accent",
    Size = UDim2.new(1,0,0,1),
    BackgroundColor3 = "Bar_Line",
    BorderSizePixel = 0,
    Parent = header,
  })
  New("TextLabel",{
    Name = "Title",
    Size = UDim2.new(1,-22,1,0),
    Position = UDim2.fromOffset(5,0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Text = title,
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = header,
  })

  local toggle = New("ImageButton",{
    Name = "Minimize",
    Size = UDim2.fromOffset(18,18),
    Position = UDim2.new(1,-18,0,0),
    BackgroundTransparency = 1,
    AutoButtonColor = false,
    Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=80941587669802",
    Rotation = 180,
    Parent = header,
  })

  local has,minimized = false,false
  local function Resize(instant:boolean?):any
    local goal = UDim2.fromOffset(size.X,minimized and 18 or (has and size.Y or 32))
    if instant then
      Cancel(main)
      main.Size = goal
      return nil
    end
    return Twn(main,{Size = goal},.16)
  end

  local win:any = setmetatable({_n = 0,Frame = main},box)
  win._make = function()
    local body = New("ScrollingFrame",{
      Name = "Body",
      Size = UDim2.new(1,0,1,-18),
      Position = UDim2.fromOffset(0,18),
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      ScrollBarThickness = 2,
      ScrollBarImageColor3 = "ScrollBar",
      VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
      ScrollingDirection = Enum.ScrollingDirection.Y,
      ElasticBehavior = Enum.ElasticBehavior.Never,
      AutomaticCanvasSize = Enum.AutomaticSize.Y,
      CanvasSize = UDim2.new(),
      Visible = not minimized,
      Parent = main,
    })
    New("UIListLayout",{SortOrder = Enum.SortOrder.LayoutOrder,Padding = UDim.new(0,3),Parent = body})
    New("UIPadding",{PaddingLeft = UDim.new(0,3),PaddingRight = UDim.new(0,3),PaddingTop = UDim.new(0,3),PaddingBottom = UDim.new(0,3),Parent = body})
    has = true
    Resize(true)
    return body
  end

  function win:Minimize(state:boolean?):boolean
    if state == nil then state = not minimized end
    minimized = state == true
    Twn(toggle,{Rotation = minimized and 0 or 180},.15)
    local body:any = self._host
    if body and not minimized then body.Visible = true end
    local tw = Resize()
    if minimized and body then
      tw.Completed:Once(function()
        if minimized then body.Visible = false end
      end)
    end
    return minimized
  end
  function win:Destroy() main:Destroy() end

  toggle.Activated:Connect(function() win:Minimize() end)

  local entry = {frame = main,ui = ui,x = x,y = y}
  table.insert(layout,entry)
  main.Destroying:Once(function()
    local i = table.find(layout,entry)
    if i then table.remove(layout,i) end
    Cancel(main)
  end)

  if opts.Lock == false then
    header.InputBegan:Connect(function(i:InputObject)
      local t = i.UserInputType
      if t ~= mousebtn and t ~= touch then return end
      top += 1
      main.ZIndex = top
      local p0,x0,y0 = i.Position,entry.x,entry.y
      local move:any,done:any
      move = uis.InputChanged:Connect(function(m:InputObject)
        if m.UserInputType == mousemove or m.UserInputType == touch then
          entry.x = x0+(m.Position.X-p0.X)/curscale
          entry.y = math.max(y0+(m.Position.Y-p0.Y)/curscale,0)
          main.Position = UDim2.new(.5,entry.x*curscale,0,entry.y*curscale)
        end
      end)
      done = uis.InputEnded:Connect(function(e:InputObject)
        if e.UserInputType == t then
          move:Disconnect()
          done:Disconnect()
        end
      end)
    end)
  end

  if opts.Keybind then
    if keyconn then keyconn:Disconnect() end
    bluron = true
    Show(gui,gui.Enabled)
    keyconn = uis.InputBegan:Connect(function(i:InputObject,gp:boolean)
      if gp or i.KeyCode ~= opts.Keybind then return end
      local cur = env.__FraX
      if typeof(cur) == "Instance" then Show(cur,not cur.Enabled) end
    end)
  end

  return win
end

return lib
