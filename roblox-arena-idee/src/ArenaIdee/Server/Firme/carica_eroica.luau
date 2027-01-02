-- CARICA EROICA (stella Q, move): corri a testa bassa e travolgi la fila come sempre. Ma alla fine della corsa
-- arriva il VENTO DRAMMATICO, quello che agli eroi non manca mai: il mantello si slaccia, "VAI, MANTELLO!",
-- si pianta davanti al nemico e si gonfia come una vela gigante. Tre folate eroiche, ognuna annunciata
-- dalla vela che si tende (il cerchio avvisa): "FIUU!", "FIUUU!" e "VWOOOSH!", che lo spazzano via tra
-- foglie e polvere. Poi il mantello torna svolazzando sulle tue spalle: "BENTORNATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 35, 45)
	local BLUE = Color3.fromRGB(40, 80, 200)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local LEAF = Color3.fromRGB(120, 190, 70)
	local GUSTS = { { 1.05, "FIUU!", 3, 12 }, { 1.65, "FIUUU!", 4, 16 }, { 2.3, "VWOOOSH!", 8, 34 } }

	local function cape(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, GOLD)
		local L = 3.6
		local segs = {}
		for i = 1, 3 do
			segs[i] = S.part({ size = Vector3.new(3.4, 0.15, 1.5), color = (i == 2) and cB or cR, mat = "Fabric", life = L })
		end
		-- mode: "back" sulle spalle, "sail" vela piantata; st.s = grandezza, st.puff = quanto si gonfia
		local st = { mode = "back", p = G.pos(u), d = Vector3.new(0, 0, -1), s = 1, puff = 0 }
		S.loop(function(dt, t)
			if not (segs[1].Parent and u.alive) then
				return false
			end
			if st.mode == "back" then
				local cf = u.root.CFrame
				st.d = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
				st.p = cf.Position + UP * 1.6 - st.d * 0.6
			end
			local base = S.face(st.p, st.d)
			for i = 1, 3 do
				local wave = math.sin(t * 14 - i) * 0.35
				if st.mode == "back" then
					segs[i].Size = Vector3.new(3.4, 0.15, 1.5)
					segs[i].CFrame = base * CFrame.new(0, -i * 0.9, i * 0.5) * CFrame.Angles(1.1 + wave, 0, 0)
				else
					-- vela in piedi: le fasce si gonfiano in avanti, quella di mezzo di piu'
					local bulge = st.puff * (2 - math.abs(i - 2)) * 1.4 + wave * 0.3
					segs[i].Size = Vector3.new(3.4 * st.s, 0.2, 1.6 * st.s)
					segs[i].CFrame = base * CFrame.new(0, (4 - i) * 1.5 * st.s, -bulge) * CFrame.Angles(math.pi / 2, 0, 0)
				end
			end
			return true
		end, L)
		local P, Q, d
		S.seq({
			{ 0.35, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 14))
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = st.d
				end
				Q = S.ground(P - d * 6)
				S.say(u.model, "VAI, MANTELLO!", cR, 0.7)
				S.show("label", G.pos(u) + UP * 7, { tx = "VENTO DRAMMATICO!", c = c, size = 1 })
				st.mode = "sail"
				st.d = d
				local from = st.p
				S.anim(0.5, function(a)
					st.p = from:Lerp(Q, a) + UP * (3 * math.sin(a * math.pi))
					st.s = 1 + 1.2 * a
				end)
			end },
		})
		for g = 1, 3 do
			local gu = GUSTS[g]
			S.seq({
				{ gu[1] - 0.55, function()
					if not (P and u.alive) then
						return
					end
					S.warn(P, 4 + g * 0.5, 0.55, c)
					S.anim(0.5, function(a)
						st.puff = -0.4 * a
					end)
				end },
				{ gu[1], function()
					if not (P and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.puff = -0.4 + (1.4 + g * 0.2) * S.ease.out(a)
					end)
					S.show("label", P + UP * (6 + g), { tx = gu[2], c = c, size = 0.9 + g * 0.2 })
					S.fx("cone", { c = Color3.fromRGB(230, 240, 255), dir = d, from = Q + UP * 2, range = 16 })
					S.show("props", P + UP * 2, { mode = "wedge", c = LEAF, c2 = GOLD, n = 3 + g * 2, size = 0.4 })
					S.cone(u, Q, d, 16, 55, gu[3] * k, { knock = gu[4], up = (g == 3) and 8 or 2, fx = item.fx, bag = bag })
				end },
			})
		end
		S.seq({
			{ 2.75, function()
				if not u.alive then
					return
				end
				local from = st.p
				local s0 = st.s
				st.puff = 0
				S.anim(0.5, function(a)
					st.p = from:Lerp(u.root.Position + UP * 1.6, a)
					st.s = s0 + (1 - s0) * a
				end, function()
					st.mode = "back"
					S.say(u.model, "BENTORNATO!", cB, 0.6)
				end)
			end },
			{ 3.4, function()
				for i = 1, 3 do
					S.fade(segs[i], 0.2)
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
			cape(ps, item)
		end,
	}
end
