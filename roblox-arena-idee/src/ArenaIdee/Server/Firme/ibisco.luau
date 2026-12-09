-- IBISCO (stella S, aura): il fiore tropicale che scotta l'aria tutt'intorno resta. In piu' accanto al
-- nemico sboccia un ibisco gigante, cosi' caldo che la sua grande trombetta si riempie d'aria calda e si
-- gonfia come un pallone: "FUUUH...". Si gira a testa in giu' e vola su come una MONGOLFIERA di petali, con
-- il lungo pistillo che pende come una corda. Sopra il nemico sfiata l'aria calda verso il basso (il
-- cerchio avvisa): "SFFFF!". Poi il pistillo si allunga, lo aggancia e lo porta su: "SI VOLA!" (secondo
-- cerchio)... finche' l'aria finisce, "PFFFRRR!", e il fiore schizza via a zig-zag come un palloncino bucato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 50)
	local YELLOW = Color3.fromRGB(255, 210, 60)
	local STEM = Color3.fromRGB(80, 140, 70)
	local NP = 5

	local function balloon(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cR)
		local L = 4.2
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 4
		local st = { O = B + UP * 1.2, flip = 0, open = 1.2, puff = 1, col = 3.5, on = true, s = 0.3 }
		local petals = {}
		for i = 1, NP do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 0.4, 3.4), color = cR, mat = "Fabric", life = L })
		end
		local cup = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = Color3.fromRGB(150, 20, 40), life = L })
		local col = S.part({ size = Vector3.new(0.25, 1, 0.25), color = cY, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cR, neon = true, life = L })
		S.loop(function(dt, t)
			if not (st.on and cup.Parent) then
				return false
			end
			local F = CFrame.new(st.O) * CFrame.fromAxisAngle(side, st.flip) * CFrame.Angles(0, t * 0.8, 0)
			local s = st.s * st.puff
			cup.Size = Vector3.new(1.6, 1.6, 1.6) * s
			cup.CFrame = F
			for i = 1, NP do
				local a = i * math.pi * 2 / NP
				petals[i].Size = Vector3.new(2.4 * s, 0.4 * s, 3.4 * s)
				petals[i].CFrame = F * CFrame.Angles(0, a, 0) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, 0, -1.6 * s)
			end
			-- il pistillo esce dal fiore e, a testa in giu', pende verso terra
			local axis = F.UpVector
			local A = st.O + axis * 0.5 * s
			local Z = A + axis * st.col
			if st.reach then
				Z = st.reach
			end
			local len = math.max(0.2, (Z - A).Magnitude)
			col.Size = Vector3.new(0.25, len, 0.25)
			col.CFrame = CFrame.lookAt((A + Z) / 2, Z, side) * CFrame.Angles(math.pi / 2, 0, 0)
			tip.CFrame = CFrame.new(Z)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.s = 0.3 + 0.7 * S.ease.back(a)
		end)
		S.say(B + UP * 6, "CHE CALDO TROPICALE!", cR, 0.7)
		S.show("sparkle", B + UP * 3, { c = cY, n = 8 })
		S.seq({
			{ 0.4, function()
				S.say(B + UP * 6, "FUUUH...", cY, 0.5)
				S.anim(0.4, function(a)
					st.open = 1.2 - 0.95 * a
					st.puff = 1 + 0.5 * a
				end)
			end },
			{ 0.8, function()
				local from = st.O
				S.anim(0.6, function(a)
					local tgt = S.ground((e.alive and G.pos(e)) or P) + UP * 10
					st.O = from:Lerp(tgt, S.ease.inOut(a))
					st.flip = math.pi * S.ease.inOut(a)
					st.col = 3.5 + 1.5 * a
				end)
			end },
			{ 1.4, function()
				P = S.ground((e.alive and G.pos(e)) or P)
				st.O = P + UP * 10
				S.warn(P, 4, 0.6, c)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SFFFF!", c = cY, size = 1 })
				S.show("smoke", P + UP * 1.5, { c = Color3.fromRGB(255, 170, 90), n = 10, r = 4 })
				S.show("ring", P + UP * 0.5, { c = cR, r = 4 })
				S.hit(u, P, 4, 6 * k, { knock = 10, burn = 1, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				local Q = S.ground((e.alive and G.pos(e)) or P)
				st.hookAt = Q
				S.warn(Q, 2.6, 0.5, c)
				local A = st.O - UP * 1
				S.anim(0.45, function(a)
					st.reach = A:Lerp(Q + UP * 2, S.ease.out(a))
				end)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.say(st.hookAt + UP * 6, "SI VOLA!", cR, 0.7)
				S.hit(u, st.hookAt, 2.6, 5 * k, { knock = 0, up = 32, fx = item.fx, bag = bag })
				local from = st.O
				local r0 = st.reach
				S.anim(0.35, function(a)
					st.O = from + UP * 4 * a
					st.reach = r0 + UP * 5 * a
				end)
			end },
			{ 3.0, function()
				st.reach = nil
				st.col = 3
				S.say(st.O, "PFFFRRR!", cY, 0.6)
				local from = st.O
				S.anim(0.8, function(a)
					local z = side * math.sin(a * 25) * 3 + d * math.cos(a * 19) * 2
					st.O = from + UP * 10 * a + z * a + side * 8 * a
					st.puff = 1.5 - 1.2 * a
				end, function()
					st.on = false
					S.fx("poof", { c = cR, pos = st.O, r = 2 })
					S.fade(cup, 0.2)
					S.fade(col, 0.2)
					S.fade(tip, 0.2)
					for i = 1, NP do
						S.fade(petals[i], 0.2)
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
			G.after(0.2, function()
				balloon(ps, item)
			end, "ibisco")
		end,
	}
end
