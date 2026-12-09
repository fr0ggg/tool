-- CORPO DI METALLO (stella T, transform): la pelle diventa metallo lucido e i pugni d'acciaio, come sempre.
-- In piu' adesso pesi una tonnellata: "CLANG! 1000 KG!". Il pavimento attorno a te CEDE come un materasso e si
-- piega a conca (il grande cerchio e' l'avviso): i nemici vicini scivolano giu' verso di te come biglie in una
-- ciotola, "WOOO!". Poi fai un saltello e il pavimento torna su di colpo come una molla, "BOING!", lanciando in
-- aria chi c'era sopra. "SCUSATE... SONO UN PO' PESANTE."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 180, 195)
	local FLOOR = Color3.fromRGB(110, 150, 90)
	local N = 10
	local R = 15

	local function heavy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, cS)
		local C = S.ground(G.pos(u))
		local plates = {}
		for i = 1, N do
			plates[i] = S.part({ size = Vector3.new(5.5, 0.5, R - 3), color = (i % 2 == 0) and FLOOR or FLOOR:Lerp(cS, 0.25), mat = "Grass", life = 3.2 })
		end
		local st = { tilt = 0, lift = 0 }
		S.loop(function()
			if not plates[1].Parent then
				return false
			end
			for i = 1, N do
				local a = (i - 1) * math.pi * 2 / N
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				-- piastra dal bordo interno (r = 3) all'esterno: piegata verso di te
				local cf = CFrame.lookAt(C + out * 3, C + out * 4) * CFrame.Angles(-st.tilt, 0, 0)
				plates[i].CFrame = cf * CFrame.new(0, 0.1 + st.lift, -(R - 3) / 2)
			end
			return true
		end, 3.2)
		S.show("label", C + UP * 8, { tx = "CLANG! 1000 KG!", c = cS, size = 1.2 })
		S.show("sparkle", u, { c = Color3.new(1, 1, 1), n = 8 })
		S.shake(C, 0.7)
		S.warn(C, R, 1.7, c)
		-- il pavimento si piega a conca
		S.anim(0.5, function(a)
			st.tilt = -0.28 * S.ease.out(a)
		end)
		local function slide()
			local list = S.targets(u.team, C, R)
			for i = 1, #list do
				local t = list[i].u
				local d = G.flatDir(G.pos(t), C)
				G.knock(t, d * 16)
			end
		end
		S.seq({
			{ 0.5, function()
				if u.alive then
					S.say(C + UP * 6, "WOOO!", cS, 0.6)
					slide()
				end
			end },
			{ 0.9, function()
				if u.alive then
					slide()
				end
			end },
			{ 1.3, function()
				if u.alive then
					slide()
					S.say(u.model, "HOP...", cS, 0.4)
				end
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				-- la molla: il pavimento torna su di scatto
				S.anim(0.25, function(a)
					st.tilt = -0.28 + 0.75 * S.ease.back(a)
					st.lift = math.sin(a * math.pi) * 1.5
				end, function()
					S.anim(0.4, function(a)
						st.tilt = 0.47 * (1 - a)
						st.lift = 0
					end)
				end)
				S.show("label", C + UP * 9, { tx = "BOING!", c = c, size = 1.5 })
				S.show("ring", C + UP, { c = cS, r = R })
				S.fx("quake", { pos = C, r = R, big = true })
				S.hit(u, C, R, 8 * k, { knock = 18, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				if u.alive then
					S.say(u.model, "SCUSATE... SONO UN PO' PESANTE.", cS, 0.9)
				end
			end },
			{ 2.6, function()
				for i = 1, N do
					S.fade(plates[i], 0.5)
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
			heavy(ps, item)
		end,
	}
end
