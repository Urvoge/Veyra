# Veyra

A clean, fast UI library for Roblox executor scripts.

Veyra draws dark, compact menus with smooth, interruptible animations. It works with a mouse or a touch screen, with keyboard shortcuts for any button or switch, and adapts to every screen from a PC to a phone held upright. It was built as the menu for Corny and is now free for anyone to use.

![Veyra's Home tab](images/home.png)

![The Controls tab](images/controls.png)

![The States tab](images/states.png)

- **Every control you need:** buttons, switches, sliders, range sliders, dropdowns with search, multi-select lists, key binds, color pickers, text fields, card grids and tile pickers.
- **More than a menu:** notifications, progress cards with a Stop button, a status panel while the window is closed, and key-hint prompts.
- **Built-in search:** the magnifier in the title bar finds any control, page or section in the window by name.
- **Built-in Settings tab:** four themes, eight accent colors, a custom theme editor with shareable theme codes, three densities, a see-through mode, reduce motion and a rebindable open key. Everything is saved.
- **Fast:** only the rows on screen are drawn, so a page of 500 controls costs about the same as a page of 30. An idle window costs almost nothing.
- **Hidden from the game:** the GUI lives in the executor's hidden container, and every object gets a random name.
- **Phones and tablets:** touch-sized rows, flick scrolling, a docked layout on phones and an on-screen keyboard when needed.

## Getting started

Load Veyra at the top of your script:

```lua
local Veyra = loadstring(game:HttpGet("https://raw.githubusercontent.com/Urvoge/Veyra/main/Veyra.lua"))()
```

Then build your menu straight away, in the same thread. Don't put `Veyra.new` inside `task.spawn`, `task.delay` or an event.

```lua
local ui = Veyra.new({ id = "MyScript", title = "My Script", subtitle = "Game Name" })

local main = ui:tab("Main")
local player = main:section("Player")

player:slider("Walk speed", 16, function(value)
	game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = value
end, { min = 16, max = 100 })

player:toggle("Infinite jump", false, function(on)
	print("Infinite jump", on)
end, { key = "J" })

player:button("Say hello", function()
	ui:notify("Hello!", { title = "My Script", kind = "done" })
end)
```

Press **Right Control** to open and close the window. When it is closed, a small panel in the corner opens it again with a click or tap.

To see every control in action, run the showcase:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Urvoge/Veyra/main/examples/Showcase.lua"))()
```

## How a menu is built

```
Window      Veyra.new(...)
 └─ Tab       ui:tab("Main")
     └─ Page    tab:page("Movement")
         └─ Section    page:section("Character")
             └─ Controls   section:toggle(...), section:slider(...), ...
```

- A **window** has tabs along the top.
- A **tab** has one or more **pages**. Once a tab has two pages, a second row appears to switch between them. If you only need one page, put sections and controls straight on the tab.
- A **page** holds **sections**, framed panels with a header. On a wide window they sit side by side in two columns. The player can fold a section by clicking its name.
- **Controls** go in sections, or straight on a page or tab.
- A **submenu** is a row that opens a page inside the current one, with a back arrow.

```lua
local ui = Veyra.new({ id = "Example", title = "Example" })

local client = ui:tab("Client")
local movement = client:page("Movement")
local visuals = client:page("Visuals")

local character = movement:section("Character")
character:slider("Walk speed", 16, nil, { min = 16, max = 100 })

local advanced = character:submenu("Advanced")
advanced:toggle("Smooth landing", true)

visuals:section("ESP"):toggle("Show players", false)
```

## The controls

Most controls follow the same pattern: `section:control(name, default, callback, options)`. Buttons have no default, labels and separators have no callback, a range slider takes two defaults, a grid takes a list of cards, and a submenu takes only a name. The callback and the options are always optional. To give options without a callback, pass `nil` for the callback.

```lua
local s = ui:tab("Controls"):section("Every control")

s:label("Plain text that wraps.")
s:separator("A divider")
s:button("Button", function() end, { confirm = true })
s:toggle("Switch", false, function(on) end)
s:slider("Slider", 50, function(value) end, { min = 0, max = 100, step = 5, suffix = "%" })
s:rangeslider("Range", 100, 500, function(low, high) end, { min = 0, max = 1000, suffix = " studs" })
s:dropdown("Dropdown", { "One", "Two", "Three" }, "One", function(value, text) end, { search = true })
s:multidropdown("Multi-select", { "Alex", "Blake", "Casey" }, { "Alex" }, function(values, texts) end, { limit = 2 })
s:keybind("Key bind", "F", function(key) end, { onPress = function() end })
s:colorpicker("Color", Color3.fromRGB(0, 217, 176), function(color) end)
s:input("Text field", "", function(text) end, { placeholder = "Type here" })
s:grid("Cards", { { title = "Sword", detail = "250" }, { title = "Shield", detail = "120" } }, function(key, card) end)
s:tilepicker("Tiles", nil, function(cells) end, { size = 5 })
```

Options every control accepts:

| Option | What it does |
|---|---|
| `description` | A short line that appears under the row when the pointer is on it. |
| `enabled = false` and `reason` | Greys the row out; a click shows the reason. |
| `visible = false` | Hides the row. |
| `color` | The text color. |

## Reading and changing values

Every control returns an object you can keep:

```lua
local speed = s:slider("Speed", 16, nil, { min = 16, max = 100 })

print(speed:get())
speed:set(50)
speed:setEnabled(false, "Turn on the feature first.")
speed:setVisible(false)
speed:onChange(function(value) print(value) end)
```

`set` never fires the callback, so changing values from your own code never causes loops. `set` accepts whatever `get` returns, which makes saving and loading your own config simple:

```lua
local config = { speed = speed:get(), jump = jump:get(), mode = mode:get() }

speed:set(config.speed)
jump:set(config.jump)
mode:set(config.mode)
```

## Keys

Give a button or toggle a key, and pressing it works the row exactly like a click, even while the window is closed:

```lua
s:toggle("Fly", false, setFly, { key = "F" })
```

The key shows as a small chip on the row. Players can click the chip to choose their own key, or press Delete to clear it. To save their choice, use `onKey`:

```lua
s:toggle("Fly", false, setFly, { key = savedKey, onKey = function(key) savedKey = key end })
```

For a key that triggers an action, use a keybind row with `onPress`:

```lua
s:keybind("Teleport key", "T", nil, { onPress = teleportToMouse })
```

## Notifications, jobs and prompts

```lua
ui:notify("Your items were sold.", { title = "Auto Sell", kind = "done", duration = 5 })
```

`kind` is `"info"`, `"warning"`, `"error"` or `"done"`.

Long jobs can show a progress card, with a Stop button the player can press:

```lua
local page = ui:tab("Farm"):page("Farm")

page:section("Farm"):button("Chop 20 trees", function()
	local job = page:task("Auto chop", { total = 20, onStop = function() end })
	for i = 1, 20 do
		if job:isStopped() then
			return job:finish("Stopped", false)
		end
		job:set({ phase = `Tree {i} of 20`, done = i - 1 })
		task.wait(1)
	end
	job:finish("All trees chopped")
end)
```

Statuses show on the corner panel while the window is closed:

```lua
page:status("farm", "Auto farm running")
page:status("farm", nil)
```

Key prompts show what keys do at the bottom of the screen:

```lua
page:prompt("build", { title = "Building", keys = { { key = "E", text = "Place" }, { key = "R", text = "Rotate" } } })
page:hidePrompt("build")
```

## Cleaning up

Re-running a script replaces its window (matched by `id`), so nothing doubles up. This holds as long as every script uses this same file. A script that bundles an older copy of Veyra, loaded after a newer one, runs on its own, and re-running it can leave its old window open. To stop your own loops and connections when the window unloads, hand them to Veyra:

```lua
ui:track(game:GetService("RunService").Heartbeat:Connect(update))
ui:track(task.spawn(myLoop))
ui:onDestroy(function() print("Unloaded") end)
```

Players can unload the window from Settings, and `ui:Destroy()` does it from code.

## Window options

```lua
local ui = Veyra.new({
	id = "MyScript",
	title = "My Script",
	subtitle = "Game Name",
	key = "RightControl",
	theme = "Midnight",
	open = true,
	settings = true,
	folder = "Veyra/MyScript",
	typing = "box",
})
```

| Option | Default | What it does |
|---|---|---|
| `id` | `"Veyra"` | A window with the same id is replaced. Give every script its own. |
| `title`, `subtitle` | `"Veyra"`, `""` | The title bar's text. |
| `key` | `"RightControl"` | The key that opens and closes the window. |
| `theme` | `"Midnight"` | `Midnight`, `Abyss`, `Dusk` or `Graphite`. A theme the player picks wins. |
| `open` | `true` | Whether the window opens at once. |
| `settings` | `true` | `false` removes the Settings tab. |
| `folder` | `"Veyra/<id>"` | Where settings and themes are saved. |
| `typing` | `"box"` | Use `"keys"` in games that detect focused text boxes. |

## Executor support

Veyra needs `getgenv`. It also uses these when they're available:

| Function | Used for |
|---|---|
| `gethui` | Hiding the GUI from the game (CoreGui otherwise) |
| `readfile`, `writefile`, `isfile`, `isfolder`, `makefolder` | Saving and loading settings and themes |
| `listfiles` | Listing saved themes |
| `getcustomasset` | Icons and the color picker |
| `request` | Profile pictures from a PNG web link (also needs `writefile` and `getcustomasset`) |
| `setclipboard` | Copying theme codes |
| `setthreadidentity`, `iswindowactive` | Smoother running on executors that have them |

## Documentation

- **[API.md](API.md):** the complete reference, covering every method, option and value. It also works as a reference for AI assistants: give it to one along with your request, and it can write Veyra menus for you.
- **[examples/Showcase.lua](examples/Showcase.lua):** a full menu using every control and option.

## License

Released under the MIT License. See [LICENSE](LICENSE). Veyra is provided as is.
