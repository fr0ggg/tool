-- BARBABIETOLA (stella S, throw): il succo che macchia tutto resta. In piu' accanto al nemico atterra una
-- BARBABIETOLA gigante col ciuffo, che si mette a rotolare in cerchio attorno a lui e lascia sul prato una
-- striscia color magenta, come un pennello: "TI COLORO!". Quando il cerchio si chiude, "CHIUSO!", tutto il
-- dentro si tinge di magenta a vista d'occhio (il cerchio e' l'avviso) e poi la macchia salta su come un
-- tappeto elastico: "TUTTO MAGENTA!", lui vola via colorato e rallentato, e la barbabietola fa l'inchino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEET = Color3.fromRGB(150, 30, 90)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local INK = Color3.fromRGB(25, 20, 25)
	local NT = 12
	local R = 5.5
	local flat = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local endT = G.now() + 4
			-- la scena finisce da sola entro 4 s anche se l'idea viene consumata da una combo
			local function live()
				return u.alive and G.now() < endT
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BEET
				local cL = item.colors[2] or LEAF
				local cM = Color3.fromRGB(220, 50, 160)
				local c = G.fxColor(item.fx, cM)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local a0 = math.atan2(-d.Z, -d.X)
				local L = 3.6
				local beet = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cB, life = L })
				local tuft = {}
				for i = 1, 2 do
					tuft[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 2.6, 1.4), color = cL, mat = "Grass", life = L })
				end
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = INK, life = L })
				end
				local tiles = {}
				for i = 1, NT do
					local a = a0 + i * math.pi * 2 / NT
					local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
					tiles[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.2, 3.2), color = cM, transp = 1, life = L, cf = CFrame.new(p + UP * 0.07) * flat })
				end
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = cM, transp = 0.15, life = L, cf = CFrame.new(P + UP * 0.05) * flat })
				-- ang = dove sta sul cerchio, y = salto, roll = rotolamento, pos = posto libero (fuori dal cerchio)
				local st = { ang = a0, y = 10, roll = 0, pos = nil, lift = 0 }
				S.loop(function(dt, t)
					if not beet.Parent then
						return false
					end
					local p = st.pos or (P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R)
					local fwd = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
					local cf = CFrame.lookAt(p + UP * (1.5 + st.y), p + UP * (1.5 + st.y) + fwd)
					beet.CFrame = cf * CFrame.Angles(-st.roll, 0, 0)
					for i = 1, 2 do
						tuft[i].CFrame = cf * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, (i - 1.5) * 0.7 + math.sin(t * 8) * 0.15)
						eyes[i].CFrame = cf * CFrame.new((i - 1.5) * 0.9, 0.5, -1.35)
					end
					disc.CFrame = CFrame.new(P + UP * (0.05 + st.lift)) * flat
					return live()
				end, L)
				S.anim(0.3, function(a)
					st.y = 10 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 2 })
					S.say(beet, "TI COLORO!", cM, 0.8)
				end)
				S.warn(P, R, 1.6, c)
				-- giro completo: ogni pezzo di cerchio si colora quando ci passa sopra
				local seen = {}
				S.seq({
					{ 0.3, function()
						local last = beet.Position
						S.anim(1.1, function(a)
							st.ang = a0 + a * math.pi * 2
							st.roll = a * 14
							local n = math.floor(a * NT)
							for i = 1, n do
								tiles[i].Transparency = 0.1
							end
							local now = beet.Position
							if u.alive then
								S.sweep(u, last, now, 1.8, 2 * k, { knock = 8, fx = item.fx, bag = rec }, seen)
							end
							last = now
						end)
					end },
					{ 1.4, function()
						S.say(beet, "CHIUSO!", cB, 0.6)
						for i = 1, NT do
							tiles[i].Transparency = 0.1
						end
						S.anim(0.5, function(a)
							local r = 0.5 + (R * 2) * S.ease.out(a)
							disc.Size = Vector3.new(0.1, r, r)
						end)
						local out = P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * (R + 2)
						st.pos = out
						S.anim(0.4, function(a)
							st.y = 3 * math.sin(a * math.pi)
						end)
					end },
					{ 1.6, function()
						S.warn(P, R, 0.6, c)
					end },
					{ 2.2, function()
						if not live() then
							return
						end
						S.anim(0.3, function(a)
							st.lift = 1.2 * math.sin(a * math.pi)
						end)
						S.show("label", P + UP * 6, { tx = "TUTTO MAGENTA!", c = cM, size = 1.2 })
						S.show("props", P + UP, { mode = "ball", c = cM, n = 10, size = 0.5 })
						local _, list = S.hit(u, P, R, 9 * k, { knock = 6, up = 20, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "slow", 1.6)
						end
					end },
					{ 2.6, function()
						S.say(beet, "TA-DAN!", cB, 0.6)
						S.anim(0.3, function(a)
							st.roll = -0.5 * math.sin(a * math.pi)
						end)
					end },
					{ 3.2, function()
						S.fade(beet, 0.3)
						S.fade(disc, 0.3)
						for i = 1, 2 do
							S.fade(tuft[i], 0.3)
							S.fade(eyes[i], 0.3)
						end
						for i = 1, NT do
							S.fade(tiles[i], 0.3)
						end
					end },
				})
			end, "barbabietola")
		end,
	}
end
