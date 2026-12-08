--[[
	NEGOZIO ROBUX (testi in inglese). Solo estetica ed economia: niente cambia danni, vita o ricariche.
	  Config.Products.passes   = gamepass (VIP, 2x Coins, +3 preferiti, Effects Pack, Idea Pass)
	  Config.Products.products = prodotti (monete, aure). Una sola moneta nel gioco: le monete.
	  Id 0 = non ancora creato -> "Coming soon", nessun acquisto.
	ProcessReceipt idempotente: ogni ricevuta si segna nel profilo (data.products) e si conferma solo
	dopo un salvataggio riuscito; una ricevuta gia' vista si conferma senza dare di nuovo il premio.
	Il negozio si apre solo dal bottone SHOP: nessun popup d'acquisto (mai dopo una sconfitta).
]]

local Shop = {}
local G

local IDEAPASS_AURAS = { [5] = "pass_spark", [10] = "pass_wings", [15] = "pass_halo", [20] = "pass_crown", [25] = "pass_nova" }
local EFFECT_AURAS = { "ice", "storm", "galaxy", "hearts" }
local MAX_RECEIPTS = 200

local function cfg()
	return G.Config.Products or { passes = {}, products = {} }
end

local function find(list, field, value)
	for _, p in ipairs(list) do
		if p[field] == value then
			return p
		end
	end
	return nil
end

local function notify(ps, text, kind)
	if G.isRealPlayer(ps.player) and G.Remotes.Notify then
		G.Remotes.Notify:FireClient(ps.player, text, kind)
	end
end

local function market()
	local ok, m = pcall(function()
		return game:GetService("MarketplaceService")
	end)
	return ok and m or nil
end

function Shop.has(ps, key)
	return ps and ps.passes and ps.passes[key] == true
end

-- hook di Progress
function Shop.coinMul(ps)
	return Shop.has(ps, "coins2x") and 2 or 1
end

function Shop.extraFavs(ps)
	return Shop.has(ps, "favs") and 3 or 0
end

-- da' le cose estetiche dei pass posseduti (idempotente)
function Shop.applyPasses(ps)
	local d = ps.data
	if not d then
		return
	end
	if Shop.has(ps, "vip") then
		d.cosmetics.owned.gold = true
		d.titles.VIP = true
		if G.isRealPlayer(ps.player) then
			pcall(function()
				ps.player:SetAttribute("VIP", true)
			end)
		end
	end
	if Shop.has(ps, "effects") then
		for _, a in ipairs(EFFECT_AURAS) do
			d.cosmetics.owned[a] = true
		end
	end
	if Shop.has(ps, "ideapass") then
		for lv, a in pairs(IDEAPASS_AURAS) do
			if (d.level or 1) >= lv then
				d.cosmetics.owned[a] = true
			end
		end
	end
end

local function checkPasses(ps)
	ps.passes = ps.passes or {}
	local m = market()
	local uid = 0
	pcall(function()
		uid = ps.player.UserId
	end)
	for _, p in ipairs(cfg().passes) do
		if (p.id or 0) > 0 and m and uid > 0 then
			local ok, own = pcall(function()
				return m:UserOwnsGamePassAsync(uid, p.id)
			end)
			if ok and own then
				ps.passes[p.key] = true
			end
		end
	end
	Shop.applyPasses(ps)
end

-- premio di un prodotto
local function grant(ps, prod)
	local d = ps.data
	if prod.coins then
		d.coins = d.coins + prod.coins -- senza moltiplicatore 2x: si compra quello che c'e' scritto
		ps.coins = d.coins
	end
	if prod.aura then
		d.cosmetics.owned[prod.aura] = true
	end
end

local function countKeys(t)
	local n = 0
	for _ in pairs(t) do
		n = n + 1
	end
	return n
end

-- MarketplaceService.ProcessReceipt
function Shop.processReceipt(info)
	local Decision = Enum.ProductPurchaseDecision
	local player = nil
	pcall(function()
		player = game:GetService("Players"):GetPlayerByUserId(info.PlayerId)
	end)
	local ps = player and G.players[player]
	if not ps or not ps.data or not ps.loaded then
		return Decision.NotProcessedYet
	end
	local d = ps.data
	local rid = tostring(info.PurchaseId)
	if d.products[rid] then
		return Decision.PurchaseGranted -- gia' dato: non si ripete
	end
	local prod = find(cfg().products, "id", info.ProductId)
	if not prod or (prod.id or 0) == 0 then
		return Decision.NotProcessedYet
	end
	grant(ps, prod)
	d.products[rid] = true
	if countKeys(d.products) > MAX_RECEIPTS then
		-- tiene le ricevute recenti: gli id sono crescenti, si toglie la piu' piccola
		local minK = nil
		for k in pairs(d.products) do
			if k ~= rid and (minK == nil or k < minK) then
				minK = k
			end
		end
		if minK then
			d.products[minK] = nil
		end
	end
	if not G.Progress.saveNow(ps) then
		-- non salvato: si annulla e Roblox riprova piu' tardi
		d.products[rid] = nil
		if prod.coins then
			d.coins = d.coins - prod.coins
			ps.coins = d.coins
		end
		return Decision.NotProcessedYet
	end
	notify(ps, "Thank you! " .. prod.name .. " added", "good")
	G.Progress.sendState(ps)
	return Decision.PurchaseGranted
end

function Shop.stateFields(ps, t)
	local store = {}
	for _, p in ipairs(cfg().passes) do
		store[#store + 1] = { key = p.key, name = p.name, price = p.price, desc = p.desc, pass = true, owned = Shop.has(ps, p.key), ready = (p.id or 0) > 0 }
	end
	for _, p in ipairs(cfg().products) do
		local owned = p.aura and ps.data and ps.data.cosmetics.owned[p.aura] or false
		store[#store + 1] = { key = p.key, name = p.name, price = p.price, desc = p.desc, owned = owned and true or false, ready = (p.id or 0) > 0 }
	end
	t.store = store
	t.vip = Shop.has(ps, "vip")
end

function Shop.request(ps, action, key)
	if action ~= "store" then
		return false
	end
	local p = find(cfg().passes, "key", key)
	local isPass = p ~= nil
	p = p or find(cfg().products, "key", key)
	if not p then
		return true
	end
	if (p.id or 0) == 0 then
		notify(ps, "Coming soon!", "info")
		return true
	end
	if isPass and Shop.has(ps, p.key) then
		return true
	end
	local m = market()
	if m and G.isRealPlayer(ps.player) then
		pcall(function()
			if isPass then
				m:PromptGamePassPurchase(ps.player, p.id)
			else
				m:PromptProductPurchase(ps.player, p.id)
			end
		end)
	end
	return true
end

function Shop.init(g)
	G = g
	G.Shop = Shop
	local m = market()
	if m then
		pcall(function()
			m.ProcessReceipt = Shop.processReceipt
		end)
		pcall(function()
			m.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
				local ps = G.players[player]
				local p = find(cfg().passes, "id", passId)
				if ps and p and bought then
					ps.passes = ps.passes or {}
					ps.passes[p.key] = true
					Shop.applyPasses(ps)
					notify(ps, "Thank you! " .. p.name .. " unlocked", "good")
					G.Progress.sendState(ps)
				end
			end)
		end)
	end
	-- pass controllati all'ingresso (dopo il profilo) e Idea Pass che sblocca con i livelli
	local function loop()
		for _, ps in pairs(G.players) do
			if ps.data and ps.loaded and not ps.passesChecked and G.isRealPlayer(ps.player) then
				ps.passesChecked = true
				task.spawn(checkPasses, ps)
			elseif ps.data and ps.passes then
				Shop.applyPasses(ps)
			end
		end
		G.after(3, loop, "negozio")
	end
	G.after(1, loop, "negozio")
end

return Shop
