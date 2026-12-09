-- PUNTEGGIATURA (stella K, throw): la virgola che curva e torna resta. Al primo lancio e poi ogni quattro
-- sopra il nemico cala un enorme PUNTO DI DOMANDA fatto di palline: "BOH?", e chi sta sotto resta confuso
-- tra mille "???". Poi il ricciolo si raddrizza pallina dopo pallina e diventa un PUNTO ESCLAMATIVO:
-- "AH! HO CAPITO!", e il "!" si pianta per terra di colpo (cerchio d'avviso): "PUNTO E BASTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(40, 40, 50)
	local PINK = Color3.fromRGB(255, 110, 170)
	local NB = 6

	local function frase(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.puntBusy = G.now() + 3
		local k = S.mul(item)
		local cI = item.colors[1] or INK
		local c = G.fxColor(item.fx, PINK)
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local rt = Vector3.new(-d.Z, 0, d.X)
			-- forma "?" (m = 0) e forma "!" (m = 1), in coordinate (destra, su)
			local Q, X = {}, {}
			for i = 1, NB - 1 do
				local a = math.pi * 0.9 - (i - 1) * (math.pi * 1.3 / (NB - 2))
				Q[i] = Vector3.new(math.cos(a) * 1.6, 2.2 + math.sin(a) * 1.6, 0)
			end
			Q[NB] = Vector3.new(0, -0.2, 0)
			for i = 1, NB do
				X[i] = Vector3.new(0, 3.6 - (i - 1) * 0.85, 0)
			end
			local beads = {}
			for i = 1, NB do
				beads[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cI, mat = "SmoothPlastic", life = 2.8 })
			end
			local dot = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, mat = "SmoothPlastic", life = 2.8 })
			local st = { m = 0, h = 14, wob = 0 }
			S.loop(function(dt, t)
				if not dot.Parent then
					return false
				end
				local O = P + UP * (st.h + 2.4)
				local tilt = math.sin(t * 9) * st.wob
				for i = 1, NB do
					local v = Q[i]:Lerp(X[i], math.clamp(st.m * 1.6 - (i - 1) * 0.12, 0, 1))
					beads[i].CFrame = CFrame.new(O + rt * (v.X + tilt * v.Y) + UP * v.Y)
				end
				dot.CFrame = CFrame.new(O + UP * -2.3)
				return true
			end, 2.8)
			S.anim(0.45, function(a)
				st.h = 14 - 8 * S.ease.out(a)
			end)
			S.say(u.model, "BOH?", c, 0.6)
			S.warn(P, 3.5, 0.75, c)
			S.seq({
				{ 0.75, function()
					if not u.alive then
						return
					end
					st.wob = 0.25
					S.show("glyphs", P + UP * 4, { tx = "???", c = cI, n = 8, mode = "spin" })
					local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = w })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.1, 1, u)
					end
				end },
				{ 1.0, function()
					st.wob = 0
					S.anim(0.35, function(a)
						st.m = a
					end)
					S.say(dot, "AH! HO CAPITO!", c, 0.7)
					S.warn(P, 3, 0.75, cI)
				end },
				{ 1.75, function()
					if not u.alive then
						return
					end
					local h0 = st.h
					S.anim(0.12, function(a)
						st.h = h0 - (h0 - 1.2) * a
					end)
					S.show("label", P + UP * 7, { tx = "PUNTO E BASTA!", c = c, size = 1.3 })
					S.fx("thud", { pos = P, r = 3 })
					S.shake(P, 1)
					S.hit(u, P, 3, 9 * k, { knock = 14, up = 10, stun = 0.5, fx = item.fx, bag = w })
				end },
				{ 2.3, function()
					for i = 1, NB do
						S.fade(beads[i], 0.4)
					end
					S.fade(dot, 0.4)
				end },
			})
		end, "punteggiatura")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.puntBusy or 0) then
				return
			end
			frase(ps, item, w)
		end,
	}
end
