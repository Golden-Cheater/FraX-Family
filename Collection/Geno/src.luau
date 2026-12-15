local fenv:any = getfenv(0)
local ref:any = fenv.cloneref or function(i:any) return i end
local plrs = ref(game:GetService("Players"))
local uis = ref(game:GetService("UserInputService"))
local tweens = ref(game:GetService("TweenService"))
local lighting = ref(game:GetService("Lighting"))
local guis = ref(game:GetService("GuiService"))
local studio = ref(game:GetService("RunService")):IsStudio()
local coregui = ref(game:GetService("CoreGui"))
local workspace = ref(game:GetService("Workspace"))

local env:any = fenv.getgenv and fenv.getgenv() or _G

local mousebtn,touch,mousemove = Enum.UserInputType.MouseButton1,Enum.UserInputType.Touch,Enum.UserInputType.MouseMovement
local mobile = uis.TouchEnabled and not uis.KeyboardEnabled
local black,white = Color3.new(0,0,0),Color3.new(1,1,1)

local lib:any = {}
lib.Origin = -60

local magma = {
  Window = Color3.fromRGB(48,29,24),
  Title_Bg = Color3.fromRGB(34,20,17),
  Bar_Line = Color3.fromRGB(255,106,36),
  Btn = Color3.fromRGB(66,40,32),
  Btn_Hover = Color3.fromRGB(90,52,38),
  Btn_Press = Color3.fromRGB(255,142,48),
  Checkbox = Color3.fromRGB(34,20,17),
  Checkbox_Fill = Color3.fromRGB(255,106,36),
  Slider_Track = Color3.fromRGB(66,40,32),
  Slider_Fill = Color3.fromRGB(255,106,36),
  Input = Color3.fromRGB(34,20,17),
  Dropdown_Item = Color3.fromRGB(66,40,32),
  Dropdown_Item_Hover = Color3.fromRGB(255,106,36),
  ScrollBar = Color3.fromRGB(255,106,36),
  Text = Color3.fromRGB(255,243,232),
  Dim = Color3.fromRGB(196,160,140),
  Mob = Color3.fromRGB(34,20,17),
  Mob_Btn = Color3.fromRGB(66,40,32),
  Mob_Text = Color3.fromRGB(255,106,36),
}

local themes:any = {
  Current = "Magma",
  Presets = {
    Magma = magma,
  },
}
local tracked:{[any]:{[string]:string}} = {}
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
  Window = Color3.fromRGB(22,14,15),
  Title_Bg = Color3.fromRGB(13,8,9),
  Bar_Line = Color3.fromRGB(214,38,46),
  Btn = Color3.fromRGB(35,22,23),
  Btn_Hover = Color3.fromRGB(52,30,32),
  Btn_Press = Color3.fromRGB(214,38,46),
  Checkbox = Color3.fromRGB(13,8,9),
  Checkbox_Fill = Color3.fromRGB(214,38,46),
  Slider_Track = Color3.fromRGB(35,22,23),
  Slider_Fill = Color3.fromRGB(214,38,46),
  Input = Color3.fromRGB(13,8,9),
  Dropdown_Item = Color3.fromRGB(35,22,23),
  Dropdown_Item_Hover = Color3.fromRGB(214,38,46),
  ScrollBar = Color3.fromRGB(214,38,46),
  Text = Color3.fromRGB(246,236,236),
  Dim = Color3.fromRGB(166,142,144),
  Mob = Color3.fromRGB(13,8,9),
  Mob_Btn = Color3.fromRGB(35,22,23),
  Mob_Text = Color3.fromRGB(214,38,46),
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

local function Pos(i:InputObject):Vector2
  return i.UserInputType == touch and Vector2.new(i.Position.X,i.Position.Y) or uis:GetMouseLocation()
end

local function Drag(obj:any,fn:(InputObject)->(),fin:(()->())?)
  obj.InputBegan:Connect(function(i:InputObject)
    local t = i.UserInputType
    if t ~= mousebtn and t ~= touch then return end
    local sf:any = obj:FindFirstAncestorOfClass("ScrollingFrame")
    if sf then sf.ScrollingEnabled = false end
    fn(i)
    local move:any,done:any
    move = uis.InputChanged:Connect(function(m:InputObject)
      if t == touch then
        if m == i then fn(m) end
      elseif m.UserInputType == mousemove then
        fn(m)
      end
    end)
    done = uis.InputEnded:Connect(function(e:InputObject)
      if t == touch then
        if e ~= i then return end
      elseif e.UserInputType ~= t then
        return
      end
      move:Disconnect()
      done:Disconnect()
      if sf then sf.ScrollingEnabled = true end
      if fin then fin() end
    end)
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

local function Handle(read:()->any,str:(()->string)?):any
  local h:any = {}
  setmetatable(h,{
    __index = function(_,k) if k == "Value" then return read() end return nil end,
    __tostring = function() return str and str() or tostring(read()) end,
    __concat = function(a:any,b:any) return tostring(a)..tostring(b) end,
  })
  function h:Get() return self end
  return h
end

local curscale = 1
local vx = 1008
local function Scale():number
  local cam = workspace.CurrentCamera
  local v = cam and cam.ViewportSize or Vector2.new(1920,1080)
  vx = math.max(v.X,1)
  curscale = math.max(math.min(v.X/1008,v.Y/450),.8)
  return curscale
end

local layout:{any} = {}
local nextx:number? = nil
local top = 1
local mscale:any = nil

local function Pin(e:any)
  e.frame.Position = UDim2.new(.5+e.x/1008,0,0,e.y*curscale)
end

local function Apply()
  local s = Scale()
  for _,w in layout do
    Pin(w)
    w.ui.Scale = s
  end
  if mscale then mscale.Scale = s/.8 end
end

local function Mount(frame:any,ui:any,x:number,y:number):any
  local e = {frame = frame,ui = ui,x = x,y = y}
  table.insert(layout,e)
  frame.Destroying:Once(function()
    local i = table.find(layout,e)
    if i then table.remove(layout,i) end
    Cancel(frame)
  end)
  Pin(e)
  return e
end

local function Float(header:any,e:any)
  header.InputBegan:Connect(function(i:InputObject)
    local t = i.UserInputType
    if t ~= mousebtn and t ~= touch then return end
    top += 1
    e.frame.ZIndex = top
    local p0,x0,y0 = i.Position,e.x,e.y
    local move:any,done:any
    move = uis.InputChanged:Connect(function(m:InputObject)
      if m.UserInputType == mousemove or m.UserInputType == touch then
        e.x = x0+(m.Position.X-p0.X)*1008/vx
        e.y = math.max(y0+(m.Position.Y-p0.Y)/curscale,0)
        Pin(e)
      end
    end)
    done = uis.InputEnded:Connect(function(en:InputObject)
      if en.UserInputType == t then
        move:Disconnect()
        done:Disconnect()
      end
    end)
  end)
end

local conn:RBXScriptConnection? = nil
local camconn:RBXScriptConnection? = nil
local function Hook()
  if conn then conn:Disconnect() end
  local cam = workspace.CurrentCamera
  conn = cam and cam:GetPropertyChangedSignal("ViewportSize"):Connect(Apply) or nil
end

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
local key:any = nil
local blur:any = nil
local bluron = true

local function Blur(state:boolean)
  if state and not blur then
    blur = New("BlurEffect",{
      Size = 8,
      Parent = lighting
    })
  end
  if blur then
    blur.Enabled = state
  end
end

local function Update()
  Blur(bluron and env.__FraXShown ~= false)
end

local function Show(state:boolean)
  env.__FraXShown = state
  local gui = env.__FraX
  if typeof(gui) ~= "Instance" then return end
  local mob = env.__FraXMobile
  for _,v in gui:GetChildren() do
    if v ~= mob and v:IsA("GuiObject") then
      v.Visible = state and not v:GetAttribute("Closed")
    end
  end
  Update()
end

local blacklisted = {
  Enum.KeyCode.Unknown,
  Enum.KeyCode.W,
  Enum.KeyCode.A,
  Enum.KeyCode.S,
  Enum.KeyCode.D,
  Enum.KeyCode.Slash,
  Enum.KeyCode.Tab,
  Enum.KeyCode.Escape
}

local keys = {
  Enum.KeyCode.Zero,
  Enum.KeyCode.One,
  Enum.KeyCode.Two,
  Enum.KeyCode.Three,
  Enum.KeyCode.Four,
  Enum.KeyCode.Five,
  Enum.KeyCode.Six,
  Enum.KeyCode.Seven,
  Enum.KeyCode.Eight,
  Enum.KeyCode.Nine
}

local knames:{[any]:string} = {
  [Enum.KeyCode.LeftControl] = "LCTRL",
  [Enum.KeyCode.RightControl] = "RCTRL",
  [Enum.KeyCode.LeftShift] = "LSHIFT",
  [Enum.KeyCode.RightShift] = "RSHIFT",
  [Enum.KeyCode.LeftAlt] = "LALT",
  [Enum.KeyCode.RightAlt] = "RALT",
  [Enum.KeyCode.Backspace] = "BKSP",
  [Enum.KeyCode.Return] = "ENTER",
  [Enum.KeyCode.CapsLock] = "CAPS",
  [Enum.KeyCode.Delete] = "DEL",
  [Enum.KeyCode.Insert] = "INS",
  [Enum.KeyCode.PageUp] = "PGUP",
  [Enum.KeyCode.PageDown] = "PGDN",
  [Enum.UserInputType.MouseButton1] = "MB1",
  [Enum.UserInputType.MouseButton2] = "MB2",
  [Enum.UserInputType.MouseButton3] = "MB3",
}

local blocked:{[any]:boolean} = {}
for _,k in blacklisted do blocked[k] = true end

local lookup:{[string]:any}? = nil
local function KeyName(k:any):string
  local n = knames[k]
  if n then return n end
  local d = table.find(keys,k)
  if d then return tostring(d-1) end
  return string.upper(k.Name)
end
local function KeyFrom(s:string):any
  if not lookup then
    local l:{[string]:any} = {}
    for _,k in Enum.KeyCode:GetEnumItems() do l[string.upper(k.Name)] = k end
    l.MOUSEBUTTON1 = mousebtn
    l.MOUSEBUTTON2 = Enum.UserInputType.MouseButton2
    l.MOUSEBUTTON3 = Enum.UserInputType.MouseButton3
    for k,n in knames do l[n] = k end
    for i,k in keys do l[tostring(i-1)] = k end
    lookup = l
  end
  return (lookup::any)[string.upper(s)]
end
local function KeyOf(i:InputObject):any
  if i.KeyCode ~= Enum.KeyCode.Unknown then return i.KeyCode end
  local t = i.UserInputType
  if t == mousebtn or t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseButton3 then return t end
  return nil
end

local binds:{any} = {}
local capture:any = nil

local function Mobile(parent:Instance)
  local frame = New("Frame",{
    Name = "FraX Controls",
    Size = UDim2.fromOffset(58,38),
    Position = UDim2.fromScale(0,.5),
    AnchorPoint = Vector2.new(0,.5),
    BackgroundColor3 = "Mob",
    BorderSizePixel = 0,
    Parent = parent
  })
  mscale = New("UIScale",{Scale = Scale()/.8,Parent = frame})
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
    Show(not env.__FraXShown)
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
    env.__FraXShown = true
    Hook()
    camconn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
      Hook()
      Apply()
    end)
    keyconn = uis.InputBegan:Connect(function(i:InputObject,gp:boolean)
      local k = KeyOf(i)
      if capture then
        if k then capture(k) end
        return
      end
      if gp or not k then return end
      if k == key then Show(not env.__FraXShown) end
      for _,b in binds do
        if b.key == k and b.fn then task.spawn(b.fn,k) end
      end
    end)
    Update()
    ui.Destroying:Once(function()
      if env.__FraX == ui then env.__FraX = nil end
      table.clear(layout)
      table.clear(tracked)
      table.clear(binds)
      capture = nil
      nextx = nil
      top = 1
      mscale = nil
      if keyconn then
        keyconn:Disconnect()
        keyconn = nil
      end
      if conn then
        conn:Disconnect()
        conn = nil
      end
      if camconn then
        camconn:Disconnect()
        camconn = nil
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
    props.TextSize = 12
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

function box:Bind(text:string,cb:any)
  local row = Row(self,"TextButton",42)
  row.Text = text
  Hover(row,row)
  row.MouseButton1Down:Connect(function() Twn(row,{BackgroundColor3 = Pal().Btn_Press},.06) end)
  row.MouseButton1Up:Connect(function()
    Twn(row,{BackgroundColor3 = uis.MouseEnabled and Pal().Btn_Hover or Pal().Btn},.14)
  end)
  local entry = {key = nil,fn = cb}
  table.insert(binds,entry)
  local tag = New("TextButton",{
    Size = UDim2.fromOffset(40,22),
    AnchorPoint = Vector2.new(1,.5),
    Position = UDim2.new(1,40,.5,0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = "...",
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = "Dim",
    TextXAlignment = Enum.TextXAlignment.Right,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = row,
  })
  local function Draw(listening:boolean?)
    local k = entry.key
    tag.Text = listening and "?" or (k and KeyName(k) or "...")
    Props(tag,{TextColor3 = (listening or k) and "Bar_Line" or "Dim"})
  end
  tag.Activated:Connect(function()
    if capture then capture(nil) end
    Draw(true)
    local function me(k:any)
      if k ~= nil and k ~= Enum.KeyCode.Escape and blocked[k] then return end
      capture = nil
      if k ~= nil and k ~= Enum.KeyCode.Escape then entry.key = k end
      Draw()
    end
    capture = me
  end)
  row.Activated:Connect(function()
    if cb then task.spawn(cb,entry.key) end
  end)
  local h = Handle(function() return entry.key end,function() return entry.key and KeyName(entry.key) or "" end)
  function h:Get() return entry.key end
  function h:Key(k:any)
    if type(k) == "string" then k = KeyFrom(k) end
    if k == nil or not blocked[k] then
      entry.key = k
      Draw()
    end
    return self
  end
  function h:Title(t:string) row.Text = t return self end
  function h:Action()
    if cb then task.spawn(cb,entry.key) end
    return self
  end
  Draw()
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
    TextSize = 12,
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
    if changed then Label() end
    local stop = Ratio(v)
    Place(stop+(a-stop)*.3,.07)
    if changed and cb then task.spawn(cb,v) end
  end

  Drag(row,function(i:InputObject) Move(i.Position.X) end,function()
    Place(Ratio(value),.24,Enum.EasingStyle.Back)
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
  local o:any = type(opts) == "table" and opts or {}
  local col:any = o.Column
  local items:{any} = {}
  for k,opt in (col or o) do
    if col or type(k) == "number" then table.insert(items,opt) end
  end
  local lim:any = o.Limit
  local multi = lim == false or (type(lim) == "number" and lim >= 2)
  local cap:number = type(lim) == "number" and math.floor(lim) or math.huge
  local find = o.Searchable == true

  local title = text
  local picks:{any} = {}
  local over:any = nil
  local query = ""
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
    TextSize = 12,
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
  local function Names():string
    local out = table.create(#picks)
    for i,v in picks do out[i] = tostring(v) end
    return table.concat(out,", ")
  end
  local function Draw()
    head.Text = #picks > 0 and title..": "..Names() or title
  end
  local function Open(state:boolean)
    list.Visible = state
    Twn(arrow,{Rotation = state and 180 or 0},.15)
  end
  local function Fit(opt:any,b:any)
    b.Visible = query == "" or string.find(string.lower(tostring(opt)),query,1,true) ~= nil
  end
  local function Look(opt:any)
    local b = btns[opt]
    if not b then return end
    local hot = over == opt
    local role = hot and "Text" or (table.find(picks,opt) and "Dropdown_Item_Hover" or "Dim")
    local r = tracked[b]
    if r then r.TextColor3 = role end
    Twn(b,{BackgroundTransparency = hot and 0 or 1,TextColor3 = Pal()[role]},.1)
  end
  local function Pick(opt:any)
    local at = table.find(picks,opt)
    if multi then
      if at then
        table.remove(picks,at)
      else
        local old = #picks >= cap and table.remove(picks,1) or nil
        table.insert(picks,opt)
        if old ~= nil then Look(old) end
      end
      Draw()
      Look(opt)
      if cb then task.spawn(cb,table.clone(picks),opt,at == nil) end
    else
      local old = picks[1]
      over = nil
      picks[1] = opt
      Draw()
      Look(opt)
      if old ~= nil and old ~= opt then Look(old) end
      Open(false)
      if cb then task.spawn(cb,opt) end
    end
  end
  local function Make(opt:any)
    if btns[opt] then return end
    order += 1
    local b = New("TextButton",{
      Size = UDim2.new(1,0,0,20),
      BackgroundColor3 = "Dropdown_Item_Hover",
      BackgroundTransparency = 1,
      BorderSizePixel = 0,
      AutoButtonColor = false,
      Text = tostring(opt),
      Font = Enum.Font.GothamMedium,
      TextSize = 12,
      TextColor3 = table.find(picks,opt) and "Dropdown_Item_Hover" or "Dim",
      TextXAlignment = Enum.TextXAlignment.Left,
      TextTruncate = Enum.TextTruncate.AtEnd,
      LayoutOrder = order,
      C = 3,
      Parent = list,
    })
    New("UIPadding",{PaddingLeft = UDim.new(0,6),Parent = b})
    b.MouseEnter:Connect(function()
      over = opt
      Look(opt)
    end)
    b.MouseLeave:Connect(function()
      if over == opt then over = nil end
      Look(opt)
    end)
    b.Activated:Connect(function() Pick(opt) end)
    btns[opt] = b
    if query ~= "" then Fit(opt,b) end
  end
  head.Activated:Connect(function()
    if not built then
      built = true
      if find then
        local sb = New("TextBox",{
          Size = UDim2.new(1,0,0,20),
          BackgroundColor3 = "Input",
          BorderSizePixel = 0,
          PlaceholderText = "Search...",
          PlaceholderColor3 = "Dim",
          Text = "",
          Font = Enum.Font.GothamMedium,
          TextSize = 12,
          TextColor3 = "Text",
          TextXAlignment = Enum.TextXAlignment.Left,
          ClearTextOnFocus = false,
          ClipsDescendants = true,
          LayoutOrder = 0,
          C = 3,
          Parent = list,
        })
        New("UIPadding",{PaddingLeft = UDim.new(0,6),PaddingRight = UDim.new(0,6),Parent = sb})
        sb:GetPropertyChangedSignal("Text"):Connect(function()
          query = string.lower(sb.Text)
          for opt,b in btns do Fit(opt,b) end
        end)
      end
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

  local h = Handle(function()
    if multi then return table.clone(picks) end
    return picks[1] == nil and "" or picks[1]
  end,Names)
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
        tracked[b] = nil
        b:Destroy()
        btns[opt] = nil
      end
      if over == opt then over = nil end
      local at = table.find(picks,opt)
      if at then
        table.remove(picks,at)
        Draw()
      end
    end)
    return self
  end
  function h:Fetch() return table.clone(items) end
  function h:Set(...:any)
    local old = table.clone(picks)
    table.clear(picks)
    local a = ...
    if multi then
      for _,opt in (type(a) == "table" and a or {...}) do
        if #picks >= cap then break end
        if not table.find(picks,opt) then table.insert(picks,opt) end
      end
    elseif a ~= nil then
      picks[1] = a
    end
    for _,opt in old do Look(opt) end
    for _,opt in picks do Look(opt) end
    Draw()
    return self
  end
  function h:Title(t:string) title = t Draw() return self end
  return h
end

local huebar = ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),
  ColorSequenceKeypoint.new(1/6,Color3.fromRGB(255,255,0)),
  ColorSequenceKeypoint.new(2/6,Color3.fromRGB(0,255,0)),
  ColorSequenceKeypoint.new(3/6,Color3.fromRGB(0,255,255)),
  ColorSequenceKeypoint.new(4/6,Color3.fromRGB(0,0,255)),
  ColorSequenceKeypoint.new(5/6,Color3.fromRGB(255,0,255)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0)),
})
local chan = {"R:","G:","B:"}

function box:ColorWheel(text:string,cb:any,opts:any)
  local o:any = type(opts) == "table" and opts or {}
  local root:any = self._root
  local n,s = 92,66
  local hue,sat,val,alpha = 0,0,1,1
  local color = white
  local def = o.Default ~= nil and ParseColor(o.Default) or nil
  if def then
    color = def
    local dh,ds,dv = def:ToHSV()
    if ds > 0 and dv > 0 then hue = dh end
    sat,val = ds,dv
  end
  if type(o.Alpha) == "number" then alpha = math.clamp(o.Alpha,0,1) end

  local row = Row(self,"TextButton",22)
  row.Text = text
  Hover(row,row)
  local swatch = New("Frame",{
    Size = UDim2.fromOffset(14,14),
    AnchorPoint = Vector2.new(.5,.5),
    Position = UDim2.new(1,11,.5,0),
    BackgroundColor3 = color,
    BorderSizePixel = 0,
    C = 3,
    Parent = row,
  })

  local main:any,ttl:any,sv:any,cur:any,ring:any,hb:any,hcur:any,ab:any,acur:any
  local fields:{any} = {}
  local rgb:{number} = {-1,-1,-1}
  local h:any

  local function Fill(i:number,v:number)
    if rgb[i] == v then return end
    rgb[i] = v
    local f = fields[i]
    if not f:IsFocused() then f.Text = chan[i]..v end
  end
  local function Paint()
    h.Alpha = alpha
    swatch.BackgroundColor3 = color
    if not sv then return end
    sv.BackgroundColor3 = Color3.fromHSV(hue,1,1)
    cur.Position = UDim2.fromScale(sat,1-val)
    ring.Color = color.R*.299+color.G*.587+color.B*.114 > .6 and black or white
    hcur.Position = UDim2.fromScale(.5,hue)
    ab.BackgroundColor3 = color
    acur.Position = UDim2.fromScale(.5,1-alpha)
    Fill(1,math.round(color.R*255))
    Fill(2,math.round(color.G*255))
    Fill(3,math.round(color.B*255))
  end
  local function Put(c:Color3?,fire:boolean)
    color = c or Color3.fromHSV(hue,sat,val)
    Paint()
    if fire and cb then task.spawn(cb,color,alpha) end
  end
  local function Take(c:Color3,a:number?,fire:boolean)
    local ch,cs,cv = c:ToHSV()
    if cs > 0 and cv > 0 then hue = ch end
    sat,val = cs,cv
    if a then alpha = math.clamp(a,0,1) end
    Put(c,fire)
  end

  local open = false
  local function Toggle(state:boolean)
    open = state
    if state and not main then
      local gui = GetGui()
      local sc = Scale()
      top += 1
      main = New("Frame",{
        Name = "Picker",
        Size = UDim2.fromOffset(100,n+26),
        BackgroundColor3 = "Window",
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = top,
        C = 3,
        Parent = gui,
      })
      local ui = New("UIScale",{Scale = sc,Parent = main})
      local py = root.E.y+math.max((row.AbsolutePosition.Y-root.Frame.AbsolutePosition.Y)/sc,0)
      local e = Mount(main,ui,root.E.x+root.W+8,py)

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
      ttl = New("TextLabel",{
        Name = "Title",
        Size = UDim2.new(1,-22,1,0),
        Position = UDim2.fromOffset(5,0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = row.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = "Text",
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = header,
      })
      local close = New("TextButton",{
        Name = "Close",
        Size = UDim2.fromOffset(18,18),
        Position = UDim2.new(1,-18,0,0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "x",
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = "Dim",
        Parent = header,
      })
      close.Activated:Connect(function() Toggle(false) end)
      Float(header,e)

      local pad = New("Frame",{
        Size = UDim2.fromOffset(n,n),
        AnchorPoint = Vector2.new(.5,0),
        Position = UDim2.new(.5,0,0,22),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = main,
      })
      sv = New("Frame",{Size = UDim2.fromOffset(s,s),BackgroundColor3 = Color3.fromHSV(hue,1,1),BorderSizePixel = 0,C = 2,Parent = pad})
      local wl = New("Frame",{Size = UDim2.fromScale(1,1),BackgroundColor3 = white,BorderSizePixel = 0,C = 2,Parent = sv})
      New("UIGradient",{Transparency = NumberSequence.new(0,1),Parent = wl})
      local bl = New("Frame",{Size = UDim2.fromScale(1,1),BackgroundColor3 = black,BorderSizePixel = 0,C = 2,Parent = sv})
      New("UIGradient",{Rotation = 90,Transparency = NumberSequence.new(1,0),Parent = bl})
      cur = New("Frame",{Size = UDim2.fromOffset(8,8),AnchorPoint = Vector2.new(.5,.5),BackgroundTransparency = 1,BorderSizePixel = 0,C = 4,Parent = sv})
      ring = New("UIStroke",{Color = white,Thickness = 1,Parent = cur})

      hb = New("Frame",{Size = UDim2.fromOffset(10,s),Position = UDim2.fromOffset(s+3,0),BackgroundColor3 = white,BorderSizePixel = 0,C = 2,Parent = pad})
      New("UIGradient",{Rotation = 90,Color = huebar,Parent = hb})
      hcur = New("Frame",{Size = UDim2.new(1,0,0,2),AnchorPoint = Vector2.new(.5,.5),BackgroundColor3 = black,BorderSizePixel = 0,Parent = hb})

      ab = New("Frame",{Size = UDim2.fromOffset(10,s),Position = UDim2.fromOffset(s+16,0),BackgroundColor3 = color,BorderSizePixel = 0,C = 2,Parent = pad})
      New("UIGradient",{Rotation = 90,Transparency = NumberSequence.new(0,1),Parent = ab})
      acur = New("Frame",{Size = UDim2.new(1,4,0,2),AnchorPoint = Vector2.new(.5,.5),BackgroundColor3 = white,BorderSizePixel = 0,Parent = ab})

      for i = 1,3 do
        local f = New("TextBox",{
          Size = UDim2.new(1/3,-2,0,23),
          Position = UDim2.new((i-1)/3,i-1,0,s+3),
          BackgroundColor3 = "Input",
          BorderSizePixel = 0,
          PlaceholderText = "",
          Text = "",
          Font = Enum.Font.GothamMedium,
          TextSize = 10,
          TextColor3 = "Text",
          ClearTextOnFocus = false,
          C = 3,
          Parent = pad,
        })
        fields[i] = f
        f.Focused:Connect(function()
          f.Text = tostring(rgb[i])
          f.SelectionStart = 1
          f.CursorPosition = #f.Text+1
        end)
        f.FocusLost:Connect(function()
          local v = tonumber(f.Text)
          f.Text = chan[i]..rgb[i]
          if v then
            local c = {rgb[1],rgb[2],rgb[3]}
            c[i] = math.clamp(math.floor(v+.5),0,255)
            Take(Color3.fromRGB(c[1],c[2],c[3]),nil,true)
          end
        end)
      end

      Drag(sv,function(i:InputObject)
        local p,a,b = Pos(i),sv.AbsolutePosition,sv.AbsoluteSize
        local x = math.clamp((p.X-a.X)/math.max(b.X,1),0,1)
        local y = 1-math.clamp((p.Y-a.Y)/math.max(b.Y,1),0,1)
        if x == sat and y == val then return end
        sat,val = x,y
        Put(nil,true)
      end)
      Drag(hb,function(i:InputObject)
        local y = math.clamp((Pos(i).Y-hb.AbsolutePosition.Y)/math.max(hb.AbsoluteSize.Y,1),0,1)
        if y == hue then return end
        hue = y
        Put(nil,true)
      end)
      Drag(ab,function(i:InputObject)
        local y = 1-math.clamp((Pos(i).Y-ab.AbsolutePosition.Y)/math.max(ab.AbsoluteSize.Y,1),0,1)
        if y == alpha then return end
        alpha = y
        Put(color,true)
      end)
      Paint()
    end
    if main then
      main:SetAttribute("Closed",not state)
      main.Visible = state and env.__FraXShown ~= false
      if state then
        top += 1
        main.ZIndex = top
      end
    end
  end
  row.Activated:Connect(function() Toggle(not open) end)

  h = Handle(function() return color end)
  function h:Get() return color end
  function h:Set(...:any)
    local a,b,_,d = ...
    local c = ParseColor(...)
    if c then
      local al = (typeof(a) == "Color3" or type(a) == "string") and b or d
      Take(c,type(al) == "number" and al or nil,false)
    end
    return self
  end
  function h:Title(t:string)
    row.Text = t
    if ttl then ttl.Text = t end
    return self
  end
  Paint()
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
    TextSize = 12,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Parent = row,
  })
  local field = New("TextBox",{
    Size = UDim2.new(.6,-5,1,-6),
    Position = UDim2.new(.4,1,0,3),
    BackgroundColor3 = "Input",
    BorderSizePixel = 0,
    PlaceholderText = "",
    PlaceholderColor3 = "Dim",
    Text = "",
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = "Text",
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
    ClipsDescendants = true,
    C = 3,
    Parent = row,
  })
  New("UIPadding",{PaddingLeft = UDim.new(0,4),PaddingRight = UDim.new(0,4),Parent = field})
  field.FocusLost:Connect(function()
    if cb then task.spawn(cb,field.Text) end
  end)
  local h = Handle(function() return field.Text end)
  function h:Title(t:string) lab.Text = t return self end
  function h:Text(t:string) field.Text = t return self end
  function h:Placeholder(t:string) field.PlaceholderText = t return self end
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
    TextSize = 12,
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

  local folder:any = setmetatable({_n = 0,_host = inner,_w = self._w,_root = self._root},box)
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
    BackgroundColor3 = "Window",
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = env.__FraXShown ~= false,
    ZIndex = top,
    C = 3,
    Parent = gui,
  })
  local ui = New("UIScale",{Scale = scale,Parent = main})
  local entry = Mount(main,ui,x,y)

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

  local win:any = setmetatable({_n = 0,Frame = main,E = entry,W = size.X,_w = size.X-8},box)
  win._root = win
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

  if opts.Lock == false then Float(header,entry) end

  return win
end

setmetatable(lib,{
  __index = function(_,k:any)
    if k == "Keybind" then return key end
    if k == "Blur" then return bluron end
    return nil
  end,
  __newindex = function(t:any,k:any,v:any)
    if k == "Keybind" then
      key = v
      Update()
      return
    end
    if k == "Blur" then
      bluron = v == true
      Update()
      return
    end
    rawset(t,k,v)
  end,
})

return lib
