-- FRUSTA AL PLASMA (stella L, melee): le frustate lunghissime restano. Al primo colpo e poi ogni quattro la
-- punta della frusta si stacca e diventa un NASTRO da ginnastica ritmica fatto di plasma, che danza da solo:
-- disegna giri di spirale attorno al nemico, sempre piu' stretti (l'anello a terra avvisa) e lo frusta a ogni
-- giro. Poi "AVVOLTO!": gli si stringe addosso e lo fa girare come una trottola. "TA-DAAN!": il nastro vola
-- in alto e accanto a lui spuntano le palette dei giudici: "10!", "10!", "10!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 200)
	local CYAN = Color3.fromRGB(70, 200, 255)
	local CARD = Color3.fromRGB(250, 250, 245)
	local N = 10

	local function dance(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 35)
		if not e then
			return
		end
		w.nastroT = G.now() + 3.8
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = G.fxColor(item.fx, item.colors[2] or CYAN)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local hand = G.pos(u) + UP * 1.5
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.9, 0.15, 1), color = (i % 2 == 0) and c2 or c1, neon = true, transp = 0.1 + i * 0.05, life = L })
		end
		-- centro, raggio, velocita' del giro: il percorso della testa del nastro dipende dal tempo
		local st = { C = P, R = 7, ang = 0, spd = 7, y = 2, mode = "in", t = 0, out = 0 }
		local hist = {}
		local function head(dt)
			st.t = st.t + dt
			if st.mode == "in" then
				local a = math.min(1, st.t / 0.4)
				return hand:Lerp(st.C + Vector3.new(st.R, 2, 0), a) + UP * 3 * math.sin(a * math.pi)
			end
			st.ang = st.ang + st.spd * dt
			local p = st.C + Vector3.new(math.cos(st.ang) * st.R, st.y + math.sin(st.ang * 2) * 0.8, math.sin(st.ang) * st.R)
			return p + UP * st.out
		end
		S.loop(function(dt)
			if not segs[1].Parent then
				return false
			end
			table.insert(hist, 1, head(dt or 0.03))
			if #hist > N * 3 + 1 then
				table.remove(hist)
			end
			for i = 1, N do
				local a = hist[math.min(#hist, (i - 1) * 3 + 1)]
				local b = hist[math.min(#hist, i * 3 + 1)]
				local len = math.max(0.2, (a - b).Magnitude)
				if len > 0.21 then
					segs[i].Size = Vector3.new(0.9 - i * 0.05, 0.15, len)
					segs[i].CFrame = CFrame.lookAt((a + b) / 2, a)
				end
			end
			return true
		end, L)
		S.say(P + UP * 7, "NASTRO!", c1, 0.7)
		S.seq({
			{ 0.4, function()
				st.mode = "spin"
				S.anim(1.6, function(a)
					st.R = 7 - 4.5 * a
					st.spd = 7 + 4 * a
				end)
				S.warn(P, 7.5, 0.7, c2)
			end },
			{ 1.1, function()
				if u.alive then
					S.hit(u, P, 6.5, 3 * k, { knock = 6, fx = item.fx, bag = w })
					S.show("label", P + UP * 6, { tx = "SWISH!", c = c2, size = 0.8 })
					S.warn(P, 4.5, 0.6, c2)
				end
			end },
			{ 1.7, function()
				if u.alive then
					S.hit(u, P, 4.5, 3 * k, { knock = 4, fx = item.fx, bag = w })
					S.show("label", P + UP * 6, { tx = "SWISH!", c = c1, size = 0.8 })
				end
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				local Q = S.ground(e.alive and G.pos(e) or P)
				local C0 = st.C
				S.anim(0.3, function(a)
					st.C = C0:Lerp(Q, a)
				end)
				P = Q
				st.R = 1.6
				st.spd = 16
				S.anim(0.6, function(a)
					st.y = 1 + 4 * a
				end)
				S.warn(Q, 3.5, 0.6, c1)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "AVVOLTO!", c = c1, size = 1.1 })
				S.show("glyphs", P + UP * 3, { tx = "@", c = c2, n = 5, mode = "swirl" })
				local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 2.7, function()
				S.anim(0.6, function(a)
					st.out = 12 * a
					st.R = 1.6 + 3 * a
				end)
				S.show("label", P + UP * 9, { tx = "TA-DAAN!", c = c1, size = 1.2 })
				S.show("confetti", P + UP * 5, { c = c1, c2 = c2, n = 12 })
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				for i = 1, 3 do
					local base = P + side * ((i - 2) * 3) + d * 5
					local stick = S.part({ size = Vector3.new(0.25, 3, 0.25), color = c2, life = 1 })
					local card = S.part({ size = Vector3.new(1.8, 1.4, 0.2), color = CARD, life = 1 })
					S.anim(0.25, function(a)
						local y = -3 + 3 * S.ease.back(a)
						stick.CFrame = S.face(base + UP * (1.5 + y), -d)
						card.CFrame = S.face(base + UP * (3.6 + y), -d)
					end, function()
						S.say(card, "10!", c1, 0.8)
					end)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.nastroT or 0) then
				return
			end
			dance(ps, item, w)
		end,
	}
end
