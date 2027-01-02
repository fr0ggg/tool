-- DITISCO (stella N, mount): il ditisco nuota sul prato e lascia la scia scivolosa come sempre. Ogni tanto
-- pero' tira fuori i suoi due remi pelosi e REMA: "UNO!" "DUE!" "TRE!", e a ogni bracciata davanti a lui
-- si alza un'onda d'acqua sempre piu' alta (la corsia azzurra e' l'avviso). Poi ci sale sopra e la cavalca
-- come un surfista fino al nemico: "SPLAAASH!", lo travolge e lo lascia fradicio e scivoloso. Per finire
-- tira fuori da sotto le ali la sua BOLLA D'ARIA per respirare, che sale e scoppia: "BLUB!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 255)
	local FOAM = Color3.fromRGB(235, 250, 255)
	local OAR = Color3.fromRGB(120, 90, 40)

	local function surf(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local h = S.height(model)
		local hv = me.hover or 0
		S.hold(me, 3.4)
		local O = me.pos
		local d = G.flatDir(O, G.pos(t))
		local st = { row = 0, wave = 0.6, ride = 0 }
		local oars = {}
		for i = 1, 2 do
			oars[i] = S.part({ size = Vector3.new(h * 0.9, 0.15, h * 0.35), color = item.colors[2] or OAR, life = 2.4 })
		end
		local wave = S.part({ shape = "Cylinder", size = Vector3.new(h * 1.6, 1, 1), color = c, transp = 0.25, mat = "Glass", life = 2.4 })
		local foam = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = FOAM, life = 2.4 })
		S.loop(function()
			if not (wave.Parent and me.alive) then
				return false
			end
			me.facing = d
			local cf = S.face(me.pos, d)
			for i = 1, 2 do
				local sg = i == 1 and -1 or 1
				oars[i].CFrame = cf * CFrame.new(sg * h * 0.35, h * 0.3, 0) * CFrame.Angles(0, sg * (st.row - 0.5) * 1.4, 0) * CFrame.new(sg * h * 0.45, 0, 0)
			end
			local s = st.wave * h * 0.6
			local wp = me.pos + d * (h * 0.8 + s * 0.4) + UP * (s * 0.35 - st.ride * 0.3)
			wave.Size = Vector3.new(h * 1.6, s, s)
			wave.CFrame = S.face(wp, d)
			foam.Size = Vector3.new(1, 1, 1) * (0.4 + s * 0.3)
			foam.Position = wp + UP * (s * 0.45) + d * (s * 0.2)
			return true
		end, 2.4)
		local words = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", me.pos + UP * (h + 2), { tx = words[i], c = c, size = 0.7 + i * 0.1 })
				local from = me.pos
				S.anim(0.3, function(a)
					st.row = a
					st.wave = 0.6 + (i - 1 + a) * 0.5
					if me.alive then
						me.pos = S.ground(from + d * (1.2 * a))
					end
				end, function()
					st.row = 0
				end)
			end, "ditisco remata")
		end
		local P
		S.seq({
			{ 0.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				P = S.ground(t.alive and G.pos(t) or (O + d * 12))
				d = G.flatDir(me.pos, P)
				S.fx("line", { c = c, from = me.pos + UP * 0.2, to = P + d * 3 + UP * 0.2, w = h * 1.4 })
				S.warn(P, 3.4, 0.95, c)
			end },
			-- cavalca l'onda fino al nemico
			{ 1.35, function()
				if not (P and me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "SURF!", FOAM, 0.5)
				local from = me.pos
				local Z = S.ground(P + d * 2)
				local seen = {}
				local last = from + UP
				S.anim(0.45, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from:Lerp(Z, S.ease.inOut(a)))
					me.pos = p
					me.hover = hv + math.sin(a * math.pi) * 2.5
					st.ride = a
					S.sweep(me, last, p + d * h * 0.8 + UP, 3, 8 * k, { knock = 42, up = 8, slow = 1.5, fx = item.fx, bag = rec }, seen)
					last = p + d * h * 0.8 + UP
				end, function()
					me.hover = hv
					S.remove(wave)
					S.remove(foam)
					S.show("label", Z + UP * 5, { tx = "SPLAAASH!", c = c, size = 1.3 })
					S.fx("geyser", { c = c, pos = Z, r = 3 })
					S.show("ring", Z + UP * 0.3, { c = FOAM, r = 4 })
					for i = 1, 2 do
						S.fade(oars[i], 0.3)
					end
				end)
			end },
			-- la bolla d'aria
			{ 2.1, function()
				if not (me.alive and model.Parent) then
					return
				end
				local b = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * h * 0.4, color = Color3.fromRGB(215, 235, 255), mat = "Glass", transp = 0.4, life = 1.2, pos = me.pos + UP * (h * 0.9) - d * h * 0.4 })
				S.fly(b, b.Position, b.Position + UP * 5, 0.9, 0, function()
					S.show("label", b.Position + UP, { tx = "BLUB!", c = FOAM, size = 0.8 })
					S.fx("pop", { c = FOAM, pos = b.Position, r = 1.5 })
					S.remove(b)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return surf(me, t, rec)
				end,
			}
		end,
	}
end
