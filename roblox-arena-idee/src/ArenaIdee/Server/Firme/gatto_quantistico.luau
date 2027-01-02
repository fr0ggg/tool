-- GATTO QUANTISTICO (stella O, summon): i due gatti escono dalla scatola e graffiano come sempre. In piu'
-- ogni tanto davanti al nemico spunta una scatola di cartone che dondola: "MIAO?". Il gatto e' dappertutto
-- e da nessuna parte! Attorno al nemico tre musetti di gatto sfarfallano, ci sono e non ci sono: "QUI?",
-- "O QUI?", "O QUI?" (il cerchio e' l'avviso). Poi "GUARDO!": la scatola si apre e tutti e tre i gatti
-- saltano su di lui nello stesso istante, "MIAO-ZAP!", lasciando tre graffi luminosi per terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(200, 155, 95)
	local FUR = Color3.fromRGB(150, 150, 160)
	local PINK = Color3.fromRGB(255, 120, 200)

	local function box(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[1] or FUR
		local c = G.fxColor(item.fx, PINK)
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local B = P - d * 4.5
		local body = S.part({ size = Vector3.new(3, 2.4, 3), color = CARD, mat = "Cardboard", life = L, cf = S.face(B + UP * 1.2, d) })
		local flaps = {}
		for i = 1, 2 do
			flaps[i] = S.part({ size = Vector3.new(1.5, 0.12, 3), color = CARD, mat = "Cardboard", life = L })
		end
		local heads = {}
		for i = 1, 3 do
			local h = { f = i * math.pi * 2 / 3 }
			h.head = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.4, 1.4), color = cF, transp = 1, life = L })
			h.e1 = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.7, 0.6), color = cF, transp = 1, life = L })
			h.e2 = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.7, 0.6), color = cF, transp = 1, life = L })
			heads[i] = h
		end
		local st = { open = 0, rock = 1, ghost = false, pull = 0 }
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local cf = S.face(B + UP * 1.2, d) * CFrame.Angles(0, 0, math.sin(tt * 14) * 0.12 * st.rock)
			body.CFrame = cf
			for i = 1, 2 do
				local sg = i == 1 and 1 or -1
				flaps[i].CFrame = cf * CFrame.new(sg * 1.5, 1.2, 0) * CFrame.Angles(0, 0, sg * st.open * 2.2) * CFrame.new(-sg * 0.75, 0, 0)
			end
			local tp = t.alive and G.pos(t) or P + UP * 3
			for i = 1, 3 do
				local h = heads[i]
				local r = 3.6 * (1 - st.pull)
				local hp = tp + Vector3.new(math.cos(h.f + tt), 0, math.sin(h.f + tt)) * r + UP * (0.5 + math.sin(tt * 6 + i) * 0.3)
				local hc = CFrame.lookAt(hp, Vector3.new(tp.X, hp.Y, tp.Z))
				h.head.CFrame = hc
				h.e1.CFrame = hc * CFrame.new(-0.45, 0.75, 0)
				h.e2.CFrame = hc * CFrame.new(0.45, 0.75, 0)
				if st.ghost then
					-- c'e' o non c'e'? sfarfalla
					local tr = (math.random() < 0.5) and 0.25 or 0.85
					h.head.Transparency = tr
					h.e1.Transparency = tr
					h.e2.Transparency = tr
				end
			end
			return S.alive(rec)
		end, L)
		S.say(body, "MIAO?", CARD, 0.6)
		local words = { "QUI?", "O QUI?", "O QUI?" }
		S.seq({
			{ 0.5, function()
				st.rock = 0
				st.ghost = true
				S.warn(P, 4, 0.8, c)
				for i = 1, 3 do
					G.after((i - 1) * 0.18, function()
						S.show("label", heads[i].head.Position + UP * 2, { tx = words[i], c = cF, size = 0.7 })
					end, "gatto qui")
				end
			end },
			{ 1.0, function()
				st.open = 1
				S.say(body, "GUARDO!", c, 0.5)
				S.show("glyphs", B + UP * 3, { tx = "?!", c = c, mode = "burst", n = 5 })
			end },
			{ 1.05, function()
				S.anim(0.22, function(a)
					st.pull = a
				end)
			end },
			{ 1.3, function()
				st.ghost = false
				for i = 1, 3 do
					S.remove(heads[i].head)
					S.remove(heads[i].e1)
					S.remove(heads[i].e2)
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "MIAO-ZAP!", c = c, size = 1.3 })
				S.fx("pop", { c = cF, pos = P + UP * 2, r = 3 })
				for i = 1, 3 do
					local o = side * (i - 2) * 0.9
					S.part({ size = Vector3.new(0.3, 0.1, 5), color = c, neon = true, transp = 0.2, life = 1.2, cf = CFrame.lookAt(P + o + UP * 0.08, P + o + UP * 0.08 + d + side * 0.4) })
				end
				S.hit(me, P, 4, 8 * k, { knock = 16, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.2, function()
				S.say(body, "PRRR...", CARD, 0.4)
				S.fx("poof", { c = CARD, pos = B + UP, r = 2.5 })
				S.remove(body, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- la scatola la porta solo il primo gatto
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 26,
				pause = 2.4,
				fn = function(me, t)
					return box(me, t, rec)
				end,
			}
		end,
	}
end
