--[[
	IDEAS: dal testo del giocatore all'oggetto in mano.

	  - legge la chat (Player.Chatted) e la barra delle idee del client (remote "Idea")
	  - capisce la frase con il Parser, crea l'oggetto (Stats) e lo mette in uno slot
	  - "ulti ..." cambia l'ultimate
	  - tiene l'oggetto in mano (modello saldato alla mano destra)
	  - usa l'oggetto (remote "Use") con il comportamento giusto (cartella Kinds)
	  - manda al client lo stato: slot, ricariche, ultimate (remote "State" + attributo UltCharge)

	Al giocatore e agli altri si mostrano SOLO i nomi dell'archivio, mai il testo scritto.
]]

local Players = game:GetService("Players")

local Ideas = {}
local G
local Kinds = {}
local Firme = {}

-- mosse firma degli oggetti stella (Server/Firme/<id>): vedi Server/Scena
local function loadFirme(folder)
	local n = 0
	if not folder then
		return n
	end
	for _, m in ipairs(folder:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, f = pcall(require, m)
			if ok and type(f) == "function" then
				local ok2, mod = pcall(f, G, G.Scena)
				if ok2 and type(mod) == "table" and (type(mod.use) == "function" or type(mod.npc) == "function") then
					Firme[m.Name] = mod
					n = n + 1
				else
					G.report("mossa firma " .. m.Name, mod)
				end
			else
				G.report("mossa firma " .. m.Name, f)
			end
		end
	end
	return n
end

function Ideas.init(g, kindsFolder, firmeFolder)
	G = g
	for _, m in ipairs(kindsFolder:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, k = pcall(require, m)
			if ok and type(k) == "function" then
				local ok2, mod = pcall(k, G)
				if ok2 and type(mod) == "table" then
					Kinds[m.Name] = mod
				else
					G.report("comportamento " .. m.Name, mod)
				end
			else
				G.report("comportamento " .. m.Name, k)
			end
		end
	end
	G.Kinds = Kinds
	G.Firme = Firme
	G.FirmeCount = loadFirme(firmeFolder)
	G.muzzle = Ideas.muzzle
	G.handPos = Ideas.handPos
	G.consume = Ideas.consume
	G.sendState = Ideas.sendState
	G.give = Ideas.give

	local R = G.Remotes
	R.Idea.OnServerEvent:Connect(function(player, text)
		if type(text) == "string" then
			Ideas.submit(player, text)
		end
	end)
	R.Use.OnServerEvent:Connect(function(player, slot, aimPos)
		Ideas.use(player, slot, aimPos)
	end)
	R.Select.OnServerEvent:Connect(function(player, slot)
		Ideas.select(player, slot)
	end)
	R.Ulti.OnServerEvent:Connect(function(player, aimPos)
		Ideas.ulti(player, aimPos)
	end)
	R.Aim.OnServerEvent:Connect(function(player, aimPos)
		local ps = G.players[player]
		if ps and typeof(aimPos) == "Vector3" then
			ps.aim = { pos = aimPos }
		end
	end)

	Players.PlayerAdded:Connect(Ideas.playerAdded)
	Players.PlayerRemoving:Connect(Ideas.playerRemoving)
	for _, p in ipairs(Players:GetPlayers()) do
		Ideas.playerAdded(p)
	end

	-- carica dell'ultimate nel tempo + attributo per il client
	local acc = 0
	G.step(function(dt)
		acc = acc + dt
		if acc < 0.25 then
			return
		end
		for player, ps in pairs(G.players) do
			if ps.unit and ps.unit.alive then
				G.charge(player, G.Config.UltChargePerSecond * acc)
			end
			local c = math.floor(ps.charge or 0)
			if player:GetAttribute("UltCharge") ~= c then
				player:SetAttribute("UltCharge", c)
			end
		end
		acc = 0
	end, "carica ultimate")
end

---------------------------------------------------------------------
-- giocatori
---------------------------------------------------------------------
function Ideas.playerAdded(player)
	if G.players[player] then
		return
	end
	local ps = {
		player = player,
		slots = {},
		selected = 0,
		ult = G.Stats.defaultUlt(),
		charge = 0,
		lastIdea = -99,
		kills = 0,
	}
	G.players[player] = ps
	player:SetAttribute("UltCharge", 0)
	-- classifica in alto a destra
	if not player:FindFirstChild("leaderstats") then
		local ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		for _, name in ipairs({ "Uccisioni", "Idee" }) do
			local v = Instance.new("IntValue")
			v.Name = name
			v.Value = 0
			v.Parent = ls
		end
		ls.Parent = player
	end
	player.CharacterAdded:Connect(function(char)
		Ideas.characterAdded(player, char)
	end)
	if player.Character then
		Ideas.characterAdded(player, player.Character)
	end
	if G.Config.ChatIdeas then
		player.Chatted:Connect(function(msg)
			Ideas.chat(player, msg)
		end)
	end
	G.after(1, function()
		Ideas.sendState(player)
	end)
end

function Ideas.playerRemoving(player)
	local ps = G.players[player]
	if not ps then
		return
	end
	if ps.unit then
		G.removeUnit(ps.unit)
	end
	local owned = G.npcsOf(player)
	for i = 1, #owned do
		G.dismissNpc(owned[i])
	end
	G.players[player] = nil
end

function Ideas.characterAdded(player, char)
	local ps = G.players[player]
	if not ps then
		return
	end
	if ps.unit then
		G.removeUnit(ps.unit)
	end
	local hum = char:WaitForChild("Humanoid", 10)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not root then
		return
	end
	hum.MaxHealth = G.Config.PlayerHealth
	hum.Health = G.Config.PlayerHealth
	local u = G.addUnit({
		model = char,
		root = root,
		hum = hum,
		player = player,
		team = G.teamOf(player),
		isPlayer = true,
		radius = 1.8,
	})
	ps.unit = u
	ps.held = nil
	hum.Died:Connect(function()
		if u.alive then
			G.kill(u, u.lastAttacker)
			G.removeUnit(u)
		end
		if ps.ride and ps.ride.stop then
			pcall(ps.ride.stop)
		end
	end)
	-- l'oggetto scelto torna in mano
	G.after(0.2, function()
		Ideas.equip(player)
	end)
end

---------------------------------------------------------------------
-- testo -> idea
---------------------------------------------------------------------
function Ideas.chat(player, msg)
	if type(msg) ~= "string" then
		return
	end
	if string.sub(msg, 1, 1) == "/" then
		if G.Conteggi then
			pcall(G.Conteggi.command, player, msg)
		end
		return
	end
	local prefix = G.Config.ChatPrefix or ""
	if prefix ~= "" then
		if string.sub(msg, 1, #prefix) ~= prefix then
			return
		end
		msg = string.sub(msg, #prefix + 1)
	end
	Ideas.submit(player, msg)
end

function Ideas.submit(player, text)
	local ps = G.players[player]
	if not ps then
		return
	end
	local now = G.now()
	local wait = ps.lastIdea + G.Config.IdeaCooldown - now
	if wait > 0 then
		G.notify(player, string.format("Aspetta %.1f s per un'altra idea", wait), "warn")
		return
	end
	text = string.sub(text, 1, G.Config.MaxIdeaLength)
	local ok, r = pcall(G.Parser.parse, text)
	if not ok then
		G.report("parser", r)
		return
	end
	if not r.ok then
		return
	end
	ps.lastIdea = now
	if r.ult then
		ps.ult = G.Stats.ult(r)
		G.notify(player, "Nuova ultimate: " .. ps.ult.label, "ult")
		Ideas.sendState(player)
		return
	end
	local item = G.Stats.fromParse(r)
	if not item then
		return
	end
	Ideas.give(player, item)
	G.stat(player, "Idee", 1)
	if G.Conteggi then
		G.Conteggi.add(item.id)
	end
	local msg = "Hai creato: " .. item.label
	if r.mystery then
		msg = "Idea misteriosa! Nessuno sa cosa fara'..."
	end
	G.notify(player, msg, "item")
	-- agli altri: il nome visualizzato (filtrato da Roblox) + il nome dell'archivio
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			G.notify(other, player.DisplayName .. " ha creato: " .. item.label, "feed")
		end
	end
end

-- mette l'oggetto in uno slot (il primo vuoto, se no sostituisce il piu' vecchio)
function Ideas.give(player, item)
	local ps = G.players[player]
	if not ps then
		return
	end
	local max = G.Config.MaxSlots
	local idx = nil
	for i = 1, max do
		if not ps.slots[i] then
			idx = i
			break
		end
	end
	if not idx then
		local oldest = math.huge
		for i = 1, max do
			if ps.slots[i].uid < oldest then
				oldest = ps.slots[i].uid
				idx = i
			end
		end
	end
	item.ready = 0
	item.usesLeft = (item.p.uses and item.p.uses > 0) and item.p.uses or nil
	ps.slots[idx] = item
	Ideas.select(player, idx)
end

function Ideas.consume(player, item)
	local ps = G.players[player]
	if not ps then
		return
	end
	for i = 1, G.Config.MaxSlots do
		if ps.slots[i] == item then
			ps.slots[i] = nil
			if ps.selected == i then
				Ideas.equip(player)
			end
			Ideas.sendState(player)
			return
		end
	end
end

---------------------------------------------------------------------
-- in mano
---------------------------------------------------------------------
local HOLD_STYLE = {
	melee = "blade", shoot = "gun", throw = "blade", bomb = "blade", beam = "gun",
	force = "gun", buff = "blade", trap = "blade", strike = "blade", shield = "blade",
	aura = "blade", move = "blade", transform = "blade",
}

local function rightHand(char)
	return char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
end

function Ideas.select(player, idx)
	local ps = G.players[player]
	if not ps or type(idx) ~= "number" then
		return
	end
	idx = math.floor(idx)
	if idx < 0 or idx > G.Config.MaxSlots then
		return
	end
	if ps.selected == idx then
		idx = 0 -- secondo tocco sullo stesso slot: mani libere
	end
	ps.selected = idx
	Ideas.equip(player)
	Ideas.sendState(player)
end

function Ideas.equip(player)
	local ps = G.players[player]
	if not ps then
		return
	end
	if ps.held then
		ps.held:Destroy()
		ps.held = nil
	end
	local u = ps.unit
	if not u or not u.alive then
		return
	end
	local char = u.model
	local item = ps.slots[ps.selected]
	char:SetAttribute("Hold", "")
	char:SetAttribute("HoldKind", item and item.kind or "")
	if not item then
		return
	end
	local style = HOLD_STYLE[item.kind]
	if not style or (item.family ~= "Armi" and item.family ~= "Oggetti") then
		return
	end
	local hand = rightHand(char)
	if not hand then
		return
	end
	local h = math.min(item.height * item.size, G.Config.HeldMaxHeight)
	local model = G.Models.make(item, { height = h })
	model.Name = "Held"
	local root = model.PrimaryPart
	root.Anchored = false
	root.Massless = true
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
		end
	end
	local w = Instance.new("Weld")
	w.Name = "HoldWeld"
	w.Part0 = hand
	w.Part1 = root
	local down = CFrame.new(0, -hand.Size.Y / 2, 0)
	if style == "gun" then
		w.C0 = down * CFrame.Angles(math.rad(180), 0, 0)
	else
		w.C0 = down * CFrame.Angles(math.rad(-90), 0, 0)
	end
	w.Parent = root
	model.Parent = char
	ps.held = model
	ps.heldHeight = h
	char:SetAttribute("Hold", style)
end

-- punto da cui partono i colpi (bocca dell'arma, punta, o davanti al petto)
function Ideas.muzzle(u)
	local ps = u.player and G.players[u.player]
	local held = ps and ps.held
	if held and held.PrimaryPart then
		local root = held.PrimaryPart
		local a = root:FindFirstChild("Muzzle") or root:FindFirstChild("Tip")
		if a and a:IsA("Attachment") then
			return a.WorldPosition
		end
		return root.Position + root.CFrame.UpVector * (ps.heldHeight or 2) * 0.8
	end
	return Ideas.handPos(u)
end

function Ideas.handPos(u)
	local root = u.root
	return root.Position + root.CFrame.LookVector * 1.8 + root.CFrame.RightVector * 1 + Vector3.new(0, 0.8, 0)
end

---------------------------------------------------------------------
-- usare
---------------------------------------------------------------------
function Ideas.use(player, idx, aimPos)
	local ps = G.players[player]
	if not ps then
		return
	end
	local u = ps.unit
	if not u or not u.alive then
		return
	end
	if type(idx) ~= "number" then
		idx = ps.selected
	end
	local item = ps.slots[idx]
	if not item then
		return
	end
	if typeof(aimPos) == "Vector3" then
		ps.aim = { pos = aimPos }
	end
	local now = G.now()
	if now < (item.ready or 0) then
		return
	end
	if G.disabled(u) then
		return
	end
	if ps.ride and item.kind ~= "mount" then
		-- mentre guidi si puo' solo scendere (il veicolo spara da solo se ha un'arma)
		return
	end
	local kind = Kinds[item.kind]
	if not kind then
		G.notify(player, "Questo oggetto non sa ancora cosa fare", "warn")
		return
	end
	if idx ~= ps.selected then
		ps.selected = idx
		Ideas.equip(player)
	end
	item.ready = now + item.cd
	local firma = (not item.mystery) and Firme[item.id] or nil
	local ok, err = true, nil
	if firma and firma.use then
		item.ready = now + item.cd * (firma.cdMul or 1)
		ok, err = pcall(firma.use, u, item, ps.aim, ps)
		if not ok then
			G.report("mossa firma di " .. tostring(item.id), err)
			ok, err = pcall(kind.use, u, item, ps.aim, ps)
		end
	else
		ok, err = pcall(kind.use, u, item, ps.aim, ps)
	end
	if not ok then
		G.report("uso di " .. tostring(item.id) .. " (" .. tostring(item.kind) .. ")", err)
	end
	G.fx("use", { model = u.model, kind = item.kind, style = HOLD_STYLE[item.kind] or "", c = item.colors[1] })
	if item.usesLeft then
		item.usesLeft = item.usesLeft - 1
		if item.usesLeft <= 0 then
			Ideas.consume(player, item)
			return
		end
	end
	Ideas.sendState(player)
end

function Ideas.ulti(player, aimPos)
	local ps = G.players[player]
	if not ps or not ps.unit or not ps.unit.alive then
		return
	end
	if (ps.charge or 0) < 100 then
		return
	end
	if typeof(aimPos) == "Vector3" then
		ps.aim = { pos = aimPos }
	end
	ps.charge = 0
	player:SetAttribute("UltCharge", 0)
	G.notifyAll(player.DisplayName .. " usa l'ultimate: " .. ps.ult.label, "ult")
	local ok, err = pcall(G.Ultimates.run, ps.unit, ps.ult, ps.aim, ps)
	if not ok then
		G.report("ultimate " .. tostring(ps.ult.type), err)
	end
end

---------------------------------------------------------------------
-- stato per il client
---------------------------------------------------------------------
function Ideas.sendState(player)
	local ps = G.players[player]
	if not ps then
		return
	end
	local now = G.now()
	local slots = {}
	for i = 1, G.Config.MaxSlots do
		local it = ps.slots[i]
		if it then
			slots[i] = {
				uid = it.uid,
				label = it.label,
				kind = it.kind,
				cat = it.cat or "",
				desc = it.desc or "",
				cd = it.cd,
				wait = math.max(0, (it.ready or 0) - now),
				uses = it.usesLeft or 0,
				color = it.colors[1],
			}
		else
			slots[i] = false
		end
	end
	G.Remotes.State:FireClient(player, {
		slots = slots,
		selected = ps.selected,
		ult = { label = ps.ult.label, desc = ps.ult.desc or "", type = ps.ult.type },
		riding = ps.ride ~= nil,
	})
end

return Ideas
