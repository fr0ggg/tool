-- TATA (stella K, summon): la tata ti segue con merendine e cerotti e ti cura come sempre. Ogni tanto pero'
-- guarda il nemico e si preoccupa: "COPRITI, CHE FA FREDDO!". Una lunga sciarpa di lana a righe gli si
-- avvolge attorno dai piedi in su, giro dopo giro (il cerchio e' l'avviso), e lo impacchetta tutto.
-- Poi lei tira il capo della sciarpa: "E ORA A GIOCARE!", lui gira come una trottola, vola via e resta
-- confuso, mentre la sciarpa si srotola nell'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 130, 170)
	local CREAM = Color3.fromRGB(250, 245, 235)
	local N = 8

	local function scarf(me, t, rec)
		if rec.sciarpa or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or PINK
		local cB = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, cA)
		rec.sciarpa = true
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.5, 0.75, 1.7), color = (i % 2 == 0) and cB or cA, mat = "Fabric", transp = 1, life = 2.6 })
		end
		local tail = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cA, mat = "Fabric", transp = 1, life = 2.6 })
		local st = { n = 0, spin = 0, r = 1.7, lift = 0, fade = 0 }
		S.loop(function(dt)
			if not segs[1].Parent then
				return false
			end
			for i = 1, N do
				local s = segs[i]
				if i <= st.n then
					local a = i * 1.15 + st.spin
					local p = P + UP * (0.6 + i * 0.5 + st.lift * i * 0.3) + Vector3.new(math.cos(a), 0, math.sin(a)) * (st.r + st.lift * i * 0.6)
					local tan = Vector3.new(-math.sin(a), 0.15, math.cos(a))
					s.CFrame = CFrame.lookAt(p, p + tan)
					s.Transparency = st.fade
				end
			end
			if st.tug and me.model and me.model.Parent then
				local a = G.pos(me) + UP * 2.5
				local b = segs[N].Position
				local len = (b - a).Magnitude
				tail.Size = Vector3.new(0.35, 0.35, math.max(len, 0.5))
				tail.CFrame = CFrame.lookAt((a + b) / 2, b)
				tail.Transparency = st.fade
			elseif tail.Parent then
				tail.Transparency = 1
			end
			return S.alive(rec)
		end, 2.6)
		S.pose(me.model, "ArmR", CFrame.Angles(-1.2, 0, 0), 0.25)
		S.say(me.model, "COPRITI, CHE FA FREDDO!", cA, 0.9)
		S.warn(P, 3, 1.6, c)
		S.anim(1, function(a)
			st.n = math.floor(a * N + 0.5)
			st.spin = a * 0.8
		end)
		S.seq({
			{ 1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "IMPACCHETTATO!", c = cB, size = 0.9 })
				S.hit(me, P, 3, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
			end },
			{ 1.2, function()
				st.tug = true
				S.say(me.model, "E ORA A GIOCARE!", cA, 0.7)
				S.pose(me.model, "ArmR", CFrame.Angles(-0.4, 0, 0), 0.2)
			end },
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "GIRA GIRA!", c = cA, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "*", c = cB, n = 6, mode = "spin" })
				local _, list = S.hit(me, P, 3.2, 7 * k, { knock = 24, up = 10, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
				end
				st.tug = false
				S.anim(0.6, function(a)
					st.spin = 0.8 + a * 9
					st.lift = a
					st.fade = a
				end)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
			end },
			{ 2.4, function()
				rec.sciarpa = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.8,
				fn = function(me, t)
					return scarf(me, t, rec)
				end,
			}
		end,
	}
end
