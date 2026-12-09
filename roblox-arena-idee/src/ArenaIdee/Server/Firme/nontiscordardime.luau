-- NONTISCORDARDIME (stella Q, aura): chi lo annusa si scorda chi doveva attaccare, come sempre. In piu'
-- accanto al nemico spunta un nontiscordardime gigante che ha paura di essere dimenticato: "NON SCORDARTI
-- DI ME!". Gli lancia attorno alla vita un fazzoletto celeste e ci fa il NODO, come si fa per ricordarsi le
-- cose (il cerchio avvisa): "NODO AL FAZZOLETTO!", e lui resta legato. "TI RICORDI DI ME?"... "???".
-- Il fiore si offende, "MI HAI GIA' SCORDATO?!", e tira via il fazzoletto di colpo: lui gira come una
-- trottola e vola via, piu' confuso di prima.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(130, 190, 255)
	local YELLOW = Color3.fromRGB(255, 220, 70)
	local LEAF = Color3.fromRGB(80, 160, 80)
	local NS = 8

	local function knot(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKY
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = P - d * 3 + side * 3
		local L = 3.4
		local st = { r = 6, wrap = 0, spin = 0, on = true }
		local stem = S.part({ size = Vector3.new(0.4, 4, 0.4), color = LEAF, mat = "Grass", life = L, pos = F + UP * 2 })
		local eye = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = cY, life = L })
		local petals = {}
		for i = 1, 5 do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 0.5), color = cS, life = L })
		end
		local band = {}
		for i = 1, NS do
			band[i] = S.part({ size = Vector3.new(1.3, 0.8, 0.15), color = cS, mat = "Fabric", transp = 1, life = L })
		end
		local bow = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cS, mat = "Fabric", transp = 1, life = L })
		S.loop(function(dt, t)
			if not (st.on and eye.Parent) then
				return false
			end
			local head = CFrame.lookAt(F + UP * 4.6, P + UP * 4.6) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.15)
			eye.CFrame = head * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 5 do
				petals[i].CFrame = head * CFrame.Angles(0, 0, i * math.pi * 2 / 5) * CFrame.new(0, 0.9, 0.05)
			end
			local C = (e.alive and not st.free) and G.pos(e) or (P + UP * 3)
			local on = st.wrap > 0
			for i = 1, NS do
				local a = i * math.pi * 2 / NS + st.spin
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				band[i].Transparency = on and 0 or 1
				band[i].CFrame = CFrame.lookAt(C + out * st.r, C + out * (st.r + 1))
			end
			bow.Transparency = on and 0 or 1
			bow.CFrame = CFrame.new(C + Vector3.new(math.cos(st.spin), 0, math.sin(st.spin)) * (st.r + 0.4) + UP * 0.5)
			return true
		end, L)
		S.say(F + UP * 7, "NON SCORDARTI DI ME!", cS, 0.9)
		S.warn(P, 3, 0.8, c)
		S.anim(0.6, function(a)
			st.wrap = a
			st.r = 6 - 4.6 * S.ease.out(a)
			st.spin = a * 6
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "NODO AL FAZZOLETTO!", c = cS, size = 1 })
				local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1.2)
				end
			end },
			{ 1.2, function()
				S.say(F + UP * 7, "TI RICORDI DI ME?", cY, 0.7)
				S.show("glyphs", P + UP * 3, { tx = "???", c = cS, n = 3, mode = "rise" })
				S.warn(P, 3.6, 0.9, c)
			end },
			{ 1.75, function()
				S.say(F + UP * 7, "MI HAI GIA' SCORDATO?!", cY, 0.7)
			end },
			{ 2.1, function()
				st.free = true
				S.anim(0.4, function(a)
					st.spin = 6 + a * 14
					st.r = 1.4 + a * 4
					st.wrap = 1 - a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "STRAPPO!", c = cS, size = 1.3 })
				if e.alive and e.model then
					S.fx("swing", { arc = 360, c = cS, model = e.model, n = 1, reach = 3, spin = true })
				end
				local _, list = S.hit(u, P, 3.6, 8 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.5)
				end
			end },
			{ 2.7, function()
				st.on = false
				S.fade(stem, 0.4)
				S.fade(eye, 0.4)
				S.fade(bow, 0.2)
				for i = 1, 5 do
					S.fade(petals[i], 0.4)
				end
				for i = 1, NS do
					S.fade(band[i], 0.2)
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
			G.after(0.2, function()
				knot(ps, item)
			end, "nontiscordardime")
		end,
	}
end
