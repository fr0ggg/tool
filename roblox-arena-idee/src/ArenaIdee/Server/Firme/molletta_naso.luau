-- MOLLETTA SUL NASO (stella N, buff): con la molletta di legno sul naso veleni e gas non ti fanno niente,
-- come sempre ("DASO TAPPATO!"). In piu' arriva una nuvoletta verde dei cartoni, la PUZZA, con due occhietti:
-- ti gira attorno, annusa la molletta... "NIENTE?!". Offesa, rimbalza sulla molletta, "TOING!", e torna
-- dal nemico (cerchio d'avviso): "TORNO DA TE!". Gli si piazza sulla testa e lo fa girare confuso, finche'
-- scoppia in petali viola: "PROFUMO DI LAVANDA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PEG = Color3.fromRGB(225, 190, 140)
	local CLOUD = Color3.fromRGB(150, 210, 110)
	local LAVENDER = Color3.fromRGB(180, 140, 230)

	local function sulk(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PEG
		local c = G.fxColor(item.fx, CLOUD)
		local L = 3.6
		-- la molletta sul tuo naso
		local jawA = S.part({ size = Vector3.new(0.25, 0.3, 1.1), color = cP, mat = "Wood", life = L })
		local jawB = S.part({ size = Vector3.new(0.25, 0.3, 1.1), color = cP, mat = "Wood", life = L })
		local spring = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.35, 0.35), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
		-- la nuvoletta con gli occhi
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 2, 2.2), color = c, transp = 0.15, life = L })
		end
		local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(0, 0, 0), life = L }), S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(0, 0, 0), life = L }) }
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local st = { pos = P + UP * 4, look = G.pos(u), sz = 1 }
		S.loop(function(dt, t)
			if not (jawA.Parent and puffs[1].Parent) then
				return false
			end
			if u.alive and u.root then
				local nose = u.root.CFrame * CFrame.new(0, 1.55, -0.75)
				jawA.CFrame = nose * CFrame.new(-0.18, 0, 0)
				jawB.CFrame = nose * CFrame.new(0.18, 0, 0)
				spring.CFrame = nose * CFrame.new(0, 0, 0.3)
			end
			local cf = CFrame.lookAt(st.pos, st.look + UP * 2)
			local s = st.sz * (1 + math.sin(t * 6) * 0.06)
			for i = 1, 3 do
				local o = Vector3.new((i - 2) * 1.1, (i == 2) and 0.5 or 0, 0) * s
				puffs[i].Size = Vector3.new(2.2, 2, 2.2) * s
				puffs[i].CFrame = cf * CFrame.new(o)
			end
			eyes[1].CFrame = cf * CFrame.new(-0.4 * s, 0.6 * s, -1.05 * s)
			eyes[2].CFrame = cf * CFrame.new(0.4 * s, 0.6 * s, -1.05 * s)
			return true
		end, L)
		S.say(u.model, "DASO TAPPATO!", cP, 0.8)
		S.show("label", P + UP * 7, { tx = "PUZZA", c = c, size = 0.8 })
		-- la nuvoletta viene ad annusarti
		local p0 = st.pos
		S.anim(0.5, function(a)
			if u.alive then
				local me = G.pos(u)
				local back = me + G.flatDir(me, P) * 3 + UP * 2.5
				st.pos = p0:Lerp(back, S.ease.inOut(a))
				st.look = me
			end
		end)
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				S.say(st.pos + UP * 2, "SNIFF... NIENTE?!", c, 0.7)
				S.say(u.model, "DOD SEDTO DIEDTE!", cP, 0.7)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", st.pos + UP * 2, { tx = "TOING!", c = cP, size = 1 })
				e = S.enemy(u, 45) or e
				P = S.ground((e and e.alive) and G.pos(e) or P)
				S.warn(P, 4, 0.7, c)
				local a0 = st.pos
				S.anim(0.65, function(a)
					st.pos = a0:Lerp(P + UP * 4.5, a) + UP * (5 * 4 * a * (1 - a))
					st.look = P
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.say(st.pos + UP * 2, "TORNO DA TE!", c, 0.7)
				local _, got = S.hit(u, P, 4, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #got do
					S.status(got[i].u, "confuse", 1.8, 1, u)
				end
				S.show("glyphs", P + UP * 4, { tx = "@", c = c, n = 4 })
				S.warn(P, 4, 0.75, LAVENDER)
				S.anim(0.75, function(a)
					st.pos = P + UP * 4.5 + Vector3.new(math.cos(a * 12), 0, math.sin(a * 12)) * 0.8
					st.sz = 1 + 0.4 * a
				end)
			end },
			{ 2.4, function()
				for i = 1, 3 do
					S.remove(puffs[i])
				end
				S.remove(eyes[1])
				S.remove(eyes[2])
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PROFUMO DI LAVANDA!", c = LAVENDER, size = 1.1 })
				S.show("props", P + UP * 4, { mode = "wedge", c = LAVENDER, c2 = Color3.new(1, 1, 1), n = 14, size = 0.4 })
				S.show("sparkle", P + UP * 3, { c = LAVENDER, n = 10 })
				S.hit(u, P, 4, 6 * k, { knock = 16, up = 10, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				sulk(ps, item)
			end, "molletta_naso")
		end,
	}
end
