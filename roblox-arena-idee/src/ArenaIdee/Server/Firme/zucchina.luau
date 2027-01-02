-- ZUCCHINA (stella Q, melee): le randellate con la zucchina cresciuta troppo restano. Al primo colpo e poi
-- ogni quattro dalla punta saltano fuori tre RONDELLE di zucchina, "PLIC PLIC PLIC!", che corrono in piedi
-- come ruote fino al nemico. Gli girano attorno sempre piu' strette e sempre piu' inclinate, come monete che
-- stanno per fermarsi, "DRRRRIIIN..." (il cerchio e' l'avviso), e cadono piatte tutte insieme: "TAC!".
-- Poi saltano in fila verso di te: "TUTTE A POSTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 110, 45)
	local PALE = Color3.fromRGB(215, 235, 160)
	local R = 1.15

	local function slices(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.zucT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DARK
		local cP = item.colors[2] or PALE
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local A = G.pos(u)
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local rim, core, st = {}, {}, {}
		for i = 1, 3 do
			rim[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, R * 2, R * 2), color = cD, life = L })
			core[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, R * 1.6, R * 1.6), color = cP, life = L })
			st[i] = { pos = S.ground(A + d * 2 + side * (i - 2) * 1.5), ax = side, lean = 0, hop = 0 }
		end
		S.loop(function(dt, t)
			if not rim[1].Parent then
				return false
			end
			for i = 1, 3 do
				local s = st[i]
				local n = s.ax
				local ax = (n * math.cos(s.lean) + UP * math.sin(s.lean)).Unit
				local up = (UP * math.cos(s.lean) - n * math.sin(s.lean)).Unit
				local h = R * math.cos(s.lean) + 0.2 + s.hop
				local cf = CFrame.fromMatrix(s.pos + UP * h, ax, up)
				rim[i].CFrame = cf
				core[i].CFrame = cf
			end
			return u.alive
		end, L)
		S.say(G.pos(u) + UP * 5, "PLIC PLIC PLIC!", cD, 0.6)
		-- 1) corrono come ruote fino al cerchio attorno al nemico
		local base = {}
		for i = 1, 3 do
			local s = st[i]
			base[i] = i * 2 * math.pi / 3
			local from = s.pos
			local to = P + Vector3.new(math.cos(base[i]), 0, math.sin(base[i])) * 4.5
			local mv = G.flatDir(from, to)
			if mv.Magnitude > 0.1 then
				s.ax = Vector3.new(-mv.Z, 0, mv.X)
			end
			S.anim(0.6, function(a)
				s.pos = from:Lerp(to, a)
				s.hop = math.abs(math.sin(a * math.pi * 3)) * 0.5
			end)
		end
		-- 2) girano attorno, sempre piu' strette e inclinate
		G.after(0.6, function()
			S.warn(P, 4.5, 1.25, c)
			S.show("label", P + UP * 6, { tx = "DRRRRIIIN...", c = cP, size = 0.9 })
			local ang = 0
			S.anim(1.25, function(a, dt)
				ang = ang + dt * (3 + 9 * a)
				local r = 4.5 - 2.6 * a
				for i = 1, 3 do
					local th = base[i] + ang
					local n = Vector3.new(math.cos(th), 0, math.sin(th))
					st[i].pos = P + n * r
					st[i].ax = n
					st[i].hop = 0
					st[i].lean = 1.35 * a * a
				end
			end)
		end, "zucchina giro")
		-- 3) cadono piatte tutte insieme
		G.after(1.9, function()
			if not u.alive then
				return
			end
			for i = 1, 3 do
				st[i].lean = math.pi / 2
			end
			S.show("label", P + UP * 6, { tx = "TAC!", c = cD, size = 1.3 })
			S.fx("thud", { pos = P, r = 4 })
			S.hit(u, P, 4.5, 8 * k, { stun = 0.7, knock = 6, fx = item.fx, bag = bag })
		end, "zucchina tac")
		-- 4) tornano saltellando
		G.after(2.3, function()
			S.say(P + UP * 5, "TUTTE A POSTO!", cP, 0.5)
			for i = 1, 3 do
				local s = st[i]
				local from = s.pos
				local to = S.ground(G.pos(u) + side * (i - 2) * 1.2)
				S.anim(0.45, function(a)
					s.pos = from:Lerp(to, a)
					s.hop = 3 * math.sin(a * math.pi)
				end, function()
					S.fade(rim[i], 0.15)
					S.fade(core[i], 0.15)
				end)
			end
		end, "zucchina ritorno")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.zucT or 0) then
				return
			end
			slices(ps, item, w)
		end,
	}
end
