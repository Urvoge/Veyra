local Veyra = loadstring(game:HttpGet("https://raw.githubusercontent.com/Urvoge/Veyra/main/Veyra.lua"))()

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local ui = Veyra.new({
	id = "VeyraShowcase",
	title = "Veyra",
	subtitle = "Showcase",
	folder = "Veyra/Showcase",
	key = "RightControl",
	open = true,
	settings = true,
	theme = "Midnight",
	typing = "box",
})

ui:setProfile({
	name = player.DisplayName,
	picture = `rbxthumb://type=AvatarHeadShot&id={player.UserId}&w=150&h=150`,
	endsAt = os.time() + 27 * 3600,
})

do
	local home = ui:tab("Home")
	local welcome = home:page("Welcome")

	local about = welcome:section("About")
	about:label(`Veyra {Veyra.VERSION}, build {Veyra.BUILD}. Every control and option is on these tabs.`)
	about:label("", {
		runs = {
			{ text = "Open and close ", color = Color3.fromRGB(230, 236, 245) },
			{ text = "with Right Control", color = Color3.fromRGB(0, 217, 176) },
			{ text = ", or the panel in the corner when the window is closed." },
		},
	})
	about:separator("Window")
	about:button("Close, then open again", function()
		ui:close()
		task.wait(0.5)
		ui:open()
	end)
	about:button("Toggle the window", function()
		ui:toggle()
		task.wait(0.5)
		if not ui:isOpen() then
			ui:open()
		end
	end)
	local titled = false
	about:button("Change the title", function()
		titled = not titled
		if titled then
			ui:setTitle("My Script", "A new subtitle")
		else
			ui:setTitle("Veyra", "Showcase")
		end
	end)
	about:button("Which key opens the window?", function()
		local key = ui:getKey()
		ui:notify(if key then `It opens with {key.Name}.` else "It has no key. Use the corner panel.", { title = "Open key" })
	end)

	local character = welcome:section("Character")
	local humanoid = function()
		local body = player.Character
		return body and body:FindFirstChildOfClass("Humanoid")
	end
	character:slider("Walk speed", 16, function(value)
		local found = humanoid()
		if found then
			found.WalkSpeed = value
		end
	end, { min = 16, max = 100, suffix = " studs/s", description = "Drag the bar, or click the number to type one." })
	character:slider("Jump power", 50, function(value)
		local found = humanoid()
		if found then
			found.UseJumpPower = true
			found.JumpPower = value
		end
	end, { min = 50, max = 200, step = 5 })
	character:toggle("Infinite jump", false, nil, { key = "J", description = "J flips it, even with the window closed." })
	local extras = character:submenu("More character settings")
	extras:toggle("Sit anywhere", false)
	extras:slider("Hip height", 2, nil, { min = 0, max = 10, step = 0.5, suffix = " studs" })

	local inside = welcome:submenu("A page inside this one", { description = "Opens a page with a path and a back arrow." })
	inside:setTitle("Inside")
	inside:label("A right click or the arrow at the top goes back.")
	local deeper = inside:submenu("One level deeper")
	deeper:label("Submenus can go as deep as you like.")

	local second = home:page("Second page")
	second:section("Pages"):label("A tab shows its page row once it has a second page.")
end

do
	local controls = ui:tab("Controls")
	local basics = controls:page("Basics")

	local buttons = basics:section("Buttons")
	local presses = 0
	local counter = buttons:label("Not pressed yet.")
	buttons:button("Press me", function()
		presses += 1
		counter:setText(`Pressed {presses} time{if presses == 1 then "" else "s"}.`)
	end, { key = "G", description = "G presses it too." })
	buttons:button("Reset the count", function()
		presses = 0
		counter:setText("Not pressed yet.")
	end, { confirm = true })
	buttons:button("Delete everything", function()
		ui:notify("Nothing was deleted. This is a demo.", { title = "Deleted", kind = "done" })
	end, { confirm = "Press again to delete" })
	buttons:button("Wait two seconds", function()
		task.wait(2)
	end, { busy = true })
	local save = buttons:button("Save", function() end, { done = "Saved" })
	local failing = buttons:button("Something that fails")
	failing:onChange(function()
		failing:flash(nil, "error")
	end)
	buttons:button("Make the Save button say Done", function()
		save:flash("Done")
	end)
	buttons:button("Tint the count green", function()
		counter:flash()
	end)

	local switches = basics:section("Switches and keys")
	switches:toggle("A switch", true, function(on)
		ui:notify(if on then "On" else "Off", { title = "A switch", duration = 2 })
	end)
	switches:toggle("A switch with a key", false, nil, { key = "K" })
	switches:toggle("A key you choose", false, nil, {
		onKey = function(key)
			ui:notify(if key then `Saved {key.Name}.` else "Key cleared.", { title = "A key you choose", duration = 2 })
		end,
		description = "Click the chip to set a key. A script can save it with onKey.",
	})
	switches:keybind("An action key", "H", function(key)
		ui:notify(if key then `Bound to {key.Name}.` else "Cleared.", { title = "Action key", duration = 2 })
	end, {
		onPress = function()
			ui:notify("You pressed the action key.", { title = "Action key", duration = 2 })
		end,
	})
	local secondAction = switches:keybind("A second action key", Enum.KeyCode.X)
	secondAction:onPress(function()
		ui:notify("You pressed the second action key.", { duration = 2 })
	end)
	local linked = switches:button("Change this button's key", function() end, { key = "B" })
	switches:button("Clear that key", function()
		linked:setKey(nil)
		ui:notify(`The key is now {if linked:getKey() then linked:getKey().Name else "none"}.`, { duration = 2 })
	end)

	local numbers = basics:section("Sliders")
	local volume = numbers:slider("Volume", 50, nil, { suffix = "%", id = "volume" })
	numbers:slider("Bounty", 250, nil, { min = 0, max = 1000, step = 10, prefix = "$" })
	numbers:slider("Speed", 1.5, nil, {
		min = 0.25,
		max = 4,
		step = 0.25,
		format = function(value)
			return string.format("%.2fx", value)
		end,
	})
	local distanceText = numbers:label("Between 100 and 500 studs.")
	local distance = numbers:rangeslider("Distance", 100, 500, function(low, high)
		distanceText:setText(`Between {low} and {high} studs.`)
	end, { min = 0, max = 1000, step = 5, suffix = " studs" })
	numbers:button("Set it to 200 - 300", function()
		distance:set({ low = 200, high = 300 })
		distanceText:setText("Between 200 and 300 studs.")
	end)
	numbers:rangeslider("Price", 25, 75, nil, { prefix = "$" })
	numbers:rangeslider("Zoom", 1, 3, nil, {
		min = 0.5,
		max = 5,
		step = 0.5,
		format = function(value)
			return `{value}x`
		end,
	})
	numbers:separator()
	numbers:button("Reset the volume and the action key", function()
		volume:set(50)
		secondAction:set("X")
	end)
	local ranged = numbers:slider("A slider whose range changes", 5, nil, { min = 0, max = 10 })
	numbers:button("Widen its range to 0 - 100", function()
		ranged:setRange(0, 100, 5)
	end)

	local fields = controls:page("Fields and lists")

	local text = fields:section("Text")
	local textField = text:input("A text field", "", function(value)
		ui:notify(`You typed "{value}".`, { title = "Text field", duration = 2 })
	end, { placeholder = "Type something" })
	text:input("A short name", "", nil, { placeholder = "12 letters at most", maxLength = 12 })
	text:input("A share code", "", nil, { placeholder = "Paste a long code", paste = true })
	local colorText = text:label("Picked #00D9B0")
	local color = text:colorpicker("A color", Color3.fromRGB(0, 217, 176), function(color)
		colorText:setText(`Picked #{string.upper(color:ToHex())}`)
	end, { description = "Click the row: pick a shade and a hue, or type a hex code." })

	local lists = fields:section("Lists")
	local fruits = { "Apple", "Banana", "Cherry", "Grape", "Lemon", "Mango", "Orange", "Peach", "Pear", "Plum" }
	local place = lists:dropdown("A list", { "Spawn", "Shop", "Bank" }, "Spawn", function(value, label)
		ui:notify(`Going to {label}.`, { duration = 2 })
	end)
	lists:dropdown("A list with search", fruits, "Mango", nil, { search = true })
	lists:dropdown("Choices with values", {
		{ text = "Low", value = 1, description = "Uses the least power." },
		{ text = "Medium", value = 2 },
		{ text = "High", value = 3, description = "Fast, but loud." },
		{ text = "Ultra (locked)", value = 4, dim = true },
	}, 2)
	local pointing = lists:label("Open the list below and point at a tree.")
	lists:dropdown("Nothing picked yet", { "Oak", "Birch", "Pine" }, nil, nil, {
		placeholder = "Pick a tree",
		onHighlight = function(value, choice)
			pointing:setText(if choice then `Pointing at {choice.text}.` else "Not pointing at a tree.")
		end,
	})
	lists:dropdown("An empty list", {}, nil, nil, { placeholder = "None", emptyText = "Nothing saved yet" })
	local servers = lists:dropdown("A list that changes", { "Server 1" }, "Server 1")
	lists:button("Load more servers", function()
		servers:setChoices({ "Server 1", "Server 2", "Server 3", "Server 4" })
	end)
	local followText = lists:label("Following Alex and Casey.")
	local follow = lists:multidropdown("Pick several", { "Alex", "Blake", "Casey", "Drew" }, { "Alex", "Casey" }, function(values, texts)
		followText:setText(if #texts > 0 then `Following {table.concat(texts, ", ")}.` else "Not following anyone.")
	end)
	lists:multidropdown("Up to three fruits", fruits, nil, nil, { limit = 3, search = true, placeholder = "Pick up to three" })
	lists:button("Clear the picks", function()
		follow:set({})
		followText:setText("Not following anyone.")
	end)
	lists:button("Reset the text, color and list", function()
		textField:set("")
		color:set(Color3.fromRGB(0, 217, 176))
		colorText:setText("Picked #00D9B0")
		place:set("Spawn")
	end)
	lists:button("Read the values", function()
		local range = distance:get()
		ui:notify(`Server: {servers:getText()}. Following: {follow:getText()}. Distance: {range.low} - {range.high}.`, { title = "get() and getText()" })
	end)

	local visuals = controls:page("Cards and tiles")
	local face = "rbxasset://textures/face.png"

	local cardInfo = visuals:section("Cards")
	local clicked = cardInfo:label("Click a card.")
	local function makeCards(count)
		local cards = {}
		for index = 1, count do
			table.insert(cards, {
				key = index,
				title = `Item {index}`,
				detail = tostring(index * 25),
				note = if index % 2 == 0 then "Rare" else nil,
				image = if index % 3 == 1
					then face
					elseif index % 3 == 2 then {
						{ image = face, rectOffset = Vector2.new(0, 0), rectSize = Vector2.new(128, 128), color = Color3.fromRGB(255, 196, 64), scale = 0.8 },
					}
					else nil,
				dim = index == 4,
			})
		end
		return cards
	end
	local cardCount = 8
	local grid = visuals:section("Items"):grid("Items", makeCards(cardCount), function(key, card)
		clicked:setText(`Clicked {card.title} (key {key}).`)
	end, { cardWidth = 96, emptyText = "No items" })
	cardInfo:button("Add a card", function()
		cardCount += 1
		grid:setCards(makeCards(cardCount))
	end)
	cardInfo:button("No cards", function()
		cardCount = 0
		grid:setCards({})
	end)

	local tileInfo = visuals:section("Tile picker")
	local tileText = tileInfo:label("Picked: 2 cells.")
	local tilePicture = {
		{ image = face, pixel = false },
		{ image = face, pixel = false, position = { 0.55, 0 }, size = { 0.45, 0.45 }, transparency = 0.4 },
	}
	local tiles = visuals:section("Tiles"):tilepicker("Tiles", { { -1, -1 }, { 1, -1 } }, function(cells)
		tileText:setText(`Picked: {#cells} cell{if #cells == 1 then "" else "s"}.`)
	end, {
		size = 5,
		picture = tilePicture,
		blocked = { { 0, 1 } },
		blockedReason = "That cell is under your feet.",
	})
	tileInfo:button("Pick the ring", function()
		tiles:set({ { -1, -1 }, { 0, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 1, 1 } })
		tileText:setText(`Picked: {#tiles:get()} cells.`)
	end)
	tileInfo:toggle("Block the left column", false, function(on)
		local blocked = { { 0, 1 } }
		if on then
			for dy = -2, 2 do
				table.insert(blocked, { -2, dy })
			end
		end
		tiles:setBlocked(blocked)
	end)
	tileInfo:toggle("Plain middle cell", false, function(on)
		tiles:setPicture(if on then nil else tilePicture)
	end)
end

do
	local states = ui:tab("States")

	local rows = states:section("Rows")
	local extra = rows:slider("A hidden slider", 5, nil, { min = 0, max = 10, visible = false })
	rows:toggle("Show the hidden slider", false, function(on)
		extra:setVisible(on)
	end)
	rows:toggle("A greyed out switch", true, nil, { enabled = false, reason = "Unlocks once you own a house." })
	local lockable = rows:button("A button you can lock", nil, { description = "Point at this row to read this line." })
	rows:toggle("Lock it", false, function(on)
		lockable:setEnabled(not on, "Locked by the switch above.")
	end)
	local status = rows:label("Waiting for the server...")
	rows:button("Mark it answered", function()
		status:setText("The server answered.")
		status:setColor(Color3.fromRGB(61, 214, 140))
		lockable:setDescription("The server answered. This description was changed by the script.")
	end)
	rows:button("Back to waiting", function()
		status:setText("Waiting for the server...")
		status:setColor(nil)
		lockable:setDescription("Point at this row to read this line.")
	end)
	rows:label("A colored label", { color = Color3.fromRGB(255, 196, 64) })
	local sale = { { text = "[Shop] ", color = Color3.fromRGB(255, 196, 64) }, { text = "Apples on sale." } }
	local welcomeRuns = { { text = "Welcome ", color = Color3.fromRGB(61, 214, 140) }, { text = "to the farm." } }
	local swapped = false
	local message = rows:label("", { runs = sale })
	rows:button("Change the colored message", function()
		swapped = not swapped
		message:setRuns(if swapped then welcomeRuns else sale)
	end)
	rows:button("Make the message plain text", function()
		message:setRuns(nil)
	end)

	local sections = states:section("Sections")
	local folding = states:section("Starts folded", { collapsed = true })
	folding:label("Click a section's name to fold or unfold it. Your choice is remembered.")
	local fixed = states:section("Cannot be folded", { collapsible = false })
	fixed:label("This section has no arrow.")
	sections:button("Fold or unfold \"Starts folded\"", function()
		folding:setCollapsed(not folding:isCollapsed())
	end)
	local renamed = false
	sections:button("Rename \"Cannot be folded\"", function()
		renamed = not renamed
		fixed:setName(if renamed then "Renamed" else "Cannot be folded")
	end)
	sections:toggle("Show \"Cannot be folded\"", true, function(on)
		fixed:setVisible(on)
	end)
	states:section():label("A section without a name has no header.")
	states:toggle("A switch placed straight on the tab", false)
	local tabMenu = states:submenu("A submenu placed straight on the tab")
	tabMenu:label("Tabs, pages and sections can all hold controls and submenus.")

	local temporary = states:section("Things you can remove")
	local doomed = temporary:toggle("A row you can remove", false)
	temporary:button("Remove that row", function()
		doomed:Destroy()
	end)
	local renamer = temporary:button("Rename this button")
	renamer:onChange(function()
		renamer:setText("Renamed")
	end)
	temporary:button("Add a tab, then remove it", function()
		local extraTab = ui:tab("Extra")
		local extraPage = extraTab:page("Extra")
		extraPage:section("Extra"):label("This tab goes away in three seconds.")
		extraPage:open()
		task.wait(3)
		extraTab:Destroy()
		if ui:getTab("Extra") == nil then
			ui:notify("The Extra tab is gone.", { duration = 2 })
		end
	end)
	temporary:button("Remove this whole section", function()
		temporary:Destroy()
	end, { confirm = true })
end

do
	local jobsTab = ui:tab("Jobs")
	local jobs = jobsTab:page("Jobs")

	local alive = true
	jobs:onDestroy(function()
		alive = false
	end)

	local cards = jobs:section("Progress cards")
	cards:button("Start a job", function()
		local job = jobs:task("Auto chop", {
			total = 20,
			onStop = function()
				ui:notify("Stopping after this tree.", { duration = 2 })
			end,
		})
		for index = 1, 20 do
			if job:isStopped() or not alive then
				job:finish(`Stopped after {index - 1} trees`, false)
				return
			end
			job:set({ phase = `Chopping tree {index} of 20`, detail = "Next: the oak by the bridge", done = index - 1 })
			task.wait(0.3)
		end
		job:set({ done = 20 })
		job:finish("20 trees sold")
	end)
	cards:button("Start a job of unknown length", function()
		local job = jobs:task("Looking for a tree")
		task.wait(3)
		job:set({ title = "Found a tree", total = 6 })
		for _ = 1, 3 do
			job:step(2)
			task.wait(0.5)
		end
		job:finish()
	end)
	cards:button("Remove a job at once", function()
		local job = jobs:task("Short job")
		task.wait(1)
		job:Destroy()
	end)

	local notices = jobs:section("Notifications")
	notices:button("Info", function()
		ui:notify("Your settings load again next time.", { title = "Saved", kind = "info" })
	end)
	notices:button("Warning", function()
		ui:notify("You need $120 more.", { title = "Not enough money", kind = "warning" })
	end)
	notices:button("Error", function()
		ui:notify("The server did not answer.", { title = "Could not buy", kind = "error" })
	end)
	notices:button("Done, shown for 8 seconds", function()
		ui:notify("All 12 logs are at your base.", { title = "Delivered", kind = "done", duration = 8 })
	end)

	local corner = jobs:section("Corner panel")
	corner:label("Turn these on, then close the window.")
	corner:toggle("Auto chop", false, function(on)
		jobs:status("chop", if on then "Auto chop" else nil)
	end)
	corner:toggle("Anti fall", false, function(on)
		jobs:status("fall", if on then "Anti fall" else nil, Color3.fromRGB(242, 179, 61))
	end)

	local prompts = jobs:section("Key prompts")
	local placing = prompts:toggle("Show a key prompt", false)
	placing:onChange(function(on)
		if not on then
			jobs:hidePrompt("place")
			return
		end
		jobs:prompt("place", {
			title = "Place the box",
			lines = { "Move the mouse to aim. Click Cancel to stop placing." },
			keys = {
				{ key = "E", text = "Place" },
				{ key = "R", text = "Turn" },
				{
					key = "Q",
					text = "Cancel",
					callback = function()
						jobs:hidePrompt("place")
						placing:set(false)
					end,
				},
			},
		})
	end)

	local profile = jobsTab:page("Profile"):section("Profile strip")
	local function showProfile(seconds)
		ui:setProfile({
			name = player.DisplayName,
			picture = `rbxthumb://type=AvatarHeadShot&id={player.UserId}&w=150&h=150`,
			endsAt = if seconds then os.time() + seconds else nil,
		})
	end
	profile:button("A day left", function()
		showProfile(24 * 3600)
	end)
	profile:button("45 seconds left", function()
		showProfile(45)
	end)
	profile:button("No time shown", function()
		showProfile(nil)
	end)
	profile:button("No profile strip", function()
		ui:setProfile(nil)
	end)
	profile:button("Who is on the strip?", function()
		local current = ui:getProfile()
		ui:notify(if current then current.name else "Nobody.", { duration = 2 })
	end)

	local rebuild = jobsTab:page("Rebuild")
	local builds = 0
	local function fill()
		builds += 1
		local top = rebuild:section("A page that rebuilds itself")
		top:label(`Built {builds} time{if builds == 1 then "" else "s"}.`)
		top:button("Rebuild this page", function()
			rebuild:clear(true)
			fill()
		end)
		top:button("Go to the Jobs page", function()
			jobs:open()
		end)
		top:label(if rebuild:isShowing() then "This page is on screen." else "This page was built off screen.")
	end
	fill()
end

do
	local look = ui:tab("Look"):page("Look")

	local themes = look:section("Themes")
	themes:label(`Themes: {table.concat(Veyra.themes, ", ")}. Pick one in Settings (the gear in the title bar).`)
	local function describe(colors)
		return `Accent #{colors.accent:ToHex()}, background #{colors.background:ToHex()}, text #{colors.text:ToHex()}`
	end
	local colorText = themes:label(describe(ui:getThemeColors()))
	ui:track(ui:onThemeChanged(function(colors)
		colorText:setText(describe(colors))
	end))

	local cost = look:section("Performance")
	local frameText = cost:label("Measuring...")
	ui:track(Veyra.onStats(function(stats)
		frameText:setText(`{string.format("%.3f", stats.average)} ms a frame on average, {stats.objects} GUI objects`)
	end))
	local seconds = 0
	local clock = cost:label("Open for 0 seconds.")
	look:track(task.spawn(function()
		while true do
			task.wait(1)
			seconds += 1
			clock:setText(`Open for {seconds} seconds.`)
		end
	end))
	cost:button("Read the stats once", function()
		local stats = Veyra.stats()
		ui:notify(`{stats.frames} frames, worst {string.format("%.3f", stats.worst)} ms`, { title = "Veyra.stats()" })
	end)

	local cleanup = look:section("Cleanup")
	local janitor = Veyra.newJanitor()
	janitor:give(player.CharacterAdded:Connect(function()
		ui:notify("Welcome back.", { duration = 2 })
	end))
	ui:onDestroy(function()
		janitor:destroy()
	end)
	cleanup:label("Everything the script made is cleaned up when the window unloads.")
	local second = nil
	cleanup:button("Open a second window that types with key presses", function()
		if second then
			second:Destroy()
		end
		second = Veyra.new({
			id = "VeyraShowcaseKeys",
			title = "Second window",
			subtitle = "typing = keys",
			folder = "Veyra/ShowcaseKeys",
			key = "RightAlt",
			theme = "Dusk",
			settings = false,
			open = false,
			typing = "keys",
		})
		second:tab("Typing"):input("Type here", "", nil, { placeholder = "Read from key presses" })
		ui:notify("Press Right Alt to open the second window.", { title = "Second window", duration = 6 })
		ui:onDestroy(function()
			second:Destroy()
		end)
	end, { description = "For games that watch for focused text boxes. Right Alt opens and closes it." })
	cleanup:button("Unload the showcase", function()
		ui:Destroy()
	end, { confirm = true })
end

ui:notify("Every control and option is in here. Have a look around.", { title = "Veyra Showcase", kind = "done" })
