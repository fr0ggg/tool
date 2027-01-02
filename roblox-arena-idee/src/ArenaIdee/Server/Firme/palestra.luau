-- PALESTRA (stella F, potere): i colpi piu' forti restano. In piu' ti compare in mano un bilanciere e fai
-- tre sollevamenti lampo: "UNO! DUE! TRE!", e a ogni ripetizione si aggiunge un disco per parte. Al terzo
-- urli "RECORD!" e lanci il bilanciere a parabola sul nemico (cerchio a terra): atterra con un tonfo che
-- fa tremare il suolo ("TONF!") e poi rotola via travolgendo chi c'e' dietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(70, 70, 78)
	local STEEL = Color3.fromRGB(200, 200, 210)
	local WORDS = { "UNO!", "DUE!", "TRE!" }

	local function lift(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(6.5, 0.3, 0.3), color = item.colors[1] or STEEL, mat = "Metal", life = 4.5 })
		local plates = {}
		local n = 0
		-- il bilanciere con i dischi, attorno a un CFrame (asse X = lungo la sbarra)
		local function put(cf)
			bar.CFrame = cf
			for i = 1, #plates do
				local pl = plates[i]
				if pl.p.Parent then
					pl.p.CFrame = cf * CFrame.new(pl.x, 0, 0)
				end
			end
		end
		local function addPlates()
			n = n + 1
			for s = -1, 1, 2 do
				local d = 1.4 + n * 0.35
				local p = S.part({ shape = "Cylinder", size = Vector3.new(0.4, d, d), color = item.colors[2] or IRON, mat = "Metal", life = 4.5 })
				plates[#plates + 1] = { p = p, x = s * (2 + n * 0.45) }
			end
		end
		local mode = "lift"
		local cfNow = u.root.CFrame * CFrame.new(0, 1, -1.2)
		S.say(u.model, "ALLENAMENTO!", c, 0.7)
		-- tre ripetizioni: su e giu' sopra la testa
		S.loop(function(dt, tt)
			if mode ~= "lift" or not (u.alive and u.root and bar.Parent) then
				return false
			end
			local y = 1 + 3.5 * math.abs(math.sin(math.min(tt, 1.5) / 0.5 * math.pi))
			cfNow = u.root.CFrame * CFrame.new(0, y, -1.2)
			put(cfNow)
			return tt < 1.5
		end, 2)
		for i = 1, 3 do
			S.seq({ { i * 0.5 - 0.25, function()
				if u.alive then
					addPlates()
					S.show("label", G.pos(u) + UP * 6, { tx = WORDS[i], c = c, size = 0.8 + i * 0.15 })
					S.show("sparkle", u, { c = c, n = 4 + i * 2 })
				end
			end } })
		end
		local at, dir
		G.after(0.3, function()
			if not u.alive then
				return
			end
			local t = S.enemy(u, 45)
			at = S.ground(t and G.pos(t) or S.front(u, 16, ps.aim))
			dir = G.flatDir(G.pos(u), at)
			S.warn(at, 5, 1.9, c)
		end, "palestra mira")
		G.after(1.55, function()
			mode = "fly"
			if not (u.alive and at and bar.Parent) then
				S.remove(bar)
				for i = 1, #plates do
					S.remove(plates[i].p)
				end
				return
			end
			S.say(u.model, "RECORD!", c, 0.8)
			local from = cfNow.Position
			local rot = cfNow - cfNow.Position
			S.anim(0.65, function(a)
				local p = from:Lerp(at + UP * 1.2, a) + UP * (9 * 4 * a * (1 - a))
				put(CFrame.new(p) * rot * CFrame.Angles(a * math.pi * 3, 0, 0))
			end, function()
				if not u.alive then
					return
				end
				local _, list = S.hit(u, at, 5, 12 * k, { knock = 25, up = 15, fx = item.fx, bag = bag })
				S.fx("quake", { pos = at, r = 7 })
				S.shake(at, 1.2)
				S.show("label", at + UP * 4, { tx = "TONF!", c = c, size = 1.3 })
				-- rotola via lungo la direzione del lancio
				local seen = {}
				for i = 1, #list do
					seen[list[i].u] = true
				end
				local last = at
				local goal = S.ground(at + dir * 12)
				local face = CFrame.lookAt(at, at + dir)
				local rotF = face - face.Position
				S.anim(1, function(a)
					local p = S.ground(at:Lerp(goal, S.ease.out(a))) + UP * 1.2
					put(CFrame.new(p) * rotF * CFrame.Angles(-a * math.pi * 4, 0, 0))
					S.sweep(u, last, p, 1.5, 4 * k, { knock = 20, fx = item.fx, bag = bag }, seen)
					last = p
				end, function()
					S.fade(bar, 0.4)
					for i = 1, #plates do
						if plates[i].p.Parent then
							S.fade(plates[i].p, 0.4)
						end
					end
				end)
			end)
		end, "palestra lancio")
	end

	return {
		route = "power",
		onUse = function(ps, item)
			lift(ps, item)
		end,
	}
end
