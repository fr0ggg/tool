-- GRATICCIO (stella S, build): il graticcio coperto di rampicanti che ti fa da muro verde resta. In piu'
-- dietro al nemico spunta un secondo graticcio con un PERO A SPALLIERA: tre rami a zig-zag legati alle
-- stecche. In cima matura una pera gigante, "MATURA!", si stacca e rotola giu' lungo i rami come su una
-- pista di biglie, "TIC!... TAC!... TIC!", sempre piu' veloce. Dall'ultimo ramo fa il trampolino e piomba
-- sul nemico (il cerchio e' l'avviso): "PERA!", lui resta intontito e la pera rimbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 150, 100)
	local BRANCH = Color3.fromRGB(110, 75, 45)
	local LEAF = Color3.fromRGB(80, 160, 60)
	local PEAR = Color3.fromRGB(200, 215, 70)
	-- il percorso della pera sul graticcio (x = di lato, y = in alto)
	local PATH = { { -2.6, 7.3 }, { 2.6, 6.1 }, { 2.6, 5.2 }, { -2.6, 4.0 }, { -2.6, 3.1 }, { 2.9, 1.9 } }
	local BR = { { -2.9, 6.5, 2.9, 5.2 }, { 2.9, 4.4, -2.9, 3.1 }, { -2.9, 2.3, 2.9, 1.0 } }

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WOOD
				local cL = item.colors[2] or LEAF
				local c = G.fxColor(item.fx, PEAR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + d * 5
				local L = 3.5
				local st = { y = -8.5, pear = nil, spin = 0 }
				-- pezzi fissi del graticcio, in coordinate (x, y) sul pannello
				local parts = {}
				local function slat(x1, y1, x2, y2, w, col, mat)
					local p = S.part({ size = Vector3.new(w, w, 1), color = col, mat = mat, life = L })
					parts[#parts + 1] = { p = p, a = Vector3.new(x1, y1, 0), b = Vector3.new(x2, y2, 0) }
					return p
				end
				slat(-3.2, 0, -3.2, 8, 0.4, cW, "Wood")
				slat(3.2, 0, 3.2, 8, 0.4, cW, "Wood")
				slat(-3.2, 8, 3.2, 0, 0.25, cW, "Wood")
				slat(3.2, 8, -3.2, 0, 0.25, cW, "Wood")
				slat(-3.2, 4, 0, 8, 0.25, cW, "Wood")
				slat(0, 0, 3.2, 4, 0.25, cW, "Wood")
				for i = 1, 3 do
					local b = BR[i]
					slat(b[1], b[2], b[3], b[4], 0.45, BRANCH, "Wood")
				end
				local leaves = {}
				for i = 1, 3 do
					leaves[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 0.8, 1.2), color = cL, mat = "Grass", life = L })
				end
				local pearB = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = PEAR, life = L })
				local pearT = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = PEAR, life = L })
				local stem = S.part({ size = Vector3.new(0.15, 0.6, 0.15), color = BRANCH, life = L })
				local function world(v)
					return Q + side * v.X + UP * (v.Y + st.y) - d * (0.5 + v.Z)
				end
				S.loop(function(dt, t)
					if not pearB.Parent then
						return false
					end
					for i = 1, #parts do
						local s = parts[i]
						local A, B = world(s.a), world(s.b)
						s.p.Size = Vector3.new(s.p.Size.X, s.p.Size.Y, (B - A).Magnitude)
						s.p.CFrame = CFrame.lookAt((A + B) / 2, B)
					end
					for i = 1, 3 do
						local b = BR[i]
						leaves[i].CFrame = CFrame.new(world(Vector3.new((b[1] + b[3]) / 2, (b[2] + b[4]) / 2 + 0.4, 0.3)))
					end
					local pp = st.pear or world(Vector3.new(PATH[1][1], PATH[1][2] + 0.9, 0.3))
					local cf = CFrame.new(pp) * CFrame.fromAxisAngle(d, st.spin)
					pearB.CFrame = cf
					pearT.CFrame = cf * CFrame.new(0, 1.05, 0)
					stem.CFrame = cf * CFrame.new(0, 1.8, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -8.5 * (1 - S.ease.back(a))
				end, function()
					S.say(pearT, "MATURA!", PEAR, 0.5)
				end)
				S.show("label", Q + UP * 10, { tx = "PISTA DELLE PERE!", c = cL, size = 0.9 })
				S.warn(P, 3.2, 2.15, c)
				-- la pera rotola lungo il percorso (accelera: a^1.6)
				G.after(0.6, function()
					local pts = {}
					local tot = 0
					for i = 1, #PATH do
						pts[i] = world(Vector3.new(PATH[i][1], PATH[i][2], 0.3))
						if i > 1 then
							tot = tot + (pts[i] - pts[i - 1]).Magnitude
						end
					end
					local ticks = 0
					S.anim(1.15, function(a)
						local want = tot * (a ^ 1.6)
						local i = 2
						local acc = 0
						while i < #pts and acc + (pts[i] - pts[i - 1]).Magnitude < want do
							acc = acc + (pts[i] - pts[i - 1]).Magnitude
							i = i + 1
						end
						local seg = (pts[i] - pts[i - 1]).Magnitude
						local f = math.clamp((want - acc) / math.max(seg, 0.01), 0, 1)
						st.pear = pts[i - 1]:Lerp(pts[i], f)
						st.spin = st.spin + 0.25
						if i - 2 > ticks and i % 2 == 0 then
							ticks = i - 2
							S.say(st.pear, (ticks % 4 == 0) and "TAC!" or "TIC!", BRANCH, 0.25)
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.pear
						S.anim(0.4, function(a)
							st.pear = from:Lerp(P + UP * 2, a) + UP * math.sin(a * math.pi) * 3
							st.spin = st.spin + 0.35
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "PERA!", c = PEAR, size = 1.3 })
							S.fx("pop", { c = PEAR, pos = P + UP * 2, r = 3.2 })
							local _, list = S.hit(u, P, 3.2, 11 * k, { knock = 12, up = 8, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "confuse", 1)
							end
							local p0 = st.pear
							S.anim(0.5, function(a)
								st.pear = p0:Lerp(P - d * 7, a) + UP * math.sin(a * math.pi) * 4
							end)
						end)
					end)
				end, "graticcio pera")
				G.after(3.1, function()
					for i = 1, #parts do
						S.fade(parts[i].p, 0.3)
					end
					for _, p in ipairs({ leaves[1], leaves[2], leaves[3], pearB, pearT, stem }) do
						S.fade(p, 0.3)
					end
				end, "graticcio fine")
			end, "graticcio")
		end,
	}
end
