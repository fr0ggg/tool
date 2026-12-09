-- METRO A NASTRO (stella Q, melee): le frustate lunghe restano. Al primo colpo e poi ogni quarto accanto a
-- te spunta un metro gigante e il nastro giallo esce dritto nell'aria verso il nemico, "3 m... 6 m...
-- 9 m...", sempre piu' lungo e traballante: "TROPPO LUNGO!". Sopra il nemico il nastro si piega, "CRAC!",
-- e la punta gli crolla addosso (il cerchio e' l'avviso). Poi "CLIC!": il nastro si riavvolge di colpo,
-- "ZZZIP!", e il gancetto in fuga frusta chi trova sulla sua strada, fino allo "SCHIOCC!" finale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 205, 40)
	local BLK = Color3.fromRGB(35, 35, 40)

	local function strip(p, a, b, up)
		local len = (b - a).Magnitude
		if len < 0.05 then
			p.Transparency = 1
			return
		end
		p.Transparency = 0
		p.Size = Vector3.new(0.9, 0.12, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, up)
	end

	local function tape(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.nastroT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLK
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local from = S.ground(G.pos(u))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = 5.5
		local C = from + side * 1.8 + UP * H
		local Kd = math.max(3, (P - from):Dot(d) - 2)
		local life = 2.9
		local case = S.part({ size = Vector3.new(1.6, 2.6, 2.6), color = cY, life = life })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.7, 1.8, 1.8), color = cB, life = life })
		local back = S.part({ size = Vector3.new(0.9, 0.12, 1), color = cY, life = life })
		local front = S.part({ size = Vector3.new(0.9, 0.12, 1), color = cY, transp = 1, life = life })
		local hook = S.part({ size = Vector3.new(1, 0.7, 0.2), color = cB, mat = "Metal", life = life })
		-- L = nastro fuori, phi = piega della punta, wob = traballio
		local st = { L = 0, phi = 0.05, wob = 0 }
		local function tip()
			local K = C + d * math.max(1.3, math.min(st.L, Kd))
			local rest = math.max(0, st.L - Kd)
			local fd = (d * math.cos(st.phi) - UP * math.sin(st.phi)).Unit
			return K, K + fd * rest, fd
		end
		S.loop(function(dt, t)
			if not case.Parent then
				return false
			end
			case.CFrame = S.face(C, d)
			ring.CFrame = S.face(C, d) * CFrame.Angles(0, math.pi / 2, 0)
			local K, T, fd = tip()
			local sway = UP * math.sin(t * 20) * st.wob
			strip(back, C + d * 1.3, K + sway * 0.5, UP)
			strip(front, K + sway * 0.5, T + sway, UP)
			local hp = (st.L > Kd) and (T + sway) or (K + sway * 0.5)
			hook.CFrame = CFrame.lookAt(hp - UP * 0.3, hp - UP * 0.3 + fd)
			return true
		end, life)
		S.say(u.model, "MISURIAMO!", cY, 0.6)
		local full = Kd + 6
		local shown = 0
		S.anim(0.75, function(a)
			st.L = 1.3 + full * a
			st.phi = 0.05 + 0.15 * a
			st.wob = 0.5 * a
			local n = math.floor(a * 3.2)
			if n > shown then
				shown = n
				S.show("label", C + d * st.L + UP * 2, { tx = (n * 3) .. " m...", c = cB, size = 0.6 })
			end
		end)
		S.seq({
			{ 0.75, function()
				if not (u.alive and case.Parent) then
					return
				end
				S.say(C + d * (Kd + 3) + UP * 2, "TROPPO LUNGO!", cY, 0.6)
				S.warn(P, 3.5, 0.65, c)
				st.wob = 0.9
			end },
			{ 1.4, function()
				if not (u.alive and case.Parent) then
					return
				end
				st.wob = 0
				S.show("label", P + UP * 7, { tx = "CRAC!", c = cY, size = 1.1 })
				S.anim(0.15, function(a)
					st.phi = 0.2 + 0.8 * a
				end)
				S.hit(u, P, 3.5, 6 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = bag })
				S.fx("thud", { pos = P, r = 2 })
				S.warn(P - d * (Kd / 2), math.max(3, Kd / 2), 0.55, c)
			end },
			{ 1.95, function()
				if not (u.alive and case.Parent) then
					return
				end
				S.show("label", C + UP * 3, { tx = "CLIC!", c = cB, size = 0.9 })
				S.say(case, "ZZZIP!", cY, 0.5)
				local seen = {}
				local _, T0 = tip()
				local prev = S.ground(T0) + UP * 1
				local L0 = st.L
				S.anim(0.25, function(a)
					st.L = L0 * (1 - a)
					local _, T = tip()
					local now = S.ground(T) + UP * 1
					S.sweep(u, prev, now, 1.6, 5 * k, { knock = 12, up = 6, fx = item.fx, bag = bag }, seen)
					prev = now
				end, function()
					S.show("label", C + UP * 4, { tx = "SCHIOCC!", c = cY, size = 1.2 })
					S.shake(C, 0.3)
					S.say(case, "0 cm", cB, 0.5)
				end)
			end },
			{ 2.55, function()
				S.fade(case, 0.3)
				S.fade(ring, 0.3)
				S.fade(hook, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.nastroT or 0) then
				return
			end
			tape(ps, item, w)
		end,
	}
end
