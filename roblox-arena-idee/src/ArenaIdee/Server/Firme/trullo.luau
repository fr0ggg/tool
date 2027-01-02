-- TRULLO (stella T, uproot): strappi il trullo e lo fai rotolare, come sempre. In piu' attorno al nemico se ne
-- COSTRUISCE uno vero, come si fa da secoli: prima i muri bianchi, poi il tetto a cono fatto solo di pietre
-- messe a secco, anello dopo anello, "TOC! TOC! TOC!", e in cima il pinnacolo bianco: "A SECCO, SENZA MALTA!"
-- (il cerchio e' l'avviso). Finito il lavoro il trullo si mette a girare su se stesso come una trottola,
-- "GIRA, TRULLO!", e chi sta dentro viene sparato fuori tutto confuso. Poi il trullo se ne va girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 242, 232)
	local STONE = Color3.fromRGB(120, 118, 112)
	local DOOR = Color3.fromRGB(110, 75, 45)
	local WR = 3.2
	local WH = 4.2

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cS = item.colors[2] or STONE
			local c = G.fxColor(item.fx, cS)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.9
				local walls, rings = {}, {}
				for i = 1, 6 do
					walls[i] = S.part({ size = Vector3.new(3.8, 0.2, 0.6), color = cW, mat = "Concrete", life = L })
				end
				for i = 1, 5 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.75, 1, 1), color = cS, mat = "Slate", transp = 1, life = L })
				end
				local door = S.part({ size = Vector3.new(1.3, 2.3, 0.15), color = DOOR, mat = "Wood", life = L })
				local pin = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cW, transp = 1, life = L })
				-- h = muri, ring = anelli del cono (0..1 ciascuno), th = giro, wob = barcollio, move = se ne va
				local st = { h = 0.2, ring = { 0, 0, 0, 0, 0 }, pin = 0, th = 0, spd = 0, wob = 0, move = 0 }
				S.loop(function(dt, t)
					if not walls[1].Parent then
						return false
					end
					st.th = st.th + st.spd * dt
					local ph = t * 5
					local Pm = P + d * st.move
					local base = CFrame.lookAt(Pm, Pm - d) * CFrame.Angles(0, ph, 0) * CFrame.Angles(st.wob, 0, 0) * CFrame.Angles(0, st.th - ph, 0)
					for i = 1, 6 do
						walls[i].Size = Vector3.new(3.8, math.max(0.2, st.h), 0.6)
						walls[i].CFrame = base * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, st.h / 2, -WR)
					end
					door.CFrame = base * CFrame.new(0, math.min(st.h, 2.3) / 2, -WR - 0.35)
					for i = 1, 5 do
						local a = st.ring[i]
						local D = (4.4 - (i - 1) * 0.8) * a + 0.1
						rings[i].Size = Vector3.new(0.75, D, D)
						rings[i].Transparency = (a > 0) and 0 or 1
						rings[i].CFrame = base * CFrame.new(0, WH + 0.35 + (i - 1) * 0.7 + 1.5 * (1 - a), 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					pin.Transparency = (st.pin > 0) and 0 or 1
					pin.CFrame = base * CFrame.new(0, WH + 4.3 + 2 * (1 - st.pin), 0)
					return S.alive(rec)
				end, L)
				S.warn(P, 4, 1.0, c)
				S.fx("build", { c = cW, pos = P, r = 4 })
				S.anim(0.4, function(a)
					st.h = 0.2 + WH * S.ease.out(a)
				end)
				for i = 1, 5 do
					G.after(0.35 + i * 0.13, function()
						S.anim(0.12, function(a)
							st.ring[i] = a
						end)
						if i % 2 == 1 then
							S.show("label", P + UP * (WH + 1 + i), { tx = "TOC!", c = cS, size = 0.6 })
						end
					end, "trullo anello")
				end
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, WR, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 1.15, function()
						S.anim(0.15, function(a)
							st.pin = a
						end)
						S.say(P + UP * (WH + 6), "A SECCO, SENZA MALTA!", cW, 0.8)
						S.show("sparkle", P + UP * (WH + 4), { c = cW, n = 6 })
						S.warn(P, 4.5, 0.85, c)
					end },
					{ 1.35, function()
						S.show("label", P + UP * (WH + 7), { tx = "GIRA, TRULLO!", c = cS, size = 1.1 })
						S.anim(0.65, function(a)
							st.spd = 22 * a
							st.wob = 0.12 * a
						end)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("pulse", { c = c, pos = P, r = 5 })
						S.show("glyphs", P + UP * 4, { tx = "@", c = cS, mode = "swirl", n = 5, r = 3 })
						local n, list = S.hit(u, P, 4.5, 10 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1, 1, u)
						end
					end },
					{ 2.3, function()
						S.anim(0.9, function(a)
							st.move = 16 * a
							st.wob = 0.12 + 0.15 * a
						end)
					end },
					{ 3.0, function()
						for i = 1, 6 do
							S.fade(walls[i], 0.3)
						end
						for i = 1, 5 do
							S.fade(rings[i], 0.3)
						end
						S.fade(door, 0.3)
						S.fade(pin, 0.3)
					end },
				})
			end, "trullo")
		end,
	}
end
