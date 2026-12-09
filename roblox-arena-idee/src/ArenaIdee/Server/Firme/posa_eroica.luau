-- POSA EROICA (stella Q, buff): mani sui fianchi, mantello al vento, e tutta la squadra si carica come
-- sempre. In piu' la posa e' cosi' bella che si accendono i RIFLETTORI: tre fari spuntano da terra attorno a
-- te e ti illuminano, "OOOH!". Poi uno alla volta girano il fascio sul nemico, "E QUELLO CHI E'?", e i tre
-- cerchi di luce gli si stringono addosso finche' resta abbagliato (l'avviso). Dal cielo scende il premio,
-- una grande STELLA DORATA che gli rimbalza in testa, "TOING!", e vola da te: "LA STELLA SEI TU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(250, 205, 60)
	local DARK = Color3.fromRGB(40, 40, 50)
	local LIGHT = Color3.fromRGB(255, 245, 190)

	local function act(ps, item)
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
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.5
		local lamps = {}
		for i = 1, 3 do
			local ang = math.atan2(d.Z, d.X) + math.pi + (i - 2) * 1.1
			local base = O + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4.5
			local ring = (i - 2) * 2.1
			lamps[i] = {
				base = base,
				stand = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.4, 0.4), color = DARK, mat = "Metal", life = L }),
				head = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.3, 1.3), color = DARK, mat = "Metal", life = L }),
				beam = S.part({ size = Vector3.new(0.9, 0.9, 1), color = LIGHT, neon = true, transp = 0.65, life = L }),
				spot = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.6, 2.6), color = LIGHT, neon = true, transp = 0.5, life = L }),
				aim = O,
				off = Vector3.new(-d.Z, 0, d.X) * ring + d * (1.2 - math.abs(ring) * 0.3),
				turn = 0,
			}
		end
		local st = { y = -2, squeeze = 1 }
		S.loop(function(dt, t)
			if not lamps[1].head.Parent then
				return false
			end
			for i = 1, 3 do
				local l = lamps[i]
				local top = l.base + UP * (1.6 + st.y)
				local target = O:Lerp(P + l.off * st.squeeze, l.turn)
				local face = target - top
				l.stand.CFrame = CFrame.new(l.base + UP * (0.8 + st.y)) * CFrame.Angles(0, 0, math.pi / 2)
				l.head.CFrame = CFrame.lookAt(top, target) * CFrame.Angles(0, math.pi / 2, 0)
				if face.Magnitude > 0.5 then
					l.beam.Size = Vector3.new(0.9, 0.9, face.Magnitude)
					l.beam.CFrame = CFrame.lookAt(top + face / 2, target)
				end
				l.spot.CFrame = CFrame.new(target + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = -2 * (1 - S.ease.back(a))
		end)
		S.say(G.pos(u) + UP * 5, "OOOH!", LIGHT, 0.7)
		S.show("sparkle", u, { c = cG, c2 = LIGHT, n = 14 })
		-- i fari si girano uno alla volta sul nemico
		for i = 1, 3 do
			G.after(0.45 + (i - 1) * 0.25, function()
				if i == 1 then
					S.say(P + UP * 7, "E QUELLO CHI E'?", LIGHT, 0.8)
					S.warn(P, 3.6, 1.1, c)
				end
				S.anim(0.3, function(a)
					lamps[i].turn = S.ease.inOut(a)
				end)
			end, "posa faro")
		end
		G.after(1.3, function()
			S.anim(0.3, function(a)
				st.squeeze = 1 - a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ABBAGLIATO!", c = LIGHT, size = 0.9 })
				S.flash(P + UP * 2, LIGHT, 4)
				S.hit(u, P, 3.6, 3 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
			end)
		end, "posa stringe")
		-- la stella-premio scende e rimbalza
		G.after(1.4, function()
			if not u.alive then
				return
			end
			local ok, star = pcall(S.prop, "symbol", "star", { cG, cG }, 3)
			if not (ok and star) then
				return
			end
			S.remove(star, 2.2)
			S.warn(P, 3.8, 0.75, c)
			local top = P + UP * 16
			S.anim(0.75, function(a)
				S.place(star, CFrame.new(top:Lerp(P + UP * 4.5, a * a)) * CFrame.Angles(0, a * 12, 0))
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7.5, { tx = "TOING!", c = cG, size = 1.3 })
				S.show("confetti", P + UP * 4, { c = cG, c2 = LIGHT, n = 12 })
				S.hit(u, P, 3.8, 8 * k, { knock = 12, fx = item.fx, bag = bag })
				local from = P + UP * 4.5
				S.anim(0.7, function(a)
					if star.Parent and u.alive then
						S.place(star, CFrame.new(from:Lerp(G.pos(u) + UP * 5, a) + UP * (6 * math.sin(a * math.pi))) * CFrame.Angles(0, a * 8, 0))
					end
				end, function()
					if u.alive then
						S.say(G.pos(u) + UP * 6, "LA STELLA SEI TU!", cG, 0.8)
					end
					S.fade(star, 0.4)
				end)
			end)
		end, "posa stella")
		G.after(3, function()
			for i = 1, 3 do
				for _, p in ipairs({ lamps[i].stand, lamps[i].head, lamps[i].beam, lamps[i].spot }) do
					S.fade(p, 0.4)
				end
			end
		end, "posa fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				act(ps, item)
			end, "posa_eroica")
		end,
	}
end
