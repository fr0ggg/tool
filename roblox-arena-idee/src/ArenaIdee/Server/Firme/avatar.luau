-- AVATAR (stella G, trasformazione): entri nel tuo eroe digitale come sempre. Appena dentro, sopra il nemico
-- si apre il pannello olografico dell'EDITOR DEL PERSONAGGIO, con tre cursori. "MODIFICA PERSONAGGIO!": il
-- primo cursore scende a zero, "VELOCITA': 0", e lui rallenta; il secondo, "PESO: 0", e lui si mette a
-- galleggiare in aria; poi il terzo scatta in fondo, "GRAVITA': MAX!", e giu' a terra: "TUNF!" (cerchio d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOLO = Color3.fromRGB(80, 200, 255)
	local KNOB = Color3.fromRGB(255, 240, 120)

	local function editor(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or HOLO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.2
		local panel = S.part({ size = Vector3.new(7, 5, 0.2), color = c, neon = true, transp = 0.75, life = L })
		local rails, knobs = {}, {}
		for i = 1, 3 do
			rails[i] = S.part({ size = Vector3.new(5.4, 0.25, 0.25), color = c, neon = true, transp = 0.3, life = L })
			knobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = KNOB, neon = true, life = L })
		end
		-- v[i]: posizione del cursore i (0 = sinistra, 1 = destra); y: altezza del pannello
		local st = { v = { 0.7, 0.6, 0.3 }, y = -6 }
		S.loop(function(dt, t)
			if not panel.Parent then
				return false
			end
			local C = P + UP * (9 + st.y) + UP * math.sin(t * 2) * 0.15
			local F = CFrame.lookAt(C, C - d)
			panel.CFrame = F
			for i = 1, 3 do
				local row = F * CFrame.new(0, 1.5 - (i - 1) * 1.5, -0.2)
				rails[i].CFrame = row
				knobs[i].CFrame = row * CFrame.new(-2.7 + 5.4 * st.v[i], 0, 0)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -6 * (1 - S.ease.out(a))
		end)
		S.say(u.model, "MODIFICA PERSONAGGIO!", c, 0.8)
		S.show("beamto", P + UP * 9, { c = c, from = G.pos(u) + UP * 3, dur = 0.5 })
		S.warn(P, 4, 0.7, c)
		local function slide(i, to, time)
			local from = st.v[i]
			S.anim(time, function(a)
				st.v[i] = from + (to - from) * a
			end)
		end
		S.seq({
			{ 0.4, function()
				slide(1, 0, 0.3)
				S.show("label", P + UP * 12.5, { tx = "VELOCITA': 0", c = KNOB, size = 0.8 })
			end },
			{ 0.7, function()
				if not (u.alive and e.alive) then
					return
				end
				S.hit(u, P, 4, 3 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = bag })
				S.show("glyphs", P + UP * 2, { tx = "...", c = c, n = 3, mode = "rise" })
				S.warn(P, 4, 0.6, c)
			end },
			{ 1.0, function()
				slide(2, 0, 0.3)
				S.show("label", P + UP * 12, { tx = "PESO: 0", c = KNOB, size = 0.9 })
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 4, 3 * k, { knock = 0, up = 26, fx = item.fx, bag = bag })
				S.show("sparkle", P + UP * 3, { c = c, n = 8 })
				S.warn(P, 4.5, 0.65, c)
			end },
			{ 1.75, function()
				S.say(P + UP * 13, "E ADESSO...", c, 0.5)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				slide(3, 1, 0.08)
				S.show("label", P + UP * 12, { tx = "GRAVITA': MAX!", c = KNOB, size = 1.1 })
				S.shake(P, 1.2)
				S.show("label", P + UP * 5, { tx = "TUNF!", c = c, size = 1.4 })
				S.fx("thud", { pos = P, r = 4.5 })
				local _, list = S.hit(u, P + UP * 4, 4.5, 10 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.show("glyphs", list[i].u, { tx = "*", c = c, n = 3, mode = "orbit", dur = 1 })
				end
			end },
			{ 2.5, function()
				S.show("label", P + UP * 12, { tx = "SALVATO!", c = c, size = 0.8 })
				S.fade(panel, 0.4)
				for i = 1, 3 do
					S.fade(rails[i], 0.4)
					S.fade(knobs[i], 0.4)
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
			editor(ps, item)
		end,
	}
end
