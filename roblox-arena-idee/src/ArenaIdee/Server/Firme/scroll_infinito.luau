-- SCROLL SENZA FINE (stella O, trap): il telefono a terra che fa addormentare resta. In piu' sotto il nemico
-- si accende uno SCHERMO gigante steso per terra e sopra di lui compaiono le barrette delle STORIE, quattro
-- in fila, che si riempiono una dopo l'altra. Ogni volta che una barretta e' piena un DITONE col guanto bianco
-- scende e picchietta lo schermo, "TAP!", e l'onda lo scuote ("GATTINO!", "TORTA!", "TRAMONTO!"). All'ultima
-- barretta: "FINE DELLE STORIE!", il tap piu' forte di tutti, e lui resta li' mezzo addormentato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GREY = Color3.fromRGB(90, 90, 100)
	local POSTS = { "GATTINO!", "TORTA!", "TRAMONTO!" }
	local N = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[2] or Color3.fromRGB(120, 200, 255)
			local c = G.fxColor(item.fx, cS)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.3
				local flat = CFrame.lookAt(P, P + d)
				local body = S.part({ size = Vector3.new(8, 0.3, 13), cf = flat * CFrame.new(0, 0.15, 0), color = item.colors[1] or BLACK, life = L })
				local glass = S.part({ size = Vector3.new(7, 0.1, 11.4), cf = flat * CFrame.new(0, 0.35, 0), color = cS, neon = true, transp = 0.5, life = L })
				-- le barrette delle storie, sospese sopra il nemico
				local bars, fills = {}, {}
				local B = P + UP * 7.5
				for i = 1, N do
					local at = B + side * ((i - 2.5) * 1.9)
					bars[i] = S.part({ size = Vector3.new(1.7, 0.25, 0.2), cf = CFrame.lookAt(at, at + d), color = GREY, transp = 0.3, life = L })
					fills[i] = S.part({ size = Vector3.new(0.05, 0.3, 0.25), cf = CFrame.lookAt(at, at + d), color = WHITE, neon = true, life = L })
				end
				local finger = S.part({ shape = "Cylinder", size = Vector3.new(4, 2, 2), color = WHITE, mat = "Fabric", life = L })
				local nail = S.part({ size = Vector3.new(1.2, 0.2, 1), color = Color3.fromRGB(235, 235, 240), mat = "Fabric", life = L })
				local st = { fy = 14, fill = {} }
				for i = 1, N do
					st.fill[i] = 0
				end
				S.loop(function(dt, t)
					if not finger.Parent then
						return false
					end
					local fp = P + UP * (st.fy + 2.4) + d * 0.6
					finger.CFrame = CFrame.new(fp) * CFrame.Angles(0, 0, math.pi / 2)
					nail.CFrame = CFrame.lookAt(fp + UP * 0.5 + d * 1, fp + UP * 0.5 + d * 2) * CFrame.Angles(-0.3, 0, 0)
					for i = 1, N do
						local f = st.fill[i]
						local at = B + side * ((i - 2.5) * 1.9 - 0.85 + 0.85 * f)
						fills[i].Size = Vector3.new(math.max(0.05, 1.7 * f), 0.3, 0.25)
						fills[i].CFrame = CFrame.lookAt(at, at + d)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 4.5, 0.8, c)
				S.say(P + UP * 10, "UN'ALTRA STORIA...", cS, 0.8)
				local function tap(i)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.12, function(a)
						st.fy = 6 - 6 * a
					end, function()
						S.anim(0.2, function(a)
							st.fy = 6 * a
						end)
					end)
					local last = i == N
					S.show("ring", P + UP * 0.5, { c = cS, r = last and 5 or 3.5, n = last and 3 or 1, dur = 0.4 })
					if last then
						S.show("label", P + UP * 6, { tx = "FINE DELLE STORIE!", c = c, size = 1.3 })
						S.shake(P, 0.5)
						local _, list = S.hit(u, P, 4.8, 8 * k, { knock = 12, up = 10, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "sleep", 1, 1, u)
						end
						S.show("glyphs", P + UP * 5, { tx = "zZ", c = cS, mode = "rise", n = 4 })
					else
						S.show("label", P + UP * 5, { tx = "TAP! " .. POSTS[i], c = cS, size = 0.8 })
						S.hit(u, P, 4.5, 2 * k, { knock = 3, slow = 1, fx = item.fx, bag = rec })
					end
				end
				for i = 1, N do
					local t0 = 0.3 + (i - 1) * 0.5
					G.after(t0, function()
						S.anim(0.38, function(a)
							st.fill[i] = a
						end)
						if i > 1 and i < N and S.alive(rec) then
							S.warn(P, 4.5, 0.5, c)
						end
						-- il dito si prepara sopra lo schermo
						S.anim(0.3, function(a)
							st.fy = math.min(st.fy, 14) + (6 - math.min(st.fy, 14)) * a
						end)
					end, "scroll barretta")
					G.after(t0 + 0.5, function()
						tap(i)
					end, "scroll tap")
				end
				S.seq({
					{ 1.65, function()
						if S.alive(rec) then
							S.warn(P, 4.8, 0.65, c)
						end
					end },
					{ 2.6, function()
						for _, p in ipairs({ body, glass, finger, nail }) do
							S.fade(p, 0.4)
						end
						for i = 1, N do
							S.fade(bars[i], 0.4)
							S.fade(fills[i], 0.4)
						end
					end },
				})
			end, "scroll_infinito")
		end,
	}
end
