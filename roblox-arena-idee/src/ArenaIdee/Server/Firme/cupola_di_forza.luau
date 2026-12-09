-- CUPOLA DI FORZA (stella Q, shield): la cupola rosa nata dalla tua mente ti protegge come sempre. In piu'
-- dalla tua testa salgono tre pallini e si apre una NUVOLETTA DEI PENSIERI: "PENSO... PENSO...". Dentro
-- compare una gelatina rosa: "UNA GELATINA!". E la mente la rende vera: una gelatina gigante a tre piani,
-- con la ciliegina, cala sul nemico (cerchio rosa) "SPLOTCH!", ballonzola tutta e lo tiene invischiato,
-- poi fa da tappeto elastico e lo sbalza in aria: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 200)
	local LILAC = Color3.fromRGB(200, 160, 255)
	local CLOUD = Color3.fromRGB(250, 240, 255)
	local CHERRY = Color3.fromRGB(230, 30, 60)

	local function think(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cP)
		local function headTop()
			return G.pos(u) + UP * 3
		end
		-- i tre pallini e la nuvoletta
		local dots = {}
		for i = 1, 3 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (0.3 + i * 0.2), color = CLOUD, transp = 1, life = 1.6 })
		end
		local cloud = {}
		for i = 1, 3 do
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.2), color = CLOUD, transp = 1, life = 1.6 })
		end
		local mini = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.2, 1.2), color = cP, mat = "Glass", transp = 1, life = 1.6 })
		local cs = { show = 0 }
		S.loop(function(dt, t)
			if not (dots[1].Parent and u.alive) then
				return false
			end
			local T = headTop()
			for i = 1, 3 do
				dots[i].Transparency = (cs.show * 4 >= i) and 0.1 or 1
				dots[i].CFrame = CFrame.new(T + Vector3.new(0.4 * i, 0.9 * i, 0))
			end
			local Cc = T + Vector3.new(2.4, 4.6, 0)
			for i = 1, 3 do
				cloud[i].Transparency = (cs.show >= 1) and 0.15 or 1
				cloud[i].CFrame = CFrame.new(Cc + Vector3.new((i - 2) * 1.3, math.sin(t * 3 + i) * 0.15, 0))
			end
			mini.Transparency = (cs.show >= 1.5) and 0.2 or 1
			mini.CFrame = CFrame.new(Cc + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(t * 12) * 0.15)
			return true
		end, 1.6)
		S.anim(0.6, function(a)
			cs.show = a * 1.2
		end)
		S.say(u.model, "PENSO... PENSO...", cL, 0.6)
		G.after(0.6, function()
			cs.show = 2
			S.show("sparkle", headTop() + Vector3.new(2.4, 4.6, 0), { c = cP, n = 6 })
			S.say(u.model, "UNA GELATINA!", cP, 0.7)
		end, "cupola pensiero")
		local jelly, cherry, P
		local js = { y = 14, sq = 1, wob = 0, sc = 0.2 }
		local function putJelly()
			if not jelly then
				return
			end
			local s = js.sc
			local w = (1 + js.wob) / math.sqrt(js.sq)
			for i = 1, 3 do
				local r = (4.6 - i * 1.1) * s * w
				local h = 1.3 * s * js.sq
				jelly[i].Size = Vector3.new(h, r * 2, r * 2)
				jelly[i].CFrame = CFrame.new(P + UP * (js.y + h * (i - 0.5))) * CFrame.Angles(0, 0, math.pi / 2)
			end
			cherry.CFrame = CFrame.new(P + UP * (js.y + 1.3 * s * js.sq * 3 + 0.4))
		end
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
				S.warn(P, 4.5, 0.8, c)
				jelly = {}
				for i = 1, 3 do
					jelly[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = (i == 2) and cL or cP, mat = "Glass", transp = 0.3, life = 2.6 })
				end
				cherry = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = CHERRY, life = 2.6 })
				S.loop(function()
					if not jelly[1].Parent then
						return false
					end
					putJelly()
					return true
				end, 2.6)
				S.anim(0.5, function(a)
					js.sc = 0.2 + 0.8 * S.ease.back(a)
				end)
			end },
			-- cala: SPLOTCH
			{ 1.3, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.2, function(a)
					js.y = 14 * (1 - a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLOTCH!", c = cP, size = 1.3 })
					S.fx("poof", { c = cP, pos = P + UP, r = 4 })
					S.hit(u, P, 4.5, 6 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
					S.anim(0.8, function(a)
						js.wob = math.sin(a * math.pi * 6) * 0.25 * (1 - a)
						js.sq = 1 - math.sin(a * math.pi * 6) * 0.2 * (1 - a)
					end)
					S.say(P + UP * 6, "BLOB BLOB!", cL, 0.6)
				end)
			end },
			{ 1.75, function()
				if u.alive and P then
					S.warn(P, 4.5, 0.6, c)
				end
			end },
			-- tappeto elastico: BOING
			{ 2.35, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.25, function(a)
					js.sq = 1 - 0.5 * math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 8, { tx = "BOING!", c = cL, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = cP, c2 = cL, n = 12 })
				S.hit(u, P, 4.5, 7 * k, { knock = 14, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.65, function()
				if jelly then
					for i = 1, 3 do
						S.fade(jelly[i], 0.3)
					end
					S.fade(cherry, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			think(ps, item)
		end,
	}
end
