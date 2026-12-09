-- SPAZZOLA PER CAPELLI (stella S, melee): le spazzolate che lasciano i capelli dritti restano. Al primo colpo e
-- poi ogni quattro la spazzola ti scappa di mano e vola a pettinare il nemico... ma si incastra: "UN NODO!".
-- Allora tira di qua, "TIRA!", e tira di la', "TIRA!", trascinandolo avanti e indietro (ogni strattone ha il
-- suo cerchio), finche' "STRAPPO!": il nodo si scioglie, lui vola in alto coi capelli dritti come un riccio e
-- la spazzola torna da te tutta soddisfatta: "LISCI COME LA SETA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 130, 180)
	local DARK = Color3.fromRGB(40, 35, 45)

	local function knot(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cB = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cP)
		local L = 3.3
		local handle = S.part({ size = Vector3.new(0.5, 0.35, 2.6), color = cP, life = L })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 2.1, 2.1), color = cP, life = L })
		local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = cB, mat = "Fabric", life = L })
		-- pos = dove sta la testa della spazzola, tilt = dondolio, yaw = verso del manico
		local st = { pos = G.pos(u) + UP * 3, tilt = 0, yaw = 0, wob = 0 }
		S.loop(function(dt, t)
			if not handle.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(st.tilt + math.sin(t * 30) * st.wob, 0, 0)
			head.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			pad.CFrame = cf * CFrame.new(0, -0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			handle.CFrame = cf * CFrame.new(0, 0.1, 2.2)
			return true
		end, L)
		S.say(u.model, "TI PETTINO IO!", cP, 0.7)
		local from = st.pos
		S.anim(0.45, function(a)
			if e.alive then
				st.pos = from:Lerp(G.pos(e) + UP * 3.3, S.ease.out(a))
			end
			st.yaw = a * math.pi * 3
		end)
		local function tug(t0, sgn, word)
			local P, side
			G.after(t0, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				side = Vector3.new(-d.Z, 0, d.X) * sgn
				S.warn(P, 3.5, 0.55, c)
				st.wob = 0.25
			end, "spazzola tira")
			G.after(t0 + 0.55, function()
				if not (u.alive and P) then
					return
				end
				st.wob = 0
				local to = P + side * 3 + UP * 3.3
				local a0 = st.pos
				S.anim(0.2, function(a)
					st.pos = a0:Lerp(to, a)
					st.tilt = sgn * 0.6 * a
				end)
				S.show("label", P + UP * 6, { tx = word, c = cP, size = 0.9 })
				S.hit(u, P - side * 2, 4.5, 3 * k, { knock = 16, fx = item.fx, bag = bag })
			end, "spazzola strattone")
		end
		G.after(0.5, function()
			if u.alive and e.alive then
				S.say(G.pos(e) + UP * 5, "OH NO, UN NODO!", cB, 0.8)
				S.show("glyphs", e, { tx = "?!", c = cP, n = 4, mode = "burst" })
			end
		end, "spazzola nodo")
		tug(0.55, 1, "TIRA!")
		tug(1.3, -1, "TIRA!")
		local lock
		G.after(2.05, function()
			if not (u.alive and e.alive) then
				return
			end
			lock = S.ground(G.pos(e))
			st.pos = lock + UP * 3.3
			st.tilt = 0
			st.wob = 0.45
			S.warn(lock, 4, 0.6, c)
			S.say(lock + UP * 7, "UN ULTIMO STRATTONE...", cP, 0.6)
		end, "spazzola carica")
		G.after(2.65, function()
			if not (u.alive and lock) then
				return
			end
			st.wob = 0
			S.show("label", lock + UP * 7, { tx = "STRAPPO!", c = c, size = 1.4 })
			S.show("props", lock + UP * 4, { c = cB, c2 = cP, n = 10, mode = "wedge" })
			S.show("glyphs", lock + UP * 3, { tx = "|||", c = cB, n = 5, mode = "rise" })
			S.hit(u, lock, 4, 7 * k, { knock = 8, up = 24, stun = 0.6, fx = item.fx, bag = bag })
			local a0 = st.pos
			S.anim(0.5, function(a)
				if u.alive then
					st.pos = a0:Lerp(G.pos(u) + UP * 3, S.ease.inOut(a)) + UP * (4 * a * (1 - a) * 6)
				end
				st.yaw = st.yaw + 0.3
			end, function()
				if u.alive then
					S.say(u.model, "LISCI COME LA SETA!", cP, 0.7)
				end
				S.fade(handle, 0.2)
				S.fade(head, 0.2)
				S.fade(pad, 0.2)
			end)
		end, "spazzola strappo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				knot(ps, item)
			end, "spazzola_capelli")
		end,
	}
end
