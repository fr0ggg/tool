-- BATTERIA AL LIMONE (stella O, throw): il limone coi fili che schizza succo elettrico resta. In piu' da
-- terra saltano fuori QUATTRO LIMONI in fila verso il nemico, ognuno con la sua linguetta di rame, legati
-- da fili colorati. Si accendono uno dopo l'altro, "0,9 V... 1,8 V... 2,7 V... 3,6 V!", e una scintilla
-- corre lungo i fili fino ai piedi del nemico (il cerchio e' l'avviso). Li' spunta dal pavimento un LED
-- gigante che si accende di colpo, "LUCE!", e lo sbalza via. I limoni, sfiniti: "SPREMUTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEMON = Color3.fromRGB(255, 230, 50)
	local COPPER = Color3.fromRGB(215, 120, 60)
	local WIRE = Color3.fromRGB(60, 200, 90)
	local LEDRED = Color3.fromRGB(255, 60, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cL = item.colors[1] or LEMON
			local c = G.fxColor(item.fx, LEMON)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local dist = math.max(8, (P - A).Magnitude)
				local L = 3.1
				local spots, lem, tab, wires = {}, {}, {}, {}
				for i = 1, 4 do
					spots[i] = S.ground(A + d * (dist * (0.12 + i * 0.1)) + side * ((i % 2) * 2 - 1) * 0.8)
					lem[i] = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.4, 1.4), color = cL, life = L })
					tab[i] = S.part({ size = Vector3.new(0.4, 1, 0.08), color = COPPER, mat = "Metal", life = L })
					wires[i] = S.part({ size = Vector3.new(0.15, 0.15, 0.15), color = WIRE, life = L })
				end
				spots[5] = P
				local spark = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, transp = 1, life = L })
				local dome = S.part({ shape = "Ball", size = Vector3.new(2.4, 3, 2.4), color = LEDRED, transp = 0.4, life = L })
				local socket = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.8, 2.8), color = Color3.fromRGB(220, 220, 225), life = L })
				-- rise = limoni che spuntano, led = LED che sale (0..1), on = limoni accesi, sq = spremuta
				local st = { rise = 0, led = 0, on = 0, sq = 0 }
				S.loop(function(dt, t)
					if not lem[1].Parent then
						return false
					end
					for i = 1, 4 do
						local hop = (i <= st.on) and math.abs(math.sin(t * 10 + i)) * 0.25 or 0
						local p = spots[i] + UP * ((0.7 + hop) * st.rise - (1 - st.rise) * 1.5)
						lem[i].CFrame = S.face(p, d) * CFrame.Angles(0, math.pi / 2, 0)
						lem[i].Size = Vector3.new(1.9 + st.sq * 0.6, 1.4 - st.sq * 0.8, 1.4)
						tab[i].CFrame = S.face(p + UP * 0.9, d)
						local a, b = p + UP * 0.6, spots[i + 1] + UP * 0.2
						if i == 4 then
							b = P + UP * 0.2
						end
						wires[i].Size = Vector3.new(0.15, 0.15, (b - a).Magnitude)
						wires[i].CFrame = CFrame.lookAt((a + b) / 2, b)
					end
					local ly = -3 + st.led * 3.4
					socket.CFrame = CFrame.new(P + UP * (ly + 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
					dome.CFrame = CFrame.new(P + UP * (ly + 1.8))
					return true
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.say(spots[1] + UP * 3, "PRONTI? SPREMETEVI!", cL, 0.6)
				local volts = { "0,9 V", "1,8 V", "2,7 V", "3,6 V!" }
				for i = 1, 4 do
					G.after(0.3 + (i - 1) * 0.18, function()
						if lem[i].Parent then
							st.on = i
							lem[i].Material = Enum.Material.Neon
							wires[i].Color = c
							wires[i].Material = Enum.Material.Neon
							S.show("label", spots[i] + UP * 3, { tx = volts[i], c = c, size = 0.6 + i * 0.1 })
						end
					end, "limone volt")
				end
				S.seq({
					{ 1.0, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, 3.6, 0.75, c)
						spark.Transparency = 0
						S.anim(0.6, function(a)
							local f = a * 4
							local i = math.min(4, math.floor(f) + 1)
							local p0 = spots[i] + UP * 0.6
							local p1 = (i == 4 and P or spots[i + 1]) + UP * 0.3
							spark.Position = p0:Lerp(p1, f - (i - 1))
						end, function()
							spark.Transparency = 1
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.led = a
						end)
						dome.Transparency = 0.05
						dome.Material = Enum.Material.Neon
						S.show("label", P + UP * 7, { tx = "LUCE!", c = LEDRED, size = 1.4 })
						S.show("flash", P, { c = LEDRED, r = 9 })
						S.hit(u, P, 3.6, 10 * k, { knock = 10, up = 6, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.2, function()
						S.anim(0.25, function(a)
							st.sq = a
						end)
						S.say(spots[2] + UP * 3, "SPREMUTI!", cL, 0.5)
						S.show("props", spots[2] + UP, { mode = "ball", c = cL, n = 8, size = 0.25 })
						for i = 1, 4 do
							lem[i].Material = Enum.Material.SmoothPlastic
						end
					end },
					{ 2.6, function()
						for i = 1, 4 do
							S.fade(lem[i], 0.4)
							S.fade(tab[i], 0.4)
							S.fade(wires[i], 0.4)
						end
						S.fade(dome, 0.4)
						S.fade(socket, 0.4)
					end },
				})
			end, "batteria_limone")
		end,
	}
end
