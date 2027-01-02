-- OCCHI COMPOSTI (stella N, shoot): il ventaglio di laser resta. Al primo colpo e poi ogni quattro attorno
-- al nemico si accendono sei LENTI ESAGONALI, come le faccette dell'occhio di una mosca: in ognuna c'e' una
-- pupilla che lo segue dovunque vada, "TI VEDO... SEI VOLTE!" (il cerchio e' l'avviso). Poi le faccette
-- sparano un raggio a turno, "ZIP! ZIP!", e alla fine tutte insieme: "FLASH!", il nemico resta abbagliato
-- e vede tutto a esagoni. Le lenti si rompono in mille tesserine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(190, 30, 40)
	local BLACK = Color3.fromRGB(20, 15, 20)
	local N = 6

	local function stare(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.occhiT = G.now() + 2.8
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local L = 2.7
		local lens = {}
		for i = 1, N do
			local a = (i - 1) * 2 * math.pi / N
			local l = { Q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6.5 + UP * 3.5, tiles = {}, s = 0 }
			for j = 1, 3 do
				l.tiles[j] = S.part({ size = Vector3.new(1.3, 2.25, 0.15), color = (i % 2 == 0) and cR or c, neon = true, transp = 0.25, life = L })
			end
			l.pupil = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = item.colors[2] or BLACK, life = L })
			lens[i] = l
		end
		local st = { look = P + UP * 3 }
		S.loop(function(dt, t)
			if not lens[1].pupil.Parent then
				return false
			end
			if e.alive then
				st.look = G.pos(e) + UP
			end
			for i = 1, N do
				local l = lens[i]
				local cf = CFrame.lookAt(l.Q, P + UP * 3)
				for j = 1, 3 do
					l.tiles[j].Size = Vector3.new(1.3, 2.25, 0.15) * math.max(0.05, l.s)
					l.tiles[j].CFrame = cf * CFrame.Angles(0, 0, j * math.pi / 3 + t * 0.5)
				end
				local to = st.look - l.Q
				local fl = to - cf.LookVector * to:Dot(cf.LookVector)
				if fl.Magnitude > 0.6 then
					fl = fl.Unit * 0.6
				end
				l.pupil.Size = Vector3.new(0.8, 0.8, 0.8) * math.max(0.05, l.s)
				l.pupil.CFrame = CFrame.new(l.Q + cf.LookVector * 0.25 + fl)
			end
			return true
		end, L)
		for i = 1, N do
			G.after(i * 0.06, function()
				S.anim(0.25, function(a)
					lens[i].s = S.ease.back(a)
				end)
			end, "occhi lente")
		end
		S.warn(P, 3.5, 1.2, c)
		S.say(P + UP * 8, "TI VEDO... SEI VOLTE!", cR, 0.9)
		-- un raggio a turno da ogni faccetta
		for i = 1, N do
			G.after(1 + i * 0.09, function()
				if not u.alive then
					return
				end
				S.fx("line", { c = c, from = lens[i].Q, to = P + UP * 1.5, w = 0.3 })
				if i % 2 == 1 then
					S.show("label", lens[i].Q + UP * 1.5, { tx = "ZIP!", c = c, size = 0.5 })
				end
				S.hit(u, P, 3.5, 1.2 * k, { knock = 2, fx = item.fx, bag = w })
			end, "occhi zip")
		end
		G.after(1.15, function()
			if u.alive then
				S.warn(P, 3.5, 0.7, c)
			end
		end, "occhi avviso")
		G.after(1.85, function()
			if not u.alive then
				return
			end
			for i = 1, N do
				S.fx("bolt", { c = c, from = lens[i].Q, to = P + UP * 2 })
			end
			S.show("label", P + UP * 6, { tx = "FLASH!", c = Color3.new(1, 1, 1), size = 1.3 })
			S.flash(P, Color3.new(1, 1, 1), 6)
			local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = w })
			for j = 1, #list do
				S.status(list[j].u, "confuse", 1.3, 1, u)
				S.show("glitch", list[j].u, { c = cR, c2 = c, dur = 1.2 })
			end
		end, "occhi flash")
		G.after(2.2, function()
			for i = 1, N do
				local l = lens[i]
				S.show("props", l.Q, { mode = "wedge", c = cR, c2 = c, n = 4, size = 0.4 })
				S.fade(l.pupil, 0.2)
				for j = 1, 3 do
					S.fade(l.tiles[j], 0.2)
				end
			end
		end, "occhi fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.occhiT or 0) then
				return
			end
			stare(ps, item, w)
		end,
	}
end
