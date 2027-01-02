-- RISACCA (stella I, force): la corrente che fa girare i nemici resta. Al primo colpo e poi ogni terzo, sotto
-- il nemico si stende una striscia di mare con le righe di schiuma che scorrono AL CONTRARIO, verso il largo:
-- "CORRENTE!", e lui viene trascinato via. In fondo al largo si alza un'onda che si arriccia... e lo
-- ributta a riva verso di te con uno "SCIAAAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 205, 150)

	local function rip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		local k = S.mul(item)
		local sea = item.colors[1] or Color3.fromRGB(40, 170, 160)
		local foam = item.colors[2] or Color3.fromRGB(245, 250, 250)
		local c = G.fxColor(item.fx, sea)
		local from = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 22))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 12
		local A = P - d * 3
		local E = P + d * L
		local mid = (A + E) / 2 + UP * 0.08
		local len = (E - A).Magnitude
		local strip = S.part({ size = Vector3.new(5, 0.12, len), cf = S.face(mid, d), color = sea, transp = 0.3, mat = "Glass", life = 2.2 })
		local shore = S.part({ size = Vector3.new(5.4, 0.1, 1.2), cf = S.face(A + UP * 0.06, d), color = SAND, mat = "Sand", life = 2.2 })
		local bars = {}
		for i = 1, 4 do
			bars[i] = S.part({ size = Vector3.new(4.4, 0.18, 0.5), color = foam, life = 2.2 })
		end
		S.warn(E, 5, 1.3, c)
		S.warn(P, 3.5, 1.3, foam)
		S.say(P + UP * 5, "CORRENTE!", foam, 0.9)
		local st = { pull = true, hit = false }
		S.loop(function(dt, t)
			if not strip.Parent then
				return false
			end
			for i = 1, 4 do
				local f = ((t * 0.9 + i / 4) % 1)
				bars[i].CFrame = S.face(A + d * (len * f) + UP * 0.16, d)
			end
			if st.pull and e and e.alive and t > 0.15 and t < 1.2 then
				local tp = G.pos(e)
				if G.hitDist(e, A, E) <= 4 then
					G.pull(e, d * 14 * dt)
				end
				if not st.hit and t > 0.6 then
					st.hit = true
					S.line(u, A, E, 2.5, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = w })
					S.show("bubble", tp + UP * 3, { c = foam, n = 6 })
				end
			end
			return t < 2.1
		end, 2.2)
		-- l'onda in fondo che si alza e si arriccia verso riva
		local wave = S.part({ size = Vector3.new(9, 0.5, 1.4), color = sea, transp = 0.2, mat = "Glass", life = 2.2 })
		local crest = S.part({ size = Vector3.new(9.2, 0.6, 0.8), color = foam, life = 2.2 })
		local base = E + d * 2
		S.anim(1.25, function(a)
			if not wave.Parent then
				return
			end
			local h = 0.5 + 7 * S.ease.out(math.min(1, a / 0.7))
			local tilt = a > 0.7 and ((a - 0.7) / 0.3) * 1.1 or 0
			local cf = S.face(base, -d) * CFrame.Angles(-tilt, 0, 0)
			wave.Size = Vector3.new(9, h, 1.4)
			wave.CFrame = cf * CFrame.new(0, h / 2, 0)
			crest.CFrame = cf * CFrame.new(0, h, -0.4)
		end, function()
			if not (u.alive and wave.Parent) then
				return
			end
			st.pull = false
			S.show("label", E + UP * 6, { tx = "SCIAAAF!", c = c, size = 1.3 })
			S.fx("geyser", { c = c, pos = E - d * 1, r = 5 })
			S.show("ring", E, { r = 6, c = foam })
			S.line(u, E + d * 2, A, 3, 7 * k, { knock = 35, up = 8, fx = item.fx, bag = w })
			S.fx("line", { c = foam, from = E + UP, to = A + UP, w = 1.2 })
			S.fade(wave, 0.4)
			S.fade(crest, 0.4)
			S.fade(strip, 0.6)
			S.fade(shore, 0.6)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.ripBusy or 0) then
				return
			end
			w.ripBusy = G.now() + 2.2
			rip(ps, item, w)
		end,
	}
end
