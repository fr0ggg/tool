-- GRAFENE (stella L, buff): l'armatura sottilissima che ti fa prendere meta' dei colpi resta. In piu' davanti
-- a te si stende un FOGLIO di grafene fatto di dischetti neri che luccicano: "UN ATOMO DI SPESSORE!". Poi il
-- foglio si arrotola su se stesso come un tappeto e diventa un NANOTUBO: "ARROTOLATO!". Il tubo parte
-- rotolando lungo la striscia per terra (l'avviso) e schiaccia chi trova: "SCRUNCH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARBON = Color3.fromRGB(40, 42, 48)
	local SHINE = Color3.fromRGB(120, 200, 255)
	local COLS, ROWS = 4, 3
	local R = 1.1

	local function sheet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CARBON
		local c = G.fxColor(item.fx, SHINE)
		G.after(0.15, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local A = S.ground(G.pos(u) + d * 4)
			local L = 2.6
			local tiles = {}
			for r = 1, ROWS do
				for q = 1, COLS do
					local p = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.5, 1.5), color = ((r + q) % 2 == 0) and cC or c, mat = "Metal", life = L })
					tiles[#tiles + 1] = { p = p, s = (r - 1) * 1.6 + ((q % 2 == 0) and 0.8 or 0), x = (q - 2.5) * 1.4, th = (r - 1) * math.pi * 2 / ROWS }
				end
			end
			local st = { m = 0, roll = 0, c = A + UP * R }
			S.loop(function(dt, t)
				if not tiles[1].p.Parent then
					return false
				end
				for i = 1, #tiles do
					local ti = tiles[i]
					local flatP = A + d * ti.s + side * ti.x + UP * 0.15
					local th = ti.th + st.roll
					local n = UP * math.cos(th) + d * math.sin(th)
					local tubeP = st.c + n * R + side * ti.x
					local nn = UP:Lerp(n, st.m)
					if nn.Magnitude < 0.05 then
						nn = d
					end
					ti.p.CFrame = CFrame.fromMatrix(flatP:Lerp(tubeP, st.m), nn.Unit, side)
				end
				return t < L
			end, L)
			S.say(A + UP * 3, "UN ATOMO DI SPESSORE!", c, 0.7)
			S.show("sparkle", A + d * 2 + UP, { c = c, n = 6 })
			local B = A + d * 22
			local seen = {}
			S.seq({
				{ 0.45, function()
					S.anim(0.35, function(a)
						st.m = S.ease.inOut(a)
					end)
					S.say(A + UP * 4, "ARROTOLATO!", cC, 0.6)
					S.part({ size = Vector3.new(6, 0.06, 22), color = c, neon = true, transp = 0.55, life = 0.75, cf = S.face((A + B) / 2 + UP * 0.08, d) })
					if e then
						S.warn(S.ground(G.pos(e)), 3, 0.75, c)
					end
				end },
				{ 1.2, function()
					if not u.alive then
						return
					end
					local last = st.c
					S.anim(0.6, function(a)
						st.c = (A + d * 22 * a) + UP * R
						st.roll = (22 * a) / R
						if u.alive then
							S.sweep(u, last, st.c, 3.2, 9 * k, { knock = 16, up = 10, stun = 0.3, fx = item.fx, bag = bag }, seen)
						end
						last = st.c
					end, function()
						S.show("label", B + UP * 5, { tx = "SCRUNCH!", c = c, size = 1.3 })
						S.fx("thud", { pos = B, r = 3 })
						for i = 1, #tiles do
							S.fade(tiles[i].p, 0.4)
						end
					end)
				end },
			})
		end, "grafene")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sheet(ps, item)
		end,
	}
end
