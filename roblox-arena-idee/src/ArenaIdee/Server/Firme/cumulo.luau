-- CUMULO (stella K, trappola): le nuvole morbide a terra che fanno rimbalzare restano. In piu' accanto al
-- nemico si posa un cumulo con due occhietti, "SEMBRA ZUCCHERO FILATO...". Dal cielo scende uno STECCO di
-- legno gigante che ci gira dentro, "FRRRRR!", e arrotola tutta la nuvola in una palla di zucchero filato
-- (gli occhietti girano come trottole). Poi lo stecco la usa come una mazza morbida: "BONK!" da una parte,
-- "BONK!!" dall'altra (il cerchio avvisa). Alla fine la palla si scioglie: "SA DI ACQUA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(252, 252, 255)
	local CREAM = Color3.fromRGB(255, 245, 220)
	local EYE = Color3.fromRGB(40, 40, 60)
	local SKY = Color3.fromRGB(140, 200, 255)
	local STICK = Color3.fromRGB(225, 195, 140)
	local SIZES = { 3.2, 2.6, 2.6, 2.4, 2.4, 2.2 }
	-- batuffoli: posto da nuvola a terra (destra, su, avanti) e posto stretto nella palla
	local LOOSE = { { 0, 1.5, 0 }, { 1.7, 1, 0.3 }, { -1.7, 1, -0.3 }, { 0.6, 1.2, 1.6 }, { -0.5, 1, -1.6 }, { 0, 2.6, 0 } }
	local TIGHT = { { 0, 0, 0 }, { 1, 0.3, 0 }, { -1, -0.3, 0 }, { 0, 0.4, 1 }, { 0, -0.4, -1 }, { 0, 1, 0 } }
	local LEN = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or WHITE
			local c2 = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, SKY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Cc = P + side * 5
				local H = Cc + UP * 2.5
				local toP = -side
				local L = 3.6
				local balls = {}
				for i = 1, 6 do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(SIZES[i], SIZES[i], SIZES[i]), color = (i % 2 == 0) and c2 or c1, mat = "SmoothPlastic", life = L })
				end
				local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L }) }
				local stick = S.part({ size = Vector3.new(0.35, 0.35, LEN + 1), color = STICK, mat = "Wood", transp = 1, life = L })
				-- mix = 0 nuvola sciolta, 1 palla stretta; v = direzione dello stecco; spin = giro dei batuffoli
				local st = { mix = 0, v = UP, drop = 14, spin = 0, grow = 0, melt = 0 }
				local frameCF = CFrame.fromMatrix(Cc, toP, UP)
				S.loop(function(dt, t)
					if not balls[1].Parent then
						return false
					end
					local Bc = H + st.v * LEN + UP * st.drop
					local s0 = math.max(0.05, st.grow)
					for i = 1, 6 do
						local lo, ti = LOOSE[i], TIGHT[i]
						local a = st.spin + i
						local tx = ti[1] * math.cos(a) - ti[3] * math.sin(a)
						local tz = ti[1] * math.sin(a) + ti[3] * math.cos(a)
						local pl = (frameCF * CFrame.new(lo[1], lo[2] * (1 - 0.1 * math.sin(t * 3 + i)), -lo[3])).Position
						local pt = Bc + side * tx + UP * ti[2] + d * tz
						local sz = SIZES[i] * s0 * (1 - 0.3 * st.mix) * (1 + st.melt)
						balls[i].Size = Vector3.new(sz, sz, sz)
						balls[i].CFrame = CFrame.new(pl:Lerp(pt, st.mix))
					end
					local center = (Cc + UP * 1.8):Lerp(Bc, st.mix)
					local ea = st.spin * 2
					for s = 1, 2 do
						local sg = (s == 1) and 1 or -1
						local fw = -d * math.cos(ea) + side * math.sin(ea)
						local rt = Vector3.new(-fw.Z, 0, fw.X)
						eyes[s].CFrame = CFrame.new(center + fw * (1.7 * s0) + rt * (0.5 * sg) + UP * 0.5)
					end
					stick.CFrame = CFrame.lookAt(H + UP * st.drop + st.v * ((LEN + 1) / 2 - 0.5), H + UP * st.drop + st.v * LEN)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(Cc + UP * 5, "SEMBRA ZUCCHERO FILATO...", c1, 0.7)
				-- orizzontale verso il nemico ruotato di ang attorno all'asse verticale
				local function hv(ang)
					return toP * math.cos(ang) + d * math.sin(ang)
				end
				local function swing(a0, a1, t, word, dmg, opts, size)
					local done = false
					S.anim(t, function(a)
						local ang = a0 + (a1 - a0) * S.ease.inOut(a)
						st.v = hv(ang)
						st.spin = st.spin + 0.2
						if not done and a >= 0.5 then
							done = true
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 5, { tx = word, c = c1, size = size })
								S.show("props", P + UP * 2.5, { mode = "ball", c = c1, c2 = c2, n = 8, size = 0.5 })
								S.hit(u, P, 3.6, dmg, opts)
							end
						end
					end)
				end
				S.seq({
					{ 0.35, function()
						stick.Transparency = 0
						S.anim(0.3, function(a)
							st.drop = 14 * (1 - a * a)
						end)
					end },
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- lo stecco gira e arrotola la nuvola
						S.show("label", Cc + UP * 9, { tx = "FRRRRR!", c = c, size = 1 })
						S.warn(P, 3.6, 1.15, c)
						S.anim(0.6, function(a)
							st.mix = S.ease.inOut(a)
							st.spin = a * 14
						end)
					end },
					{ 1.35, function()
						local v0 = st.v
						S.anim(0.25, function(a)
							st.v = v0:Lerp(hv(-1.2), a).Unit
						end)
					end },
					{ 1.65, function()
						swing(-1.2, 1.2, 0.3, "BONK!", 4 * k, { knock = 12, stun = 0.3, fx = item.fx, bag = rec }, 0.9)
					end },
					{ 2.05, function()
						S.warn(P, 3.6, 0.8, c)
						S.say(H + UP * 8, "E DALL'ALTRA PARTE!", c2, 0.5)
					end },
					{ 2.65, function()
						swing(1.2, -1.3, 0.3, "BONK!!", 9 * k, { knock = 26, up = 10, fx = item.fx, bag = rec }, 1.3)
					end },
					{ 3.1, function()
						local Bc = H + st.v * LEN
						S.show("label", Bc + UP * 4, { tx = "SA DI ACQUA...", c = SKY, size = 0.9 })
						S.show("props", Bc, { mode = "ball", c = SKY, n = 10, size = 0.25 })
						S.anim(0.4, function(a)
							st.melt = a
						end)
						for i = 1, 6 do
							S.fade(balls[i], 0.4)
						end
						S.fade(eyes[1], 0.2)
						S.fade(eyes[2], 0.2)
						S.fade(stick, 0.4)
					end },
				})
			end, "cumulo")
		end,
	}
end
