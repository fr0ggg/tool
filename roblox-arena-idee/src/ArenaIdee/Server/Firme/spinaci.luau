-- SPINACI (stella J, buff): i colpi piu' forti restano. In piu' davanti a te compare la scatola di spinaci,
-- il coperchio salta e un CUCCHIAIONE si riempie di pappa verde. Gli spuntano due alette: "ARRIVA
-- L'AEROPLANINO!" e vola ondeggiando dal nemico mentre sotto di lui si accende il cerchio ("APRI LA
-- BOCCA!"). "SPLOTCH!": pappa in faccia, il nemico diventa verde, fa "BLEAH!" e gira confuso dal disgusto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPINACH = Color3.fromRGB(40, 120, 40)
	local MUSH = Color3.fromRGB(70, 150, 50)
	local STEEL = Color3.fromRGB(200, 205, 210)

	local function feed(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or SPINACH
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, MUSH)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = S.ground(G.pos(u) + d * 3 + side * 1.5)
		-- la scatola con il coperchio
		local can = S.prop("can", "tin", { cG, cS }, 1.8)
		S.place(can, CFrame.new(C + UP * 0.9))
		S.remove(can, 3)
		local okL, lid = pcall(S.lid, can, { size = Vector3.new(1.5, 0.15, 1.5), color = cS, deg = 120 })
		G.after(0.15, function()
			if okL and lid then
				lid:open(0.25, 130)
			end
			S.show("props", C + UP * 2, { c = MUSH, n = 4, mode = "ball" })
		end, "spinaci coperchio")
		-- il cucchiaione con la pappa e le alette
		local bowl = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.5, 2), color = cS, mat = "Metal", life = 3 })
		local handle = S.part({ size = Vector3.new(0.3, 0.2, 3), color = cS, mat = "Metal", life = 3 })
		local mush = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.8, 1.4), color = MUSH, mat = "Sand", life = 3 })
		local wing = {}
		for i = 1, 2 do
			wing[i] = S.part({ size = Vector3.new(0.1, 0.1, 0.8), color = cS, mat = "Metal", life = 3 })
		end
		local st = { pos = C + UP * 2.2, look = d, wing = 0, roll = 0 }
		S.loop(function(dt, t)
			if not bowl.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(0, 0, st.roll)
			bowl.CFrame = cf
			mush.CFrame = cf * CFrame.new(0, 0.3, 0)
			handle.CFrame = cf * CFrame.new(0, 0.1, 2.3)
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				wing[i].Size = Vector3.new(0.1 + 2.2 * st.wing, 0.1, 0.8)
				wing[i].CFrame = cf * CFrame.new(sg * (0.8 + 1.1 * st.wing), 0.1, 1.6) * CFrame.Angles(0, 0, sg * math.sin(t * 25) * 0.15)
			end
			return true
		end, 3)
		S.say(u.model, "TUTTO, EH!", cG, 0.6)
		local P
		local e
		S.seq({
			{ 0.35, function()
				S.anim(0.25, function(a)
					st.wing = S.ease.back(a)
				end)
				S.say(bowl, "ARRIVA L'AEROPLANINO!", cS, 0.8)
			end },
			{ 0.55, function()
				e = S.enemy(u, 40)
				if not (e and u.alive) then
					S.fade(bowl, 0.3)
					S.fade(mush, 0.3)
					S.fade(handle, 0.3)
					S.fade(wing[1], 0.3)
					S.fade(wing[2], 0.3)
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 3, 1.05, c)
				S.say(P + UP * 6, "APRI LA BOCCA!", cG, 0.8)
				-- volo ondeggiante verso la bocca del nemico
				local from = st.pos
				local to = P + UP * 3
				local fl = G.flatDir(from, to)
				local fs = Vector3.new(-fl.Z, 0, fl.X)
				S.anim(1, function(a)
					local wob = math.sin(a * math.pi * 3) * 2.2 * (1 - a)
					st.pos = from:Lerp(to, S.ease.inOut(a)) + fs * wob + UP * (math.sin(a * math.pi) * 3)
					st.look = fl
					st.roll = math.cos(a * math.pi * 3) * 0.6 * (1 - a)
				end)
				S.show("smoke", from, { c = Color3.fromRGB(240, 240, 240), n = 2, r = 0.6 })
			end },
			{ 1.6, function()
				if not (P and u.alive) then
					return
				end
				S.show("label", P + UP * 6.5, { tx = "SPLOTCH!", c = MUSH, size = 1.3 })
				S.fx("pop", { pos = P + UP * 3, r = 3, c = MUSH })
				S.show("props", P + UP * 3, { c = MUSH, n = 6, mode = "ball" })
				local n, list = S.hit(u, P, 3, 9 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					local o = list[i].u
					S.show("tint", o, { c = MUSH, dur = 1.6 })
					S.say(G.pos(o) + UP * 4, "BLEAH!", MUSH, 0.9)
					S.status(o, "confuse", 1.6, 1, u)
				end
				S.remove(mush)
				-- il cucchiaio vuoto torna nella scatola
				local back = C + UP * 2
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(back, S.ease.inOut(a)) + UP * (math.sin(a * math.pi) * 3)
					st.wing = 1 - a
				end, function()
					S.fade(bowl, 0.3)
					S.fade(handle, 0.3)
					S.fade(wing[1], 0.3)
					S.fade(wing[2], 0.3)
					if u.alive then
						S.say(u.model, "BRAVO, TUTTO FINITO!", cG, 0.8)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			feed(ps, item)
		end,
	}
end
