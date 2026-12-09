-- ITTIOSAURO (stella I, summon): i tre rettili-delfino sfrecciano e spingono come sempre. A turno uno si
-- ferma e spalanca gli OCCHIONI enormi, fatti per vedere al buio degli abissi: si accendono come fari,
-- "TI VEDO!", e due fasci di luce inchiodano il nemico (cerchio a terra). Lampo: "ABBAGLIATO!" e il
-- nemico resta li' accecato un attimo. Subito dopo l'ittiosauro parte come un siluro tra le bollicine,
-- "ZOOOM!", e lo travolge passando oltre.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 250, 200)
	local BUBBLE = Color3.fromRGB(190, 230, 255)

	local function eyes(me, t, rec)
		local model = me.model
		if me.staring or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LIGHT)
		local hgt = S.height(model)
		me.staring = true
		S.hold(me, 2.4)
		me.facing = G.flatDir(G.pos(me), G.pos(t))
		local eye, beam = {}, {}
		for i = 1, 2 do
			eye[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = LIGHT, neon = true, life = 2.2 })
			beam[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = c, neon = true, transp = 1, life = 1.6 })
		end
		local st = { s = 0.3, P = nil }
		S.anim(0.4, function(a)
			st.s = 0.3 + 0.9 * S.ease.back(a)
		end)
		S.loop(function(dt, tt)
			if not (eye[1].Parent and me.alive and model.Parent) then
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local sd = Vector3.new(-f.Z, 0, f.X)
			local headP = G.pos(me) + UP * hgt * 0.45 + f * hgt * 0.7
			for i = 1, 2 do
				local p = headP + sd * ((i == 1) and 0.5 or -0.5) * hgt * 0.4
				eye[i].Size = Vector3.new(st.s, st.s, st.s)
				eye[i].CFrame = CFrame.new(p)
				if st.P and beam[i].Parent then
					local q = st.P + UP * 1.5
					beam[i].Size = Vector3.new(0.3, 0.3, (q - p).Magnitude)
					beam[i].CFrame = CFrame.lookAt((p + q) / 2, q)
				end
			end
			return tt < 2.1
		end, 2.2)
		S.say(model, "OCCHIONI!", c, 0.6)
		local P
		S.seq({
			-- i fari inchiodano il nemico
			{ 0.45, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				P = S.ground(G.pos(t))
				st.P = P
				for i = 1, 2 do
					beam[i].Transparency = 0.5
				end
				S.warn(P, 3.2, 0.8, c)
				S.show("spot", P, { c = LIGHT, dur = 0.8 })
				S.say(model, "TI VEDO!", c, 0.6)
			end },
			-- lampo accecante
			{ 1.25, function()
				if not (P and me.alive and S.alive(rec)) then
					return
				end
				S.show("flash", P, { c = LIGHT, r = 10 })
				S.show("label", P + UP * 6, { tx = "ABBAGLIATO!", c = c, size = 1 })
				S.hit(me, P, 3.2, 2 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
				for i = 1, 2 do
					S.remove(beam[i])
				end
			end },
			-- il siluro
			{ 1.4, function()
				if not (P and me.alive and S.alive(rec) and model.Parent) then
					return
				end
				local O = S.ground(G.pos(me))
				local d = G.flatDir(O, P)
				local E = P + d * 6
				me.facing = d
				S.show("label", O + UP * 5, { tx = "ZOOOM!", c = BUBBLE, size = 1.1 })
				local seen, last = {}, O + UP * 1.5
				S.anim(0.35, function(a)
					if not (me.alive and model.Parent) then
						return
					end
					me.pos = S.ground(O:Lerp(E, a))
					local p = me.pos + UP * 1.5
					S.sweep(me, last, p, 2.6, 7 * k, { knock = 45, up = 8, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					S.show("props", G.pos(me) + UP, { c = BUBBLE, n = 6, mode = "ball" })
				end)
			end },
			{ 2.0, function()
				for i = 1, 2 do
					if eye[i].Parent then
						S.fade(eye[i], 0.3)
					end
				end
			end },
			{ 2.3, function()
				me.staring = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.ittioN = (rec.ittioN or 0) + 1
			u.special = {
				every = 8,
				range = 26,
				pause = 2.2,
				next = G.now() + 0.4 + (rec.ittioN - 1) * 2.6,
				fn = function(me, t)
					return eyes(me, t, rec)
				end,
			}
		end,
	}
end
