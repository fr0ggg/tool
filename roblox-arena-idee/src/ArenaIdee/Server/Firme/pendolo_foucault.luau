-- PENDOLO DI FOUCAULT (stella O, melee): il pendolone che gira e spazza resta. Al primo colpo e poi ogni tre,
-- attorno al nemico spunta il cerchio di birilli del museo e dal cielo scende un pendolo d'oro appeso a un
-- filo lunghissimo (l'anello e' l'avviso). Oscilla avanti e indietro passando proprio sopra di lui, e a ogni
-- passata la sua strada gira un po': "LA TERRA GIRA!". I birilli cadono uno alla volta, "TOC!", finche'
-- l'ultima passata, la piu' forte, butta giu' anche lui: "TUTTI GIU'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local IRON = Color3.fromRGB(90, 90, 100)
	local PIN = Color3.fromRGB(245, 240, 225)
	local LS = 26 -- filo
	local AMP = 0.27 -- ampiezza (radianti): circa 7 studs di corsa
	local T = 0.6 -- mezzo periodo
	local NP = 8

	local function museum(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.foucT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cI = item.colors[2] or IRON
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 90))
		local P = S.ground(G.pos(e))
		local d0 = G.flatDir(G.pos(u), P)
		if d0.Magnitude < 0.1 then
			d0 = S.dir(u, ps.aim)
		end
		local psi0 = math.atan2(d0.Z, d0.X)
		local pivot = P + UP * (LS + 2)
		local L = 3.4
		local bob = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cG, mat = "Metal", life = L })
		local wire = S.part({ size = Vector3.new(0.15, LS, 0.15), color = cI, mat = "Metal", life = L })
		local pins, down = {}, {}
		for i = 1, NP do
			local a = psi0 + (i - 1) * (2 * math.pi / NP)
			local at = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6.6
			pins[i] = { at = at, out = Vector3.new(math.cos(a), 0, math.sin(a)), tilt = 0 }
			pins[i].p = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.6, 0.6), color = PIN, cf = CFrame.new(at + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		end
		local st = { drop = 1, t0 = nil, pass = -1, seen = {} }
		local prev = nil
		S.loop(function(dt, t)
			if not bob.Parent then
				return false
			end
			local phi, psi = AMP, psi0
			if st.t0 then
				local s = t - st.t0
				local j = math.min(3, math.floor(s / T))
				if j >= 3 then
					s = 3 * T
				end
				phi = AMP * math.cos(math.pi * s / T)
				psi = psi0 + math.rad(30) * s / T
				if j ~= st.pass then
					st.pass = j
					st.seen = {}
				end
			end
			local pd = Vector3.new(math.cos(psi), 0, math.sin(psi))
			local b = pivot + (pd * math.sin(phi) - UP * math.cos(phi)) * LS + UP * (st.drop * 24)
			bob.CFrame = CFrame.new(b)
			wire.CFrame = CFrame.lookAt((pivot + b) / 2, b) * CFrame.Angles(math.pi / 2, 0, 0)
			-- colpi solo mentre oscilla (dopo l'avviso), birilli che cadono al passaggio
			if st.t0 and st.pass < 3 and prev and u.alive then
				local last = st.pass == 2
				S.sweep(u, prev, b, 1.8, (last and 8 or 3) * k, { knock = last and 20 or 4, up = last and 6 or nil, stun = last and nil or 0.3, fx = item.fx, bag = bag }, st.seen)
				for i = 1, NP do
					local q = pins[i]
					if not down[i] and (Vector3.new(b.X, q.at.Y, b.Z) - q.at).Magnitude < 1.6 then
						down[i] = true
						S.show("label", q.at + UP * 3, { tx = "TOC!", c = PIN, size = 0.6 })
						S.anim(0.25, function(a)
							if q.p.Parent then
								q.p.CFrame = CFrame.new(q.at + UP * (0.9 - 0.6 * a) + q.out * a) * CFrame.fromAxisAngle(Vector3.new(-q.out.Z, 0, q.out.X), -a * math.pi / 2) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
					end
				end
			end
			prev = b
			return u.alive
		end, L)
		S.say(P + UP * 9, "SILENZIO, SIAMO AL MUSEO...", cG, 0.8)
		S.anim(0.6, function(a)
			st.drop = 1 - S.ease.out(a)
		end)
		S.seq({
			{ 0.2, function()
				S.warn(P, 7.2, 2.4, c)
			end },
			{ 0.8, function()
				st.t0 = nil
				if u.alive then
					S.loop(function(dt, t)
						if st.t0 == nil then
							st.t0 = t
						end
						return false
					end, 0.1)
				end
			end },
			{ 1.1, function()
				S.show("label", P + UP * 8, { tx = "LA TERRA GIRA!", c = cG, size = 1 })
			end },
			{ 2.0, function()
				S.say(bob, "ULTIMA PASSATA!", cG, 0.5)
			end },
			{ 2.45, function()
				if u.alive then
					S.show("label", P + UP * 7, { tx = "TUTTI GIU'!", c = c, size = 1.3 })
					S.shake(P, 0.3)
				end
			end },
			{ 2.8, function()
				S.anim(0.5, function(a)
					st.drop = a * a
				end)
				for i = 1, NP do
					S.fade(pins[i].p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.foucT or 0) then
				return
			end
			museum(ps, item, w)
		end,
	}
end
