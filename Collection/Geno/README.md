# FraX Geno

The First Member Of The __FraX Family__.

> Discord: https://discord.gg/reEC56mJAy

---

# Installation:
```Luau
local Geno = loadstring(game:HttpGet("https://raw.githubusercontent.com/Golden-Cheater/FraX-Family/refs/heads/main/Collection/Geno/src.luau"))()
```
Or:
```Luau
local Geno = require(path.to.Geno)
```

## Library Methods:
```Luau
-- Default:
lib.Origin = -60

-- Set To -340 If You Want To Push It Back Further.

-- Toggle Keybind.
Geno.Keybind = Enum.KeyCode.P

-- Disable:
Geno.Keybind = nil

-- Background Blur.
Geno.Blur = true

-- Disable:
Geno.Blur = false
```

# Creating A Window:
```Luau
local farm = Geno:Window("Farm")
```
Window with options:
```Luau
local farm = Geno:Window("Farm",{
  Size = Vector2.new(150,200),
  Lock = false,
  
  -- Window Position Controls.
  X = 20,
  Y = 50
})
```

## Window Methods:
```Luau
farm:Minimize()

-- With booleans.
farm:Minimize(false)
farm:Minimize(true)

-- Window destruction.
farm:Destroy()
```

# Labels:

```Luau
local fps = farm:Label("FPS")
```

## Label Methods:

```Luau
-- Set label text.
fps:Set("FPS: 144")

-- Returns current value.
print(fps:Get())
print(fps.Value)

-- RGB.
fps:Color(255,255,255)

-- Color3.
fps:Color(Color3.fromRGB(255,255,255))

-- Hex.
fps:Color("#FFFFFF")
```

# Buttons:

```Luau
local btn = farm:Button("Start",function()
  print("Clicked")
end)
```

## Button Methods:

```Luau
-- Rename button.
btn:Title("Stop")

-- Call callback.
btn:Action()
```

# Checkboxes:

```Luau
local tgl = farm:Checkbox("Auto Farm",function(state)
  print(state)
end,{
  Default = true
})
```

## Checkbox Methods:

```Luau
-- Set state.
tgl:Set(true)
tgl:Set(false)

-- Rename.
tgl:Title("Auto Collect")

-- Value returners.
print(tgl:Get())
print(tgl.Value)
```

# Inputs:

```Luau
local input = farm:Input("Username",function(text)
  print(text)
end)
```

## Input Methods:

```Luau
-- Set title.
input:Title("Display Name")

-- Set text.
input:Text("Golden")

-- Set placeholder.
input:Placeholder("Enter Name")

-- Value returners.
print(input:Get())
print(input.Value)
```

# Sliders:

```Luau
local speed = farm:Slider("WalkSpeed",print,{
  Min = 16,
  Max = 100,
  Decimals = 5,
  Default = 16
})
```

## Slider Methods:

```Luau
-- Set value.
speed:Set(50)

-- Change range.
speed:Min(0)
speed:Max(200)

-- Change step size.
speed:Decimals(10)

-- Rename.
speed:Title("Speed")

-- Value returners.
print(speed:Get())
print(speed.Value)
```

# Dropdowns:

```Luau
local fruit = farm:Dropdown("Fruit",{
  Column = {
    "Apple",
    "Orange"
  }
},print)
```

## Dropdown Methods:

```Luau
-- Add options.
fruit:Add("Banana")
fruit:Add({"Lemon","Pear"})

-- Remove options.
fruit:Remove("Apple")

-- Set option.
fruit:Set("Orange")

-- Get options.
print(fruit:Fetch())

-- Rename.
fruit:Title("Food")

-- Value returners.
print(fruit:Get())
print(fruit.Value)
```

## Searchable:

```Luau
local fruit = farm:Dropdown("Fruit",{
  Searchable = true,
  Column = {
    "Apple",
    "Orange",
    "Banana",
    "Lemon"
  }
},print)
```

## Multi-select:

```Luau
local parts = farm:Dropdown("Parts",{
  Limit = 2,
  Column = {
    "Head",
    "Torso",
    "HumanoidRootPart"
  }
},print)
```

## Unlimited selection:

```Luau
local parts = farm:Dropdown("Parts",{
  Limit = true,
  Column = {
    "Head",
    "Torso",
    "HumanoidRootPart"
  }
},print)
```

# Folders:

```Luau
local vip = farm:Folder("VIP")
```

Start opened:

```Luau
local vip = farm:Folder("VIP",true)
```

## Folder Methods:

```Luau
-- Open.
vip:Action(true)

-- Close.
vip:Action(false)

-- Toggle.
vip:Action()
```

Folder supports every normal control:

```Luau
vip:Button("Claim")

vip:Checkbox("Auto Farm")

vip:Slider("Speed",print)

vip:Dropdown("Fruit",{
  Column = {"Apple","Orange"}
},print)

vip:Input("Code")

vip:Label("Status")

local nested = vip:Folder("Extra")
```

# Color Wheels:

```Luau
local color = farm:ColorWheel("Color",function(color,alpha)
  print(color,alpha)
end,{
  Default = "#FF0000",
  Alpha = 1
})
```

## Color Wheel Methods:

```Luau
-- Hex.
color:Set("#00FF00")

-- RGB.
color:Set(255,0,0)

-- Color3.
color:Set(Color3.new(0,0,1))

-- Set alpha.
color:Set("#FFFFFF",.5)

-- Get color.
print(color:Get())
print(color.Value)

-- Rename.
color:Title("Accent")
```

# Binds:

```Luau,
local bind = farm:Bind("Toggle",function()
  print("Activated")
end)
```

## Bind Methods:

```Luau
-- Set key.
bind:Key("Q")

-- Get current key.
print(bind:Get())

-- Call callback.
bind:Action()

-- Rename.
bind:Title("New Bind")
```

# Themes:

## Built-In Themes:

```Luau
Geno.Theme:Set("Magma")

Geno.Theme:Set("Moss")

Geno.Theme:Set("Volcano")
```

## Creating Themes:

```Luau
Geno.Theme:Add("Ocean",{
  Window = Color3.fromRGB(20,30,40),
  Btn = Color3.fromRGB(30,40,50),
  Text = Color3.fromRGB(255,255,255)
})
```

Apply:

```Luau
Geno.Theme:Set("Ocean")
```

Or:

```Luau
local ocean = Geno.Theme:Add("Ocean",{
  Window = Color3.fromRGB(20,30,40)
})

ocean:Set()
```
