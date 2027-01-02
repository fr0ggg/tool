-- BANDIERA PIRATA (stella P, build): la bandiera che fa girare la testa ai nemici si pianta come sempre. In
-- piu' accanto al nemico sale un pennone e si issa una BANDIERA buffa con una faccia sorridente che fa
-- l'occhiolino, "ISSA!". Il vento la fa ondeggiare a onde sempre piu' grandi che corrono lungo la stoffa e
-- la punta schiocca come una frusta sopra di lui (il cerchio e' l'avviso): "FLAP!", "FLAP!", "SCHIOCCO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local N = 6
	local W = 1.4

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or BLACK
			local cD = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, Color3.fromRGB(190, 110, 255))
			G.after(0.2, function()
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
				local L = 3.6
				local B = S.ground(P - side * 8)
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(11, 0.5, 0.5), color = WOOD, mat = "Wood", life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(240, 195, 60), mat = "Metal", life = L })
				local strips = {}
				for i = 1, N do
					strips[i] = S.part({ size = Vector3.new(W + 0.05, 4, 0.2), color = cF, life = L })
				end
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.3), color = cD, life = L })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.3), color = cD, life = L })
				local grin = S.part({ size = Vector3.new(2.4, 0.35, 0.3), color = cD, life = L })
				local st = { sink = 11, y = 1, amp = 0.2, spd = 4, wink = 0 }
				local offs = {}
				S.loop(function(dt, t)
					if not pole.Parent then
						return false
					end
					local base = B - UP * st.sink
					pole.CFrame = CFrame.new(base + UP * 5.5) * CFrame.Angles(0, 0, math.pi / 2)
					ball.CFrame = CFrame.new(base + UP * 11.2)
					for i = 1, N do
						local f = i / N
						offs[i] = math.sin(t * st.spd - i * 0.9) * st.amp * f
						local at = base + UP * st.y + side * (0.3 + (i - 0.5) * W) + d * offs[i]
						strips[i].CFrame = CFrame.fromMatrix(at, side, UP) * CFrame.Angles(0, offs[i] * 0.4, 0)
					end
					eyeL.CFrame = strips[3].CFrame * CFrame.new(0, 0.8, 0.12)
					local wy = (math.fmod(t, 1.2) < 0.2) and 0.15 or 0.8
					eyeR.Size = Vector3.new(0.8, wy, 0.3)
					eyeR.CFrame = strips[5].CFrame * CFrame.new(0, 0.8, 0.12)
					grin.CFrame = strips[4].CFrame * CFrame.new(0, -0.8, 0.12)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.sink = 11 * (1 - S.ease.back(a))
				end)
				S.seq({ { 0.35, function()
					S.say(B + UP * 12, "ISSA!", cD, 0.6)
					S.anim(0.5, function(a)
						st.y = 1 + 7.5 * S.ease.out(a)
					end)
				end } })
				-- tre schiocchi sempre piu' forti: la punta della bandiera passa sopra il nemico
				local cracks = { { 1.4, 3, 0, "FLAP!" }, { 2, 4, 0, "FLAP!" }, { 2.6, 7, 14, "SCHIOCCO!" } }
				for j = 1, 3 do
					local cr = cracks[j]
					G.after(cr[1] - 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 4.5, 0.6, c)
						S.anim(0.55, function(a)
							st.amp = 0.2 + j * 1.2 * a
							st.spd = 4 + j * 3 * a
						end)
					end, "bandiera carica")
					G.after(cr[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (6 + j), { tx = cr[4], c = cD, size = 0.9 + j * 0.15 })
						S.show("ring", P + UP, { c = c, r = 5, n = j })
						local _, list = S.hit(u, P, 4.5, cr[2] * k, { knock = 6 + j * 4, up = cr[3], fx = item.fx, bag = rec })
						for n = 1, #list do
							S.status(list[n].u, "confuse", 0.8 + j * 0.3)
						end
						st.amp = 0.4
					end, "bandiera schiocco")
				end
				G.after(3.1, function()
					S.show("glyphs", P + UP * 4, { tx = "?!", c = c, n = 6, mode = "spin" })
					S.fade(pole, 0.4)
					S.fade(ball, 0.4)
					S.fade(eyeL, 0.4)
					S.fade(eyeR, 0.4)
					S.fade(grin, 0.4)
					for i = 1, N do
						S.fade(strips[i], 0.4)
					end
				end, "bandiera via")
			end, "bandiera_pirata")
		end,
	}
end
