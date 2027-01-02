-- SASSOFONO (stella F, arma): le note normali restano. Al primo colpo e poi ogni 6 parte l'ASSOLO:
-- davanti a te si srotola per terra uno spartito dorato a cinque righe fino al nemico (e' l'avviso).
-- Il sax attacca "DU-BI-DU..." e quattro grosse note scivolano lungo il pentagramma saltando da una riga
-- all'altra, colpendo chi ci sta sopra. L'ultima e' la nota lunga, "BAAAH!": in fondo allo spartito
-- scoppia in un anello di cuori e chi e' li' resta incantato a dondolare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local INK = Color3.fromRGB(40, 30, 30)
	local LOVE = Color3.fromRGB(255, 110, 170)
	local WORDS = { "DU-", "BI-", "DU-", "BAAAH!" }

	local function solo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local d = S.dir(u, ps.aim)
		local e = S.enemy(u, 40)
		if e then
			d = G.flatDir(G.pos(u), G.pos(e))
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local a0 = S.ground(G.pos(u) + d * 2)
		local L = math.clamp(e and ((G.pos(e) - a0).Magnitude + 4) or 20, 10, 26)
		local b0 = S.ground(a0 + d * L)
		-- il pentagramma si srotola (0,6 s)
		local lines = {}
		for i = 1, 5 do
			lines[i] = S.part({ size = Vector3.new(0.18, 0.06, 0.1), color = c, neon = true, transp = 0.2, life = 3.4 })
		end
		S.anim(0.5, function(a)
			local len = math.max(0.1, L * S.ease.out(a))
			for i = 1, 5 do
				if lines[i].Parent then
					lines[i].Size = Vector3.new(0.18, 0.06, len)
					lines[i].CFrame = S.face(a0 + d * (len / 2) + side * ((i - 3) * 0.9) + UP * 0.1, d)
				end
			end
		end)
		S.say(u.model, "UN, DUE, TRE...", c, 0.6)
		S.warn(a0:Lerp(b0, 0.5), 3, 0.6, c)
		S.warn(b0, 5, 1, LOVE)
		G.after(1, function()
			if u.alive then
				S.warn(b0, 5, 1.1, LOVE)
			end
		end, "sax avviso")
		-- quattro note che scivolano lungo le righe
		for n = 1, 4 do
			G.after(0.6 + (n - 1) * 0.3, function()
				if not u.alive then
					return
				end
				local big = n == 4
				local s = big and 1.6 or 1
				local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1, 1.3) * s, color = INK, mat = "Glass", life = 1 })
				local stem = S.part({ size = Vector3.new(0.2, 2.2, 0.2) * s, color = c, neon = true, life = 1 })
				S.say(u.model, WORDS[n], c, 0.35)
				local lane = big and 0 or ({ -1.8, 0.9, -0.9 })[n]
				local seen, prev = {}, a0 + side * lane + UP * 0.7
				S.anim(0.6, function(a)
					local hop = math.abs(math.sin(a * math.pi * 3)) * 1.2
					local p = a0:Lerp(b0, a) + side * lane * (1 - a * 0.5) + UP * (0.7 + hop)
					if head.Parent then
						head.CFrame = CFrame.new(p)
						stem.CFrame = CFrame.new(p + side * 0.55 * s + UP * 1.1 * s)
					end
					if not big then
						S.sweep(u, prev, p, 1.8, 3 * k, { knock = 8, fx = item.fx, bag = w }, seen)
					end
					prev = p
				end, function()
					S.remove(head)
					S.remove(stem)
					if not (big and u.alive) then
						return
					end
					-- la nota lunga: anello di cuori e incanto
					S.show("label", b0 + UP * 5, { tx = "BAAAH!", c = c, size = 1.5 })
					S.show("glyphs", b0 + UP * 2, { tx = "<3", c = LOVE, n = 10, mode = "burst", r = 5 })
					S.show("ring", b0 + UP * 0.5, { c = LOVE, r = 5, dur = 0.6 })
					local list = S.targets(u.team, b0, 5)
					for i = 1, #list do
						S.status(list[i].u, "charm", 1.5, 1, u)
					end
					S.hit(u, b0, 5, 6 * k, { knock = 20, fx = item.fx, bag = w })
				end)
			end, "sax nota")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) or w.n % 6 ~= 1 then
				return
			end
			solo(ps, item, w)
		end,
	}
end
