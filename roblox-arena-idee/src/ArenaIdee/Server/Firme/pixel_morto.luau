-- PIXEL MORTO (stella O, trap): i tre quadratini che danno la scossa restano. In piu' sotto il nemico si
-- accende una GRIGLIA di pixel giganti che fa il test dello schermo: tutta rossa, tutta verde, tutta blu
-- ("TEST SCHERMO...", la griglia e' l'avviso). Solo il pixel in mezzo resta nero: "QUESTO E' MORTO". Dopo il
-- blu la griglia da' la scossa, "ZZZAP!", e il pixel nero si offende: salta su come un cubetto arrabbiato,
-- "MORTO A CHI?!", e gli ricade in testa: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEST = { Color3.fromRGB(255, 40, 40), Color3.fromRGB(40, 255, 70), Color3.fromRGB(50, 90, 255) }
	local BLACK = Color3.fromRGB(15, 15, 18)
	local W = 3

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or TEST[1]
			local c = G.fxColor(item.fx, cR)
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
				local px = {}
				for gx = -1, 1 do
					for gy = -1, 1 do
						if not (gx == 0 and gy == 0) then
							local p = P + side * gx * (W + 0.2) + d * gy * (W + 0.2)
							px[#px + 1] = { part = S.part({ size = Vector3.new(W, 0.3, W), color = Color3.fromRGB(60, 60, 60), life = L }), at = p }
						end
					end
				end
				local dead = S.part({ size = Vector3.new(W, 0.3, W), color = item.colors[2] or BLACK, life = L })
				local eyes = {}
				for s = 1, 2 do
					eyes[s] = S.part({ size = Vector3.new(0.6, 0.25, 0.15), color = Color3.new(1, 1, 1), neon = true, transp = 1, life = L })
				end
				-- rise = griglia che sale, h = altezza del pixel nero, cube = da piastrella a cubetto
				local st = { rise = 0, h = 0, cube = 0, spin = 0 }
				S.loop(function(dt, t)
					if not dead.Parent then
						return false
					end
					local y = -0.3 + 0.45 * st.rise
					for i = 1, #px do
						px[i].part.CFrame = CFrame.lookAt(px[i].at + UP * y, px[i].at + UP * y + d)
					end
					local sy = 0.3 + (W - 0.6 - 0.3) * st.cube
					local cf = CFrame.lookAt(P + UP * (y + st.h + sy / 2), P + UP * (y + st.h + sy / 2) - d) * CFrame.Angles(0, st.spin, 0)
					dead.Size = Vector3.new(W - 0.6 * st.cube, sy, W - 0.6 * st.cube)
					dead.CFrame = cf
					for s = 1, 2 do
						local sx = (s == 1) and -1 or 1
						eyes[s].CFrame = cf * CFrame.new(sx * 0.55, sy * 0.15, -(W - 0.6) / 2 - 0.05) * CFrame.Angles(0, 0, -sx * 0.35)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.2, function(a)
					st.rise = a
				end)
				S.warn(P, 4.6, 1.35, c)
				S.show("label", P + UP * 8, { tx = "TEST SCHERMO...", c = Color3.new(1, 1, 1), size = 0.9 })
				for n = 1, 3 do
					G.after(0.15 + (n - 1) * 0.4, function()
						for i = 1, #px do
							px[i].part.Color = TEST[n]
							px[i].part.Material = Enum.Material.Neon
						end
					end, "pixel test")
				end
				G.after(0.6, function()
					S.say(P + UP * 4, "QUESTO E' MORTO", Color3.new(1, 1, 1), 0.8)
				end, "pixel morto")
				S.seq({
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, #px do
							px[i].part.Color = Color3.new(1, 1, 1)
						end
						S.show("label", P + UP * 6, { tx = "ZZZAP!", c = c, size = 1.3 })
						S.show("sparkle", P + UP * 1, { c = c, n = 8 })
						S.hit(u, P, 4.6, 5 * k, { knock = 4, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 1.45, function()
						for s = 1, 2 do
							eyes[s].Transparency = 0
						end
						S.anim(0.5, function(a)
							st.cube = math.min(1, a * 2)
							st.h = 9 * S.ease.out(a)
							st.spin = a * math.pi * 2
						end)
						S.say(P + UP * 13, "MORTO A CHI?!", cR, 0.8)
						S.warn(P, 3, 0.8, c)
						for i = 1, #px do
							S.fade(px[i].part, 0.5)
						end
					end },
					{ 2.05, function()
						S.anim(0.2, function(a)
							st.h = 9 * (1 - a * a)
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TOC!", c = cR, size = 1.3 })
						S.show("props", P + UP * 1, { c = BLACK, n = 5, mode = "cube" })
						S.hit(u, P, 3, 7 * k, { knock = 10, up = 8, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						S.fade(dead, 0.4)
						for s = 1, 2 do
							S.fade(eyes[s], 0.4)
						end
					end },
				})
			end, "pixel_morto")
		end,
	}
end
