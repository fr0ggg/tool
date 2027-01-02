-- TECNICO INFORMATICO (stella O, summon): il tecnico gentile che ti cura resta. Ogni tanto si ferma, alza il
-- dito e fa scivolare sotto il nemico un enorme TASTO DI ACCENSIONE luminoso: "HAI PROVATO A SPEGNERE...?"
-- (il cerchio e' l'avviso). Il tasto si schiaccia, CLIC: il simbolo si spegne, il nemico diventa grigio e
-- resta fermo, "OFF". Poi "...E RIACCENDERE!": il tasto rimbalza su come una molla e lo sbalza in aria,
-- "ON!", e il tecnico soddisfatto: "TUTTO A POSTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(45, 50, 60)
	local CYAN = Color3.fromRGB(90, 220, 255)
	local OFF = Color3.fromRGB(110, 110, 115)

	local function button(me, t, rec)
		if rec.tiBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.tiBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or CYAN
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(t))
		local from = S.ground(G.pos(me))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.8
		S.hold(me, 1.8)
		S.pose(me.model, "ArmR", CFrame.Angles(-2.6, 0, 0), 0.2)
		S.say(me.model, "HAI PROVATO A SPEGNERE...?", cA, 1)
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 6, 6), color = DARK, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 6.6, 6.6), color = cA, life = L })
		local sym = {}
		for i = 1, 7 do
			sym[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cA, neon = true, life = L })
		end
		local bar = S.part({ size = Vector3.new(0.6, 0.3, 1.8), color = cA, neon = true, life = L })
		local all = { disc, rim, bar }
		for i = 1, 7 do
			all[#all + 1] = sym[i]
		end
		-- at = dove sta il tasto, y = alzato/schiacciato
		local st = { at = from, y = 0 }
		S.loop(function()
			if not disc.Parent then
				return false
			end
			local b = st.at + UP * st.y
			disc.CFrame = CFrame.new(b + UP * 0.45) * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = CFrame.new(b + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 7 do
				local a = math.pi * (0.35 + 1.3 * (i - 1) / 6)
				local o = d * math.cos(a) * 1.8 + Vector3.new(-d.Z, 0, d.X) * math.sin(a) * 1.8
				sym[i].CFrame = CFrame.new(b + UP * 0.85 + o)
			end
			bar.CFrame = CFrame.lookAt(b + UP * 0.9 + d * 1.1, b + UP * 0.9 + d * 3)
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.at = from:Lerp(P, S.ease.out(a))
		end)
		S.warn(P, 3.4, 0.7, c)
		local function setLight(col, neon)
			for i = 1, 7 do
				sym[i].Color = col
				sym[i].Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
			bar.Color = col
			bar.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.1, function(a)
					st.y = -0.25 * a
				end)
				setLight(OFF, false)
				S.show("label", P + UP * 6, { tx = "CLIC! OFF", c = OFF, size = 1 })
				local _, list = S.hit(me, P, 3.4, 4 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.show("tint", list[i].u, { c = OFF, dur = 0.9 })
				end
				S.warn(P, 3.6, 0.8, c)
			end },
			{ 1.0, function()
				S.say(me.model, "...E RIACCENDERE!", cA, 0.8)
			end },
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				setLight(cA, true)
				S.anim(0.35, function(a)
					st.y = 2.4 * math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 7, { tx = "ON!", c = cA, size = 1.4 })
				S.show("sparkle", P + UP * 1, { c = cA, n = 6 })
				S.hit(me, P, 3.6, 6 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
			end },
			{ 1.9, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmR", CFrame.new(), 0.2)
					S.say(me.model, "TUTTO A POSTO!", cA, 0.8)
				end
			end },
			{ 2.3, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
					end
				end
				rec.tiBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.tiN = (rec.tiN or 0) + 1
			if rec.tiN ~= 1 then
				return
			end
			u.special = {
				every = 6,
				range = 34,
				pause = 1,
				next = G.now() + 0.7,
				fn = function(me, t)
					return button(me, t, rec)
				end,
			}
		end,
	}
end
