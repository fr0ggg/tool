-- PLUVIOMETRO (stella K, costruzione): il cilindro della pioggia che manda ondate a chi si avvicina resta.
-- In piu' accanto al nemico spunta un pluviometro gigante con le tacche rosse, e sopra di lui si gonfia una
-- nuvola grigia (il cerchio e' l'avviso). Piove, "PLIC!... PLOC!", e nel tubo l'acqua sale tacca dopo tacca:
-- "10 mm"... "40 mm"... Arrivata in cima: "RECORD!", il tubo trabocca e sputa tutta l'acqua in un arco
-- che gli piomba addosso: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 245)
	local WATER = Color3.fromRGB(60, 150, 240)
	local CLOUD = Color3.fromRGB(130, 135, 150)
	local RED = Color3.fromRGB(230, 60, 50)
	local ND = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[2] or WATER
			local c = G.fxColor(item.fx, cW)
			local L = 3.6
			local H = 7
			local HIDE = CFrame.new(spot - UP * 30)
			local st = { P = nil, Q = nil, lvl = 0, rain = 0, tilt = 0, y = -H }
			local tube = S.part({ shape = "Cylinder", size = Vector3.new(H, 2.4, 2.4), color = item.colors[1] or GLASS, mat = "Glass", transp = 0.55, life = L, cf = HIDE })
			local water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.1, 2.1), color = cW, transp = 0.2, life = L, cf = HIDE })
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = GLASS, mat = "Metal", life = L, cf = HIDE })
			local ticks = {}
			for i = 1, 3 do
				ticks[i] = S.part({ size = Vector3.new(0.9, 0.15, 0.1), color = RED, life = L, cf = HIDE })
			end
			local cloud, drops = {}, {}
			S.loop(function(dt, t)
				if not tube.Parent then
					return false
				end
				if not st.P then
					return true
				end
				local base = CFrame.new(st.Q + UP * st.y) * CFrame.Angles(st.tilt, 0, 0)
				tube.CFrame = base * CFrame.new(0, H / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local wl = math.max(0.1, H * st.lvl)
				water.Size = Vector3.new(wl, 2.1, 2.1)
				water.CFrame = base * CFrame.new(0, wl / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				rim.CFrame = base * CFrame.new(0, H, 0) * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 3 do
					ticks[i].CFrame = base * CFrame.new(0, H * i / 4, -1.2)
				end
				for i = 1, #cloud do
					local a = i * 2.1 + t
					cloud[i].CFrame = CFrame.new(st.P + UP * 9 + Vector3.new(math.cos(a), math.sin(t * 2 + i) * 0.15, math.sin(a)) * 1.3)
				end
				for i = 1, #drops do
					local f = ((t * 2.2 + i / ND) % 1)
					local o = Vector3.new(math.cos(i * 1.7), 0, math.sin(i * 1.7)) * 1.8
					drops[i].Transparency = (st.rain > 0) and 0.1 or 1
					drops[i].CFrame = CFrame.new(st.P + o + UP * (8.5 - f * 8))
				end
				return true
			end, L)
			local function level(to, txt)
				local from = st.lvl
				S.anim(0.4, function(a)
					st.lvl = from + (to - from) * a
				end)
				S.show("label", st.Q + UP * (H + 2), { tx = txt, c = RED, size = 0.8 })
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.P = P
					st.Q = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 4.5)
					S.anim(0.35, function(a)
						st.y = -H * (1 - S.ease.back(a))
					end)
					for i = 1, 3 do
						cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6), color = CLOUD, life = L - 0.2 })
					end
					for i = 1, ND do
						drops[i] = S.part({ size = Vector3.new(0.15, 0.6, 0.15), color = cW, neon = true, transp = 1, life = L - 0.2 })
					end
					S.warn(P, 3.5, 0.7, c)
					S.say(P + UP * 11, "PLIC... PLIC...", cW, 0.7)
				end },
				{ 0.6, function()
					st.rain = 1
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "PLIC!", c = cW, size = 0.8 })
					S.hit(u, st.P, 3.5, 3 * k, { fx = item.fx, bag = rec })
					level(0.35, "10 mm")
					S.warn(st.P, 3.5, 0.6, c)
				end },
				{ 1.5, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "PLOC!", c = cW, size = 1 })
					S.hit(u, st.P, 3.5, 3 * k, { slow = 1, fx = item.fx, bag = rec })
					level(0.75, "40 mm")
				end },
				{ 1.9, function()
					if not st.P then
						return
					end
					level(1, "RECORD!")
					st.rain = 0
					S.say(tube, "TRABOCCA!", RED, 0.7)
					S.warn(st.P, 4, 0.8, Color3.fromRGB(80, 200, 255))
					S.anim(0.3, function(a)
						st.tilt = -0.5 * S.ease.out(a)
					end)
				end },
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					local ball = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cW, transp = 0.25, life = 1.2 })
					S.anim(0.2, function(a)
						st.lvl = 1 - 0.8 * a
					end)
					S.fly(ball, st.Q + UP * (H + 1), st.P + UP * 1.5, 0.5, 5, function()
						S.remove(ball, 0.05)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.P + UP * 6, { tx = "SPLASH!", c = cW, size = 1.4 })
						S.fx("geyser", { c = cW, pos = st.P, r = 3 })
						S.hit(u, st.P, 4, 7 * k, { knock = 18, up = 8, slow = 1.5, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.0, function()
					S.fade(tube, 0.4)
					S.fade(water, 0.4)
					S.fade(rim, 0.4)
					for i = 1, 3 do
						S.fade(ticks[i], 0.4)
						if cloud[i] then
							S.fade(cloud[i], 0.4)
						end
					end
				end },
			})
		end,
	}
end
