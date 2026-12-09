-- BLOB BRAINROT (stella D, potere): l'aura che rallenta resta. In piu' una nuvola rosa e lime di
-- bolle che parlano scende sopra il nemico (cerchio rosa): piovono lettere a caso e chi resta sotto
-- dice frasi senza senso ("PATATA TELEFONO!") e si confonde, attaccando nella direzione sbagliata.
-- Alla fine la nuvola fa "BLOP!" e scoppia in coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 210)
	local LIME = Color3.fromRGB(180, 255, 90)
	local WORDS = { "PATATA TELEFONO!", "CIABATTA LUNARE!", "BANANA WIFI?", "TOSTAPANE VOLANTE!",
		"PINGUINO IN BICI!", "FORMAGGIO TURBO!", "SEDIA COSMICA?", "GNAM GNAM BOING!" }

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or PINK
		local r = math.clamp(8 * (item.size or 1), 6, 13)
		S.say(u.model, "BLA BLA BLOP!", c, 0.8)
		S.show("glyphs", u, { tx = "?!#@", c = c, n = 6, mode = "rise" })
		S.seq({ { 0.3, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 40)
			local at = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			S.warn(at, r, 0.9, c)
			local blobs = {}
			for i = 1, 5 do
				local s = r * (0.5 + (i % 3) * 0.12)
				blobs[i] = S.part({ size = Vector3.new(s, s * 0.7, s), shape = "Ball", color = (i % 2 == 0) and LIME or c, transp = 0.35, life = 5 })
			end
			-- la nuvola scende e ondeggia come gelatina
			S.anim(4.2, function(a)
				local y = 16 - 9 * S.ease.out(math.min(1, a / 0.2))
				for i = 1, 5 do
					local b = blobs[i]
					if b.Parent then
						local ang = i * math.pi * 2 / 5 + a * 6
						b.CFrame = CFrame.new(at + UP * (y + math.sin(a * 25 + i) * 0.5) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r * 0.45)
					end
				end
			end, function()
				for i = 1, 5 do
					if blobs[i].Parent then
						S.fade(blobs[i], 0.3)
					end
				end
			end)
			-- tre piogge di nonsense
			for n = 0, 2 do
				S.seq({ { 0.9 + n, function()
					if not u.alive then
						return
					end
					S.show("glyphs", at + UP * 7, { tx = "QZXPWK?!", c = (n % 2 == 0) and LIME or c, n = 8, r = r * 0.8, mode = "rain" })
					local _, list = S.hit(u, at, r, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #list do
						local o = list[i].u
						S.say(G.pos(o) + UP * 3.5, WORDS[math.random(1, #WORDS)], c, 0.9)
						S.status(o, "confuse", 1.2, 1, u)
					end
				end } })
			end
			-- BLOP finale
			S.seq({ { 3.9, function()
				if not u.alive then
					return
				end
				S.say(at + UP * 6, "BLOP!", LIME, 1)
				S.fx("pop", { pos = at + UP * 4, r = r, c = c })
				S.show("confetti", at + UP * 5, { c = c, c2 = LIME, n = 20 })
				S.hit(u, at, r, 6 * k, { knock = 30, fx = item.fx, bag = bag })
			end } })
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
