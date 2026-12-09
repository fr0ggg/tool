-- INCHINO (stella K, shield): la riverenza che fa passare i colpi sopra la testa resta. In piu' sopra di te
-- compare un CILINDRO gigante che si inchina da solo ("TROPPO GENTILI!")... cosi' tanto che cade: "OPS!".
-- Rotola sulla tesa lungo la striscia fino al nemico, salta su, si raddrizza e gli piomba in testa
-- coprendolo tutto: "PLOF!", resta fermo un attimo. Poi il cappello si rialza, fa l'ultimo inchino e svanisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function hat(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local black = item.colors[1] or Color3.fromRGB(25, 25, 30)
		local red = item.colors[2] or Color3.fromRGB(200, 30, 40)
		local c = G.fxColor(item.fx, red)
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.6, 2.6) * sz, color = black, life = 3.4 })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 4.4, 4.4) * sz, color = black, life = 3.4 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.7, 2.7) * sz, color = red, life = 3.4 })
		local d = G.flatDir(G.pos(u), G.pos(e))
		-- st.cf = cappello (Y = asse della cupola, origine = tesa)
		local st = {}
		local function put()
			local H = st.cf
			brim.CFrame = H * CFrame.Angles(0, 0, math.pi / 2)
			band.CFrame = H * CFrame.new(0, 0.5 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			crown.CFrame = H * CFrame.new(0, 1.6 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
		end
		local function onHead(tilt)
			return S.face(G.pos(u) + UP * 5.5, d) * CFrame.Angles(-tilt, 0, 0)
		end
		st.cf = onHead(0)
		put()
		S.say(crown, "TROPPO GENTILI!", GOLD, 0.6)
		S.anim(0.45, function(a)
			if u.alive then
				st.cf = onHead(math.sin(a * math.pi) * 0.7)
				put()
			end
		end)
		S.seq({
			{ 0.5, function()
				if not (u.alive and crown.Parent) then
					return
				end
				local P = S.ground(e.alive and G.pos(e) or (G.pos(u) + d * 14))
				d = G.flatDir(G.pos(u), P)
				st.P = P
				local A = S.ground(G.pos(u) + d * 2.5)
				local v = P - A
				local len = Vector3.new(v.X, 0, v.Z).Magnitude
				local lane = S.part({ size = Vector3.new(3 * sz, 0.1, math.max(1, len)), color = c, neon = true, transp = 0.6, life = 1.1, shadow = false,
					cf = S.face(A:Lerp(P, 0.5) + UP * 0.07, d) })
				S.fade(lane, 1)
				S.warn(P, 4 * sz, 1.1, c)
				S.say(crown, "OPS!", GOLD, 0.5)
				local seen = {}
				local R = 2.2 * sz
				local prev = A + UP * R
				S.anim(0.75, function(a)
					local p = A:Lerp(P, a) + UP * R
					st.cf = S.face(p, d) * CFrame.Angles(-a * len / R, 0, 0) * CFrame.Angles(0, 0, -math.pi / 2) * CFrame.new(0, -1.2 * sz, 0)
					put()
					if u.alive then
						S.sweep(u, prev, p, 2.5 * sz, 4 * k, { knock = 18, fx = item.fx, bag = bag }, seen)
					end
					prev = p
				end)
			end },
			{ 1.25, function()
				local P = st.P
				if not (P and u.alive and crown.Parent) then
					return
				end
				local from = st.cf
				S.anim(0.35, function(a)
					local up = math.sin(a * math.pi) * 7 + (1 - a) * 2
					st.cf = from:Lerp(S.face(P + UP * up, d), a)
					put()
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PLOF!", c = GOLD, size = 1.4 })
					S.show("smoke", P + UP, { c = black, n = 6 })
					local _, list = S.hit(u, P, 4 * sz, 9 * k, { knock = 6, fx = item.fx, bag = bag })
					for n = 1, #(list or {}) do
						S.status(list[n].u, "stun", 1, 1, u)
					end
				end)
			end },
			{ 2.4, function()
				local P = st.P
				if not (P and crown.Parent) then
					return
				end
				S.say(crown, "MILLE GRAZIE!", GOLD, 0.7)
				S.anim(0.6, function(a)
					st.cf = S.face(P + UP * (a * 5), d) * CFrame.Angles(-math.sin(a * math.pi) * 0.8, 0, 0)
					put()
				end, function()
					S.show("sparkle", P + UP * 6, { c = GOLD, c2 = red, n = 10 })
					S.fade(crown, 0.25)
					S.fade(brim, 0.25)
					S.fade(band, 0.25)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hat(ps, item)
		end,
	}
end
