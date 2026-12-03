# Veyra API Reference

The complete reference for Veyra, a UI library for Roblox executor scripts. It is written to be read by people and by AI assistants: every method, every option and every value is listed, with its type and default.

If you are an AI assistant writing a Veyra script, follow the [Rules for generated code](#rules-for-generated-code) at the end.

## Contents

- [Loading](#loading)
- [Object model](#object-model)
- [General behavior](#general-behavior)
- [Module](#module)
- [Window](#window)
- [Tab](#tab)
- [Page](#page)
- [Section](#section)
- [Controls](#controls)
- [Options shared by every control](#options-shared-by-every-control)
- [Methods shared by every control](#methods-shared-by-every-control)
- [get and set by control kind](#get-and-set-by-control-kind)
- [Linked keys](#linked-keys)
- [Progress cards](#progress-cards)
- [Statuses](#statuses)
- [Key prompts](#key-prompts)
- [Notifications](#notifications)
- [Profile strip](#profile-strip)
- [Theme colors](#theme-colors)
- [Janitor](#janitor)
- [Settings tab](#settings-tab)
- [Saved files](#saved-files)
- [Executor functions](#executor-functions)
- [Type definitions](#type-definitions)
- [Rules for generated code](#rules-for-generated-code)

## Loading

```lua
local Veyra = loadstring(game:HttpGet("https://raw.githubusercontent.com/Urvoge/Veyra/main/Veyra.lua"))()
```

The file returns the module table. Call `Veyra.new` in the same thread, while the script is loading, not inside `task.spawn`, `task.delay` or an event.

## Object model

```
Veyra (module)
 └─ Window            Veyra.new(options)
     └─ Tab           window:tab(name)
         └─ Page      tab:page(name)
             ├─ Section    page:section(name, opts)
             │    └─ Control    section:toggle(...), section:slider(...), ...
             └─ Page       page:submenu(text)   (a page that opens inside this one)
```

Shortcuts:
- `tab:section(...)`, `tab:toggle(...)` and every other control constructor on a tab go to the tab's own page. It is made on first use, shown first and named like the tab.
- `page:toggle(...)` and every other control constructor on a page go to the page's own section, which has no header. It is made on first use.
- `section:submenu(text)`, `page:submenu(text)` and `tab:submenu(text)` add a row that opens a new page, and return that page.

The page row (the second row of tabs) only shows once a tab has two or more pages.

## General behavior

- Every method is called with `:`. Only the module functions use `.`: `Veyra.new`, `Veyra.stats`, `Veyra.onStats` and `Veyra.newJanitor`.
- Setters such as `set`, `setText` and `setChoices` never fire callbacks. Callbacks fire only from the player's input.
- Callbacks run on their own thread, right after Veyra handles the input. An error in a callback never breaks Veyra.
- Wrong arguments, such as a missing name or a slider default that is not a number, raise an error that names the control.
- Calls on something already destroyed do nothing. This keeps an old copy of a re-run script harmless.
- Every public method is safe to call from any thread after `Veyra.new`. That includes hooked game callbacks.
- Veyra writes nothing to the console. Set `getgenv().VeyraDev = true` before loading to see its messages and callback errors.
- Re-running a script replaces the window with the same `id`, so nothing is duplicated.
- Every script using this file shares one runtime (one render loop and one GUI layer), kept in `getgenv().VeyraPublicRuntime`. When a newer version of Veyra loads, it replaces an older runtime, and the older version's windows close. An older version loaded after a newer one runs on a private runtime of its own: re-running that script can leave its earlier window open, and its `Veyra.stats` reads the newer runtime. The Veyra built into Corny's scripts uses a separate runtime and is never affected.

## Module

| Member | Returns | Description |
|---|---|---|
| `Veyra.new(options?)` | `Window` | Creates a window. See the options below. |
| `Veyra.stats()` | `Stats` | Veyra's own frame cost over the last second. |
| `Veyra.onStats(fn)` | `stop: () -> ()` | Calls `fn(stats)` once a second. Call `stop()` to end it. Needs a window first; before one it does nothing. |
| `Veyra.newJanitor()` | `Janitor` | A cleanup helper, see [Janitor](#janitor). |
| `Veyra.themes` | `{ string }` | `{ "Midnight", "Abyss", "Dusk", "Graphite" }`, frozen. |
| `Veyra.VERSION` | `number` | `21` |
| `Veyra.BUILD` | `number` | `21` |

The module table is frozen.

### Window options (`Veyra.new`)

| Option | Type | Default | Description |
|---|---|---|---|
| `id` | `string` | `"Veyra"` | A live window with the same id is replaced. |
| `title` | `string` | `"Veyra"` | Shown in bold in the title bar. |
| `subtitle` | `string` | `""` | Shown in grey after the title. |
| `folder` | `string` | `"Veyra/<id>"` | Where every file of this window goes, in the executor's workspace. |
| `key` | `string` | `"RightControl"` | The key that opens and closes the window, as a `KeyCode` name. A key the player saved in Settings wins. |
| `open` | `boolean` | `true` | Whether it opens at once. |
| `settings` | `boolean` | `true` | `false` removes the Settings tab and its gear button. |
| `theme` | `string` | `"Midnight"` | The default theme, one of `Veyra.themes`. A theme the player saved wins. |
| `typing` | `"box"` or `"keys"` | `"box"` | How text fields read typing: `"box"` uses a hidden TextBox (paste and phone keyboards work), `"keys"` reads key presses and never focuses a TextBox, for games that detect one. |

### Stats

`{ frames: number, average: number, worst: number, commands: number, objects: number, tweens: number, renderer: string, font: string }`. `average` and `worst` are in milliseconds.

## Window

| Method | Returns | Description |
|---|---|---|
| `window:tab(name)` | `Tab` | Adds a tab. A tab with the same name is replaced. The name is required. |
| `window:getTab(name)` | `Tab?` | The tab with this name, or nil. |
| `window:open()` | | Opens the window. |
| `window:close()` | | Closes it. A small panel in the corner shows the name and the open key; clicking or tapping it opens the window. |
| `window:toggle()` | | Opens or closes it. |
| `window:isOpen()` | `boolean` | |
| `window:setTitle(title, subtitle?)` | | Changes the title bar's text. |
| `window:getKey()` | `Enum.KeyCode?` | The current open key, including one saved from Settings. nil when the player cleared it. |
| `window:notify(text, opts?)` | | Shows a notification, see [Notifications](#notifications). |
| `window:setProfile(profile?)` | | Shows the profile strip, see [Profile strip](#profile-strip). nil removes it. |
| `window:getProfile()` | `Profile?` | A copy of the current profile. |
| `window:getThemeColors()` | `{ [string]: Color3 }` | A copy of the colors in use, see [Theme colors](#theme-colors). |
| Search | | The magnifier in the title bar searches the window's controls, pages, sections and grid cards by name and shows up to 150 matches. Labels, separators and hidden rows are skipped. There is no method for it. |
| `window:onThemeChanged(fn)` | `disconnect: () -> ()` | Calls `fn(colors)` whenever the theme, the accent or a theme color changes. |
| `window:onDestroy(fn)` | | Runs `fn` when the window is destroyed. |
| `window:track(item)` | | Cleans `item` up with the window. `item` may be a function, an RBXScriptConnection, an Instance, a thread, or anything with `Disconnect`, `Destroy` or `Remove`. |
| `window:Destroy()` | | Unloads the window. The last window also unloads Veyra's loop and GUI. |

## Tab

| Method | Returns | Description |
|---|---|---|
| `tab:page(name)` | `Page` | Adds a page to the tab's page row. A page with the same name is replaced. |
| `tab:section(name?, opts?)` | `Section` | A section on the tab's own page. |
| `tab:<control>(...)` | `Control` | Any control constructor, on the tab's own page. |
| `tab:submenu(text, opts?)` | `Page` | A submenu row on the tab's own page. |
| `tab:Destroy()` | | Removes the tab and everything in it. |

Tabs have no `onDestroy` or `track`. Use the window's or a page's.

## Page

| Method | Returns | Description |
|---|---|---|
| `page:section(name?, opts?)` | `Section` | Adds a section. Without a name it has no header. See section options below. |
| `page:<control>(...)` | `Control` | Any control constructor, on the page's own headerless section. |
| `page:submenu(text, opts?)` | `Page` | A row that opens a page inside this one. A path row and a back arrow show; a right click also goes back. |
| `page:setTitle(text)` | | The name shown on the page row and in the path. |
| `page:open()` | | Opens the window on this page, including its tab and any submenus leading to it. |
| `page:isShowing()` | `boolean` | True while the window is open and this page is the one on screen. False while the search is open. |
| `page:clear(keepScroll?)` | | Destroys every section and control, so the page can be rebuilt. Its cleanups, cards, statuses and prompts stay. `keepScroll = true` keeps the scroll position. |
| `page:onDestroy(fn)` | | Runs `fn` when the page is replaced, removed or the window unloads. |
| `page:track(item)` | | Cleans `item` up with the page. Same item kinds as `window:track`. |
| `page:task(title, opts?)` | `Task` | A progress card, see [Progress cards](#progress-cards). |
| `page:status(id, text?, color?)` | | A status on the corner panel, see [Statuses](#statuses). |
| `page:prompt(id, spec)` | | A key prompt, see [Key prompts](#key-prompts). |
| `page:hidePrompt(id)` | | Hides a key prompt this page showed. |
| `page:Destroy()` | | Removes the page and everything in it. |

### Section options (`page:section(name, opts)`)

| Option | Type | Default | Description |
|---|---|---|---|
| `collapsible` | `boolean` | `true` | `false`: the player cannot fold this section. |
| `collapsed` | `boolean` | `false` | Starts folded. What the player chose last time wins. |

Any section with a header can be folded by clicking its name, and the choice is saved.

## Section

| Method | Returns | Description |
|---|---|---|
| `section:<control>(...)` | `Control` | Any control constructor. |
| `section:submenu(text, opts?)` | `Page` | A submenu row. |
| `section:setName(text?)` | | Changes the header. nil or `""` removes the header (the rows stay). |
| `section:setVisible(on)` | | Shows or hides the whole section. |
| `section:setCollapsed(on)` | | Folds or unfolds it from the script. This is not saved as the player's choice, and does nothing on a section without a header. |
| `section:isCollapsed()` | `boolean` | |
| `section:Destroy()` | | Removes the section and its rows. |

On a wide window (600 px of content or more), sections flow into two columns.

## Controls

Every constructor exists on a section, a page and a tab, and returns a `Control`. `opts` is always optional. The callback is always optional: pass `nil` to leave it out and still give `opts`.

### label

`label(text, opts?)` - Plain text that wraps by words. No callback.

| Option | Type | Description |
|---|---|---|
| `runs` | `{ { text: string, color: Color3? } }` | The text in pieces, each in its own color. A piece without a color uses the label's. The label's text becomes the pieces joined, and `text` is ignored. |

### separator

`separator(text?, opts?)` - A quiet line that splits a section's rows, with an optional small name before it. No callback.

### button

`button(text, callback?, opts?)` - Callback: `()`.

| Option | Type | Description |
|---|---|---|
| `confirm` | `boolean` or `string` | The player must press twice within 3 seconds. A string replaces the "Press again to confirm" text. |
| `key` | `string` or `Enum.KeyCode` | A key that presses it, see [Linked keys](#linked-keys). |
| `onKey` | `(key: Enum.KeyCode?) -> ()` | Called when the player changes the key with the key chip. With it, the chip shows even without a key. |
| `busy` | `boolean` | While the callback runs, a line slides under the button and further presses wait. |
| `done` | `string` | Once the callback returns, the button shows this word with a check for a moment. |

### toggle

`toggle(text, default?, callback?, opts?)` - A switch. `default`: `boolean`, `false`. Callback: `(on: boolean)`.

| Option | Type | Description |
|---|---|---|
| `key` | `string` or `Enum.KeyCode` | A key that flips it. |
| `onKey` | `(key: Enum.KeyCode?) -> ()` | As on a button. |

### slider

`slider(text, default, callback?, opts?)` - `default` is required and must be a number. Callback: `(value: number)`, for every change including each step of a drag. The player can click the number to type a value.

| Option | Type | Default | Description |
|---|---|---|---|
| `min` | `number` | `0` | |
| `max` | `number` | `100` | |
| `step` | `number` | `1` | Values snap to the step and clamp to the range. |
| `prefix` | `string` | | Shown before the number, for example `"$"`. Display only. |
| `suffix` | `string` | | Shown after the number, for example `"%"` or `" studs"`. Display only. |
| `format` | `(value: number) -> string` | | Formats the shown number. If it fails, the plain number is shown. |

### rangeslider

`rangeslider(text, low, high, callback?, opts?)` - Two handles on one bar. Callback: `(low: number, high: number)`. The same `opts` as a slider. The handles may meet but never cross.

### dropdown

`dropdown(text, choices, default, callback?, opts?)` - Picks one choice. Callback: `(value: any, text: string)`, whenever the player picks a choice, even the one already picked.

`choices` is a list of strings, or of tables `{ text: string, value: any?, dim: boolean?, description: string? }`:
- `value` is what `get` and the callback return; without one it is the text.
- `dim = true` shows the choice grey, but it can still be picked.
- `description` shows at the bottom of the open list while the pointer is on the choice, and under the row once it is picked.

`default` is matched against values, then texts. Without a match the first choice is picked, unless `opts.placeholder` is set; then nothing is picked.

| Option | Type | Description |
|---|---|---|
| `search` | `boolean` | Adds a search row at the top of the open list. |
| `placeholder` | `string` | Shown in grey while nothing is picked. `get()` is then nil. |
| `emptyText` | `string` | What the open list says with no choices. Default `"Nothing here"`. |
| `onHighlight` | `(value: any, choice: { text, value, dim, description }?) -> ()` | The choice under the pointer in the open list; `nil, nil` when there is none. Not on touch screens. |

### multidropdown

`multidropdown(text, choices, default?, callback?, opts?)` - Picks several choices. Callback: `(values: { any }, texts: { string })`, in the order of the choices. The list stays open while the player clicks, and has a Clear button.

`default`: a list of values or texts, a single one, or nil. `choices`, `search`, `placeholder`, `emptyText` and `onHighlight` are as on a dropdown.

| Option | Type | Description |
|---|---|---|
| `limit` | `number` | How many may be picked at once. |

### keybind

`keybind(text, default?, callback?, opts?)` - Lets the player choose a key. `default`: `"F"` or `Enum.KeyCode.F`. Callback: `(key: Enum.KeyCode?)` when the key changes. nil means the key was cleared.

The player clicks the row, then presses a key. Delete clears it and Escape cancels. If another row already uses the key, Veyra asks before moving it.

| Option | Type | Description |
|---|---|---|
| `onPress` | `() -> ()` | Runs when the player presses the bound key in game. Can also be set with `control:onPress(fn)`. |

### colorpicker

`colorpicker(text, default?, callback?, opts?)` - `default`: `Color3`, white. Callback: `(color: Color3)` as it changes. Clicking the row unfolds a saturation and brightness field, a hue bar, and hex, R, G and B boxes.

### input

`input(text, default?, callback?, opts?)` - A text field. `default`: `string`, `""`. Callback: `(text: string)` when typing ends with Enter or a click away, and the text changed. Escape drops the edit. Text only; there is no number field.

| Option | Type | Default | Description |
|---|---|---|---|
| `placeholder` | `string` | | Shown while the field is empty. |
| `maxLength` | `number` | `60` | The longest text allowed. Any size works, even megabytes. |
| `paste` | `boolean` | `false` | Raises the default length to 400, for codes. |

### submenu

`submenu(text, opts?)` - A row that opens a new page inside the current one. Returns that `Page`. No callback.

### grid

`grid(text, cards, callback?, opts?)` - Cards with pictures, as many to a row as fit. Callback: `(key: any, card: Card)`, a copy of the clicked card. Without a callback the cards only show. Only the rows in view are drawn, so thousands of cards are fine.

A card is `{ key: any?, title: string, detail: string?, note: string?, image: (string | { Layer })?, dim: boolean? }`:
- `key`: what the callback gets. Without one it is the title.
- `detail`: a number line under the title. A change fades in place.
- `note`: a quiet third line.
- `image`: a Content id, or a list of layers (see below). Without one, the title's first letter is shown. A card draws its first two layers.
- `dim = true`: greys the card out.

A layer is `{ image: string, rectOffset: Vector2?, rectSize: Vector2?, color: Color3?, scale: number?, pixel: boolean?, position: (Vector2 | { x, y })?, size: (Vector2 | { x, y })?, transparency: number? }`:
- `rectOffset` and `rectSize` cut one cell from a sprite sheet, in the image's pixels.
- `color` tints the layer.
- `scale`: its size as a fraction of the picture's square. Default 1.
- `pixel = false` smooths the image. Pixel-perfect is the default.
- `position` and `size` place the layer on the picture's square, as fractions from the top left. They are used instead of centring.
- `transparency`: 0 to 1. Default 0.

| Option | Type | Default | Description |
|---|---|---|---|
| `cardWidth` | `number` | `92` (`104` on touch) | The narrowest a card may get, 60 to 240. |
| `emptyText` | `string` | `"Nothing here"` | Shown when there are no cards. |

`grid:setCards(cards)` replaces the cards and never fires the callback. `set` does the same. Cards that keep their key keep their place.

### tilepicker

`tilepicker(text, default?, callback?, opts?)` - A square grid of cells around a middle cell. Callback: `(cells: { { dx, dy } })` whenever a cell is picked or unpicked: every picked cell, row by row from the top left. `dx` goes right and `dy` goes down from the middle. The middle cell is never picked. `default`: the cells picked at first.

| Option | Type | Default | Description |
|---|---|---|---|
| `size` | `number` | `5` | Cells across and down. Odd, from 3 to 9. |
| `picture` | `string` or `{ Layer }` | | What the middle cell shows, as a grid card's `image`. Up to 16 layers. |
| `blocked` | `{ { dx, dy } }` | | Cells that are greyed out and can never be picked. |
| `blockedReason` | `string` | | Shown when the player presses a blocked cell. |

`tilepicker:setPicture(picture?)` changes the middle cell's picture. `tilepicker:setBlocked(cells?)` changes the blocked cells; a picked cell that becomes blocked is unpicked. Neither fires the callback.

## Options shared by every control

| Option | Type | Description |
|---|---|---|
| `description` | `string` | A small second line that opens under the row's name while the pointer is on it, or when a finger holds it for 0.4 s. Labels and separators show none. |
| `enabled` | `boolean` | `false` greys the row out. A click says why. |
| `reason` | `string` | Why the row is disabled. Shown instead of the description. |
| `visible` | `boolean` | `false` hides the row. |
| `color` | `Color3` | The row's text color. |
| `id` | `string` | Kept on the control. Veyra does not use it yet. |

## Methods shared by every control

| Method | Description |
|---|---|
| `control:get()` | The current value, see the table below. |
| `control:getText()` | What the row shows. |
| `control:set(value)` | Sets the value. Never fires the callback. Takes what `get` returns, so values can be saved and put back. |
| `control:setText(text)` | The row's name, or a label's text. |
| `control:setDescription(text?)` | Changes the description; nil removes it. |
| `control:setVisible(on)` | Shows or hides the row. The rows around it glide to their places. |
| `control:setEnabled(on, reason?)` | Enables or greys out the row. |
| `control:setColor(color?)` | The text color; nil returns to the theme's. |
| `control:onChange(callback?)` | Replaces the callback; nil removes it. |
| `control:flash(text?, kind?)` | Brief feedback. `kind = "done"` (the default): a button shows `text` (or "Done") with a check, and other rows tint green. `kind = "error"`: the row tints red for a moment. Never raises an error. |
| `control:Destroy()` | Removes the row. A submenu's page goes with it. |

Methods only for some kinds (any other kind raises an error, except `getKey`, which returns nil):

| Method | Kinds | Description |
|---|---|---|
| `setRange(min, max, step?)` | slider, rangeslider | New range; the values snap again. |
| `setChoices(choices)` | dropdown, multidropdown | New choices. The pick is kept if it is still a choice. An open list updates in place. |
| `setKey(key?)` | button, toggle | Sets or clears the linked key. Does not call `onKey`. |
| `getKey()` | button, toggle | `Enum.KeyCode?` |
| `onPress(fn?)` | keybind | Runs when its key is pressed in game. |
| `setRuns(runs?)` | label | New colored pieces. nil or `{}` returns to plain text. |
| `setCards(cards)` | grid | New cards. |
| `setPicture(picture?)` | tilepicker | New middle picture. |
| `setBlocked(cells?)` | tilepicker | New blocked cells. |

## get and set by control kind

| Kind | `get()` | `getText()` | `set(value)` takes |
|---|---|---|---|
| label, separator, button, submenu | its text | its text | text |
| toggle | `boolean` | its name | `boolean` |
| slider | `number` | the shown number, formatted | a number (snapped and clamped) |
| rangeslider | `{ low: number, high: number }` | `"100 - 500 studs"` | `{ low = , high = }` or `{ low, high }` |
| dropdown | the picked value, or nil | the picked text, or `""` | a value or a text; nil clears the pick |
| multidropdown | `{ any }`, the picked values | what the field says | a list of values or texts, or one; nil or `{}` clears |
| keybind | `Enum.KeyCode?` | the key's name, or `"None"` | `"F"`, `Enum.KeyCode.F` or nil |
| colorpicker | `Color3` | `"#rrggbb"` | a `Color3` |
| input | `string` | its text | anything (passed through `tostring`) |
| grid | copies of the cards | its name | a list of cards |
| tilepicker | `{ { dx, dy } }` | `"None"` or `"3 Selected"` | a list of cells; nil or `{}` clears |

## Linked keys

A button or toggle with `opts.key` shows the key as a small chip on the right. Pressing the key works the row exactly like a click: a toggle flips, a confirm button needs two presses.

- The player can click the chip to choose another key, or press Delete to clear it.
- If the row is not on screen, a notification says what happened, such as "Infinite jump: On".
- The key still reaches the game, unless the pointer is over an open window.
- Nothing runs while the player is typing in Veyra or in a game text box.
- Disabled and hidden rows ignore their key. Two rows with the same key both run.
- The window's open key cannot be used for a row.

## Progress cards

`page:task(title, opts?) -> Task` shows a card in the bottom right corner, whether the window is open or closed. It shows the title, a phase, a progress bar, the count, the time taken and the time left, and a detail line.

| Option | Type | Description |
|---|---|---|
| `total` | `number` | The number of steps. 0 or none means the length is unknown, and a segment slides along the bar. |
| `onStop` | `() -> ()` | Adds a Stop button. Pressing it calls `onStop` once. |

| Task method | Description |
|---|---|
| `task:set({ title?, phase?, detail?, done?, total? })` | Changes any of these. |
| `task:step(n?)` | Adds `n` (default 1) to `done`. |
| `task:finish(message?, ok?)` | Ends the task: "Done" in green, or "Failed" in red with `ok = false`. `message` replaces the phase. The card stays 6 seconds, then fades. |
| `task:isStopped()` | `boolean`: Stop was pressed. Check it inside the job's loop. |
| `task:Destroy()` | Removes the card now. |

## Statuses

`page:status(id, text?, color?)` puts a small dot and a short text on the corner panel that shows while the window is closed. `color` defaults to the theme's green. Calling it again with the same `id` updates it, from any page. `text = nil` removes it, but only from the page that set it.

## Key prompts

`page:prompt(id, spec)` shows a key-hint panel at the bottom middle of the screen. Calling it again with the same `id` updates it in place, and several ids stack upward.

`spec = { title: string?, lines: { string }?, keys: { { key: string, text: string, callback: (() -> ())? } } }`. `keys` is required; use `{}` for none. A key chip with a callback can be clicked or tapped. The rest of the panel lets clicks through to the game.

`page:hidePrompt(id)` hides it.

## Notifications

`window:notify(text, opts?)` shows a card in the bottom right corner. It holds up to three lines of text and five cards at most; the oldest goes first. A click dismisses it.

| Option | Type | Default | Description |
|---|---|---|---|
| `title` | `string` | | A bold title line. |
| `kind` | `"info"`, `"warning"`, `"error"` or `"done"` | `"info"` | The color of its edge and time bar. |
| `duration` | `number` | `4` | Seconds, at least 1. |

## Profile strip

`window:setProfile(profile?)` shows a strip at the bottom of the window. nil removes it.

| Field | Type | Description |
|---|---|---|
| `name` | `string` | Required. |
| `picture` | `string` | A Content id such as `rbxthumb://type=AvatarHeadShot&id=<userId>&w=150&h=150`, or a web link to a PNG image, which Veyra downloads once and saves. `.webp` and `.gif` in a link are changed to `.png`, which suits Discord avatar links. Other formats show the first letter. A web picture needs `request`, `writefile` and `getcustomasset`. Without one, the first letter shows. |
| `endsAt` | `number` | A Unix time (`os.time()` scale). The strip shows the time left until then. |

## Theme colors

`window:getThemeColors()` returns a copy of the colors in use, keyed by: `background`, `bar`, `barTop`, `line`, `rowLine`, `text`, `subtext`, `disabled`, `placeholder`, `accent`, `onAccent`, `field`, `fieldBorder`, `hover`, `press`, `active`, `outline`, `track`, `off`, `warn`, `bad`, `good`, `surface`, `surfaceTop`, `panelLine`, `edge`, `popup` and `popupLine`. Use them to match things you draw yourself.

`window:onThemeChanged(fn)` calls `fn(colors)` after every change, and returns a function that disconnects it.

Themes:

| Theme | Background | Accent |
|---|---|---|
| Midnight (default) | `#0a111e` | `#00d9b0` teal |
| Abyss | `#05080f` | `#00d9b0` teal |
| Dusk | `#10121e` | `#9b87f5` violet |
| Graphite | `#111317` | `#1fb4f0` cyan |

## Janitor

`Veyra.newJanitor()` returns `{ give: (self, item) -> boolean, destroy: (self) -> () }`. `give` takes a function, a connection, an Instance, a thread, or anything with `Disconnect`, `Destroy` or `Remove`; `destroy` cleans them all up.

## Settings tab

Every window has a Settings tab, opened with the gear in the title bar. `settings = false` removes it. It holds:

- **Look:** Theme, Accent (Theme, which uses the theme's own accent and is the default, then Teal, Cyan, Orange, Yellow, Violet, Green, Red, White), Density (Compact, Balanced, Spacious), Window (Solid, See-through), and every theme color with its own picker. A custom theme can be copied and loaded as a code, or saved under a name.
- **Behavior:** Reduce motion, Scrolling (Smooth, Row by row), Scroll speed, Touch layout (Auto, On, Off).
- **Keys:** the open key.
- **Window:** Reset position and size, and Unload.
- **About:** the version and build.

The player's choices are saved and come back next time.

## Saved files

Every file goes in the window's `folder`, by default `Veyra/<id>`, in the executor's workspace:

| File | Contents |
|---|---|
| `<folder>/settings.json` | Theme, accent, density, keys, window position and size, and folded sections. |
| `<folder>/themes/<name>.txt` | Themes the player saved. |
| `<folder>/themes/import.txt` | Read by "Load from file": a theme code the player puts there. |
| `<folder>/icons/*.png` | Icons Veyra makes once. They go in the folder of the first Veyra window opened in the session, which can belong to another script. |

## Executor functions

| Function | Needed for |
|---|---|
| `getgenv` | Required. |
| `gethui` | Hides the GUI from the game. Without it, Veyra uses CoreGui. |
| `readfile`, `writefile`, `isfile`, `isfolder`, `makefolder` | Saving and loading settings and themes. Without `isfile`, saved settings are not loaded. |
| `listfiles` | Listing saved themes. |
| `getcustomasset` | Icons, the color picker's pictures and the round profile picture. |
| `request` | Profile pictures from a PNG web link (with `writefile` and `getcustomasset`). |
| `setclipboard` | Copying a theme code. |
| `setthreadidentity`, `iswindowactive` | Used when available; Veyra runs without them. |

## Type definitions

For `--!strict` scripts, paste these types and cast the loaded module: `local Veyra = (loadstring(source)() :: any) :: VeyraModule`.

```lua
type VeyraChoice = string | { text: string, value: any?, dim: boolean?, description: string? }

type VeyraLabelRun = { text: string, color: Color3? }

type VeyraGridLayer = {
	image: string,
	rectOffset: Vector2?,
	rectSize: Vector2?,
	color: Color3?,
	scale: number?,
	pixel: boolean?,
	position: (Vector2 | { number })?,
	size: (Vector2 | { number })?,
	transparency: number?,
}

type VeyraTile = { number }

type VeyraGridCard = {
	key: any,
	title: string,
	detail: string?,
	note: string?,
	image: (string | { VeyraGridLayer })?,
	dim: boolean?,
}

type VeyraPicked = { text: string, value: any, dim: boolean?, description: string? }

type VeyraWindowOptions = {
	id: string?,
	title: string?,
	subtitle: string?,
	folder: string?,
	key: string?,
	open: boolean?,
	settings: boolean?,
	theme: string?,
	typing: ("box" | "keys")?,
}

type VeyraControlOptions = {
	description: string?,
	id: string?,
	enabled: boolean?,
	reason: string?,
	visible: boolean?,
	color: Color3?,
	confirm: (boolean | string)?,
	min: number?,
	max: number?,
	step: number?,
	format: ((value: number) -> string)?,
	prefix: string?,
	suffix: string?,
	limit: number?,
	runs: { VeyraLabelRun }?,
	cardWidth: number?,
	size: number?,
	picture: (string | { VeyraGridLayer })?,
	blocked: { VeyraTile }?,
	blockedReason: string?,
	search: boolean?,
	placeholder: string?,
	emptyText: string?,
	onHighlight: ((value: any, choice: VeyraPicked?) -> ())?,
	paste: boolean?,
	maxLength: number?,
	key: (string | Enum.KeyCode)?,
	onKey: ((key: Enum.KeyCode?) -> ())?,
	busy: boolean?,
	done: string?,
	onPress: (() -> ())?,
}

type VeyraSectionOptions = {
	collapsible: boolean?,
	collapsed: boolean?,
}

type VeyraNotifyOptions = {
	title: string?,
	kind: ("info" | "warning" | "error" | "done")?,
	duration: number?,
}

type VeyraProfile = {
	name: string,
	picture: string?,
	endsAt: number?,
}

type VeyraTaskOptions = {
	total: number?,
	onStop: (() -> ())?,
}

type VeyraTaskUpdate = {
	title: string?,
	phase: string?,
	detail: string?,
	done: number?,
	total: number?,
}

type VeyraPromptKey = { key: string, text: string, callback: (() -> ())? }

type VeyraPrompt = { title: string?, lines: { string }?, keys: { VeyraPromptKey } }

type VeyraStats = {
	frames: number,
	average: number,
	worst: number,
	commands: number,
	objects: number,
	tweens: number,
	renderer: string,
	font: string,
}

type VeyraJanitor = {
	give: (self: VeyraJanitor, item: unknown) -> boolean,
	destroy: (self: VeyraJanitor) -> (),
}

type VeyraTask = {
	set: (self: VeyraTask, fields: VeyraTaskUpdate) -> (),
	step: (self: VeyraTask, n: number?) -> (),
	finish: (self: VeyraTask, message: string?, ok: boolean?) -> (),
	isStopped: (self: VeyraTask) -> boolean,
	Destroy: (self: VeyraTask) -> (),
}

type VeyraControl = {
	get: (self: VeyraControl) -> any,
	getText: (self: VeyraControl) -> string,
	set: (self: VeyraControl, value: any) -> (),
	setText: (self: VeyraControl, text: string) -> (),
	setDescription: (self: VeyraControl, text: string?) -> (),
	setVisible: (self: VeyraControl, on: boolean) -> (),
	setEnabled: (self: VeyraControl, on: boolean, reason: string?) -> (),
	setColor: (self: VeyraControl, color: Color3?) -> (),
	onChange: (self: VeyraControl, callback: ((...any) -> ())?) -> (),
	flash: (self: VeyraControl, text: string?, kind: ("done" | "error")?) -> (),
	setRange: (self: VeyraControl, min: number, max: number, step: number?) -> (),
	setChoices: (self: VeyraControl, choices: { any }) -> (),
	setRuns: (self: VeyraControl, runs: { VeyraLabelRun }?) -> (),
	setCards: (self: VeyraControl, cards: { VeyraGridCard }) -> (),
	setPicture: (self: VeyraControl, picture: (string | { VeyraGridLayer })?) -> (),
	setBlocked: (self: VeyraControl, cells: { VeyraTile }?) -> (),
	setKey: (self: VeyraControl, key: (string | Enum.KeyCode)?) -> (),
	getKey: (self: VeyraControl) -> Enum.KeyCode?,
	onPress: (self: VeyraControl, fn: (() -> ())?) -> (),
	Destroy: (self: VeyraControl) -> (),
}

type VeyraSection = {
	label: (self: VeyraSection, text: string, opts: VeyraControlOptions?) -> VeyraControl,
	grid: (
		self: VeyraSection,
		text: string,
		cards: { VeyraGridCard },
		callback: ((key: any, card: VeyraGridCard) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	tilepicker: (
		self: VeyraSection,
		text: string,
		default: { VeyraTile }?,
		callback: ((cells: { VeyraTile }) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	separator: (self: VeyraSection, text: string?, opts: VeyraControlOptions?) -> VeyraControl,
	button: (
		self: VeyraSection,
		text: string,
		callback: (() -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	toggle: (
		self: VeyraSection,
		text: string,
		default: boolean?,
		callback: ((on: boolean) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	slider: (
		self: VeyraSection,
		text: string,
		default: number,
		callback: ((value: number) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	rangeslider: (
		self: VeyraSection,
		text: string,
		low: number,
		high: number,
		callback: ((low: number, high: number) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	dropdown: (
		self: VeyraSection,
		text: string,
		choices: { any },
		default: any,
		callback: ((value: any, text: string) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	multidropdown: (
		self: VeyraSection,
		text: string,
		choices: { any },
		default: any,
		callback: ((values: { any }, texts: { string }) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	keybind: (
		self: VeyraSection,
		text: string,
		default: (string | Enum.KeyCode)?,
		callback: ((key: Enum.KeyCode?) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	colorpicker: (
		self: VeyraSection,
		text: string,
		default: Color3?,
		callback: ((color: Color3) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	input: (
		self: VeyraSection,
		text: string,
		default: string?,
		callback: ((text: string) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	submenu: (self: VeyraSection, text: string, opts: VeyraControlOptions?) -> VeyraPage,
	setName: (self: VeyraSection, text: string?) -> (),
	setVisible: (self: VeyraSection, on: boolean) -> (),
	setCollapsed: (self: VeyraSection, on: boolean) -> (),
	isCollapsed: (self: VeyraSection) -> boolean,
	Destroy: (self: VeyraSection) -> (),
}

type VeyraPage = {
	section: (self: VeyraPage, name: string?, opts: VeyraSectionOptions?) -> VeyraSection,
	label: (self: VeyraPage, text: string, opts: VeyraControlOptions?) -> VeyraControl,
	grid: (
		self: VeyraPage,
		text: string,
		cards: { VeyraGridCard },
		callback: ((key: any, card: VeyraGridCard) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	tilepicker: (
		self: VeyraPage,
		text: string,
		default: { VeyraTile }?,
		callback: ((cells: { VeyraTile }) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	separator: (self: VeyraPage, text: string?, opts: VeyraControlOptions?) -> VeyraControl,
	button: (
		self: VeyraPage,
		text: string,
		callback: (() -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	toggle: (
		self: VeyraPage,
		text: string,
		default: boolean?,
		callback: ((on: boolean) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	slider: (
		self: VeyraPage,
		text: string,
		default: number,
		callback: ((value: number) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	rangeslider: (
		self: VeyraPage,
		text: string,
		low: number,
		high: number,
		callback: ((low: number, high: number) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	dropdown: (
		self: VeyraPage,
		text: string,
		choices: { any },
		default: any,
		callback: ((value: any, text: string) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	multidropdown: (
		self: VeyraPage,
		text: string,
		choices: { any },
		default: any,
		callback: ((values: { any }, texts: { string }) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	keybind: (
		self: VeyraPage,
		text: string,
		default: (string | Enum.KeyCode)?,
		callback: ((key: Enum.KeyCode?) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	colorpicker: (
		self: VeyraPage,
		text: string,
		default: Color3?,
		callback: ((color: Color3) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	input: (
		self: VeyraPage,
		text: string,
		default: string?,
		callback: ((text: string) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	submenu: (self: VeyraPage, text: string, opts: VeyraControlOptions?) -> VeyraPage,
	setTitle: (self: VeyraPage, text: string) -> (),
	onDestroy: (self: VeyraPage, fn: () -> ()) -> (),
	track: (self: VeyraPage, item: unknown) -> (),
	clear: (self: VeyraPage, keepScroll: boolean?) -> (),
	task: (self: VeyraPage, title: string, opts: VeyraTaskOptions?) -> VeyraTask,
	status: (self: VeyraPage, id: string, text: string?, color: Color3?) -> (),
	prompt: (self: VeyraPage, id: string, spec: VeyraPrompt) -> (),
	hidePrompt: (self: VeyraPage, id: string) -> (),
	isShowing: (self: VeyraPage) -> boolean,
	open: (self: VeyraPage) -> (),
	Destroy: (self: VeyraPage) -> (),
}

type VeyraTab = {
	page: (self: VeyraTab, name: string) -> VeyraPage,
	section: (self: VeyraTab, name: string?, opts: VeyraSectionOptions?) -> VeyraSection,
	label: (self: VeyraTab, text: string, opts: VeyraControlOptions?) -> VeyraControl,
	grid: (
		self: VeyraTab,
		text: string,
		cards: { VeyraGridCard },
		callback: ((key: any, card: VeyraGridCard) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	tilepicker: (
		self: VeyraTab,
		text: string,
		default: { VeyraTile }?,
		callback: ((cells: { VeyraTile }) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	separator: (self: VeyraTab, text: string?, opts: VeyraControlOptions?) -> VeyraControl,
	button: (
		self: VeyraTab,
		text: string,
		callback: (() -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	toggle: (
		self: VeyraTab,
		text: string,
		default: boolean?,
		callback: ((on: boolean) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	slider: (
		self: VeyraTab,
		text: string,
		default: number,
		callback: ((value: number) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	rangeslider: (
		self: VeyraTab,
		text: string,
		low: number,
		high: number,
		callback: ((low: number, high: number) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	dropdown: (
		self: VeyraTab,
		text: string,
		choices: { any },
		default: any,
		callback: ((value: any, text: string) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	multidropdown: (
		self: VeyraTab,
		text: string,
		choices: { any },
		default: any,
		callback: ((values: { any }, texts: { string }) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	keybind: (
		self: VeyraTab,
		text: string,
		default: (string | Enum.KeyCode)?,
		callback: ((key: Enum.KeyCode?) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	colorpicker: (
		self: VeyraTab,
		text: string,
		default: Color3?,
		callback: ((color: Color3) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	input: (
		self: VeyraTab,
		text: string,
		default: string?,
		callback: ((text: string) -> ())?,
		opts: VeyraControlOptions?
	) -> VeyraControl,
	submenu: (self: VeyraTab, text: string, opts: VeyraControlOptions?) -> VeyraPage,
	Destroy: (self: VeyraTab) -> (),
}

type VeyraWindow = {
	tab: (self: VeyraWindow, name: string) -> VeyraTab,
	getTab: (self: VeyraWindow, name: string) -> VeyraTab?,
	open: (self: VeyraWindow) -> (),
	close: (self: VeyraWindow) -> (),
	toggle: (self: VeyraWindow) -> (),
	isOpen: (self: VeyraWindow) -> boolean,
	getKey: (self: VeyraWindow) -> Enum.KeyCode?,
	setTitle: (self: VeyraWindow, title: string, subtitle: string?) -> (),
	notify: (self: VeyraWindow, text: string, opts: VeyraNotifyOptions?) -> (),
	setProfile: (self: VeyraWindow, profile: VeyraProfile?) -> (),
	getProfile: (self: VeyraWindow) -> VeyraProfile?,
	getThemeColors: (self: VeyraWindow) -> { [string]: Color3 },
	onThemeChanged: (self: VeyraWindow, fn: (colors: { [string]: Color3 }) -> ()) -> () -> (),
	onDestroy: (self: VeyraWindow, fn: () -> ()) -> (),
	track: (self: VeyraWindow, item: unknown) -> (),
	Destroy: (self: VeyraWindow) -> (),
}

type VeyraModule = {
	VERSION: number,
	BUILD: number,
	themes: { string },
	new: (options: VeyraWindowOptions?) -> VeyraWindow,
	stats: () -> VeyraStats,
	onStats: (fn: (stats: VeyraStats) -> ()) -> () -> (),
	newJanitor: () -> VeyraJanitor,
}
```

## Rules for generated code

1. Load Veyra with the line in [Loading](#loading), and call `Veyra.new` straight after, in the main thread, never inside `task.spawn`, `task.delay` or an event.
2. Use `:` for every method, and `.` only for `Veyra.new`, `Veyra.stats`, `Veyra.onStats` and `Veyra.newJanitor`.
3. Use only the names in this file. There are no other controls: for example there is no `textbox`, `paragraph`, `colorwheel` or `notification` method. Use `input`, `label`, `colorpicker` and `window:notify`.
4. Control names are lowercase: `rangeslider`, `multidropdown`, `colorpicker`, `tilepicker`, `keybind`.
5. Positional arguments come before `opts`. A slider's `default` is required. When a callback is not needed but `opts` is, pass `nil` for the callback.
6. Setters never fire callbacks. After calling `set`, update anything that depends on the value yourself.
7. Give each script its own `id` in `Veyra.new`, so re-running it replaces its window instead of another script's.
8. Clean up loops and connections with `window:track`, `page:track` or `window:onDestroy`, so unloading the window stops them. Tabs have no `track`.
9. In a long job, check `task:isStopped()` in the loop when the card has a Stop button, and always end with `task:finish(...)`.
