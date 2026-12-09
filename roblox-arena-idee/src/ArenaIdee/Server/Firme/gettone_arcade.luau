-- GETTONE DELLA SALA GIOCHI (stella M, sparo): le raffiche di gettoni restano. Al primo colpo e poi ogni
-- cinque esce un GETTONE GIGANTE che rotola di taglio fino al nemico. Li' si mette a girare su se stesso
-- come una moneta sul tavolo, sempre piu' storto e sempre piu' veloce, "DRRRR..." (il cerchio e' l'avviso),
-- finche' non si affloscia di piatto con un gran "CLANG!" e lo schiaccia. Sopra resta scritto "PARTITA GRATIS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(190, 120, 60)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local R = 2.6

	local function roll(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return false
		end
		w.gettoneT = G.now() + 3
		local k = S.mul(item)
		local cB = item.colors[1] or BRONZE
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local L = 2.8
		local P = S.ground(G.pos(e))
		local from = S.ground(S.front(u, 3))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local right = d:Cross(UP)
		local phi0 = math.atan2(-right.Z, right.X)
		local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.7, R * 2, R * 2), color = cB, mat = "Metal", life = L })
		local inner = S.part({ shape = "Cylinder", size = Vector3.new(0.75, R * 1.2, R * 1.2), color = cG, neon = true, life = L })
		local notch = S.part({ size = Vector3.new(0.8, 0.6, 0.6), color = Color3.fromRGB(60, 40, 20), life = L })
		local st = { mode = "roll", pos = from, roll = 0, tilt = math.pi / 2, phi = phi0 }
		S.loop(function(dt)
			if not coin.Parent then
				return false
			end
			local cf
			if st.mode == "roll" then
				cf = CFrame.lookAt(st.pos + UP * R, st.pos + UP * R + d) * CFrame.Angles(-st.roll, 0, 0)
			else
				local h = R * math.sin(st.tilt) + 0.35
				cf = CFrame.new(P + UP * h) * CFrame.Angles(0, st.phi, 0) * CFrame.Angles(0, 0, math.pi / 2 - st.tilt) * CFrame.Angles(st.roll, 0, 0)
			end
			coin.CFrame = cf
			inner.CFrame = cf
			notch.CFrame = cf * CFrame.new(0, R * 0.8, 0)
			return true
		end, L)
		S.say(coin, "GETTONE INSERITO!", cG, 0.6)
		-- rotola verso il nemico seguendolo; dove si ferma si blocca il cerchio
		local prev = from
		S.anim(0.75, function(a)
			if e.alive then
				P = S.ground(G.pos(e))
			end
			st.pos = from:Lerp(P, a)
			st.roll = st.roll + (st.pos - prev).Magnitude / R
			prev = st.pos
		end, function()
			if not u.alive then
				return
			end
			P = st.pos
			st.mode = "spin"; print("DBG spin", P, G.pos(u))
			S.warn(P, 4.5, 0.95, c)
			S.say(P + UP * 7, "DRRRR...", cG, 0.8)
			S.anim(0.95, function(a, dt)
				st.tilt = (math.pi / 2) * (1 - a * a)
				st.phi = st.phi + (dt or 0.03) * (5 + 25 * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "CLANG!", c = c, size = 1.4 })
				S.show("glyphs", P + UP * 2, { tx = "$", c = cG, n = 8, mode = "burst" })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 15 * k, { knock = 18, up = 6, stun = 0.6, fx = item.fx, bag = w })
				S.say(P + UP * 8, "PARTITA GRATIS!", cG, 0.9)
				G.after(0.5, function()
					S.fade(coin, 0.3)
					S.fade(inner, 0.3)
					S.fade(notch, 0.3)
				end, "gettone_arcade fine")
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w then
				return
			end
			-- il primo colpo con un nemico a tiro, poi uno ogni cinque
			w.gettoneN = (w.gettoneN or 4) + 1
			if w.gettoneN < 5 or G.now() < (w.gettoneT or 0) then
				return
			end
			if roll(ps, item, w) then
				w.gettoneN = 0
			end
		end,
	}
end
