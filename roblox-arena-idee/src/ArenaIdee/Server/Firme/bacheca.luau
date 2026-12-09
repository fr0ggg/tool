-- BACHECA (stella K, trap): la bacheca a punte in su resta a terra. In piu' attorno al nemico spuntano
-- cinque puntine giganti come paletti e un FILO ROSSO corre da una all'altra, "ZIP! ZIP!", disegnando una
-- stella proprio sopra di lui (il cerchio e' l'avviso): "TUTTO TORNA!", resta impigliato. Poi le puntine
-- si piegano all'indietro, il filo si tende e vibra... "TWANG!": si spezza e lo fionda in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 200, 210)
	local THREAD = Color3.fromRGB(220, 30, 40)
	local HEADS = {
		Color3.fromRGB(250, 210, 40), Color3.fromRGB(60, 150, 240), Color3.fromRGB(80, 200, 90),
		Color3.fromRGB(240, 120, 200), Color3.fromRGB(250, 140, 40),
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = G.fxColor(item.fx, item.colors[2] or THREAD)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 2.9
				local R = 4.2
				local pins, heads, threads, outs, bases = {}, {}, {}, {}, {}
				for i = 1, 5 do
					local a = i * math.pi * 2 / 5
					outs[i] = Vector3.new(math.cos(a), 0, math.sin(a))
					bases[i] = S.ground(P + outs[i] * R)
					pins[i] = S.part({ size = Vector3.new(0.3, 0.3, 3.4), color = SILVER, mat = "Metal", life = L })
					heads[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = HEADS[i], life = L })
					threads[i] = S.part({ size = Vector3.new(0.16, 0.16, 0.1), color = cT, neon = true, transp = 1, life = L })
				end
				local st = { rise = 0, lean = 0, vib = 0, f = { 0, 0, 0, 0, 0 } }
				local function topOf(i)
					return bases[i] + UP * (3.4 * st.rise - 0.2) + outs[i] * (1.6 * st.lean)
				end
				S.loop(function(dt, t)
					if not pins[1].Parent then
						return false
					end
					for i = 1, 5 do
						local b = bases[i] - UP * (3.4 * (1 - st.rise))
						local tp = topOf(i)
						pins[i].CFrame = CFrame.lookAt((b + tp) / 2, tp + (tp - b) * 0.01)
						heads[i].CFrame = CFrame.new(tp + UP * 0.4)
					end
					for j = 1, 5 do
						local th = threads[j]
						if th.Parent and st.f[j] > 0 then
							local a = topOf(j)
							local b = a:Lerp(topOf((j + 1) % 5 + 1), st.f[j])
							local wob = UP * math.sin(t * 70 + j) * 0.18 * st.vib
							th.Transparency = 0
							th.Size = Vector3.new(0.16, 0.16, math.max(0.1, (b - a).Magnitude))
							th.CFrame = CFrame.lookAt((a + b) / 2 + wob, b + wob + UP * 0.001)
						end
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.warn(P, R, 1.25, cT)
				S.show("glyphs", P + UP * 5, { tx = "?", c = cT, n = 4 })
				for j = 1, 5 do
					G.after(0.35 + (j - 1) * 0.15, function()
						if not pins[1].Parent then
							return
						end
						S.anim(0.14, function(a)
							st.f[j] = a
						end)
						S.show("label", topOf(j) + UP * 1.5, { tx = "ZIP!", c = cT, size = 0.5 })
					end, "bacheca filo")
				end
				G.after(1.15, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TUTTO TORNA!", c = cT, size = 1.1 })
					local _, list = S.hit(u, P, R, 3 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.2, 1, u)
					end
				end, "bacheca stella")
				G.after(1.35, function()
					if not pins[1].Parent then
						return
					end
					S.warn(P, R, 0.6, Color3.fromRGB(255, 230, 90))
					S.say(P + UP * 7, "...TESO TESO...", cT, 0.5)
					S.anim(0.55, function(a)
						st.lean = a
						st.vib = a
					end)
				end, "bacheca tende")
				G.after(1.95, function()
					for j = 1, 5 do
						S.fade(threads[j], 0.1)
						local h = heads[j]
						if h.Parent then
							S.fly(h, h.Position, S.ground(h.Position + outs[j] * 7) + UP * 0.5, 0.45, 4, nil, 3)
						end
						S.fade(pins[j], 0.4)
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "TWANG!", c = cT, size = 1.4 })
					S.fx("pop", { c = cT, pos = P + UP * 3, r = 4 })
					S.hit(u, P, R, 7 * k, { knock = 12, up = 22, fx = item.fx, bag = rec })
				end, "bacheca twang")
			end, "bacheca")
		end,
	}
end
