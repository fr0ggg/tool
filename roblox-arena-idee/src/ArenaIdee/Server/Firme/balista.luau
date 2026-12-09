-- BALISTA (stella H, build): i pezzi cadono dal cielo e si montano da soli davanti a te ("CLONK!"):
-- carrello con le ruote, rotaia, due bracci e la corda, con sopra un TRONCO intero come freccia. La
-- balista si gira verso il nemico, la corda si tende ("CRIC... CRIC...") e a terra si accende la lunga
-- corsia di tiro. "TUNK!": il tronco parte come un ariete volante e si porta dietro chi trova, poi si
-- pianta per terra in fondo e vibra: "TOING!". Lo fa due volte, poi la balista si smonta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local IRON = Color3.fromRGB(90, 90, 95)
	local ROPE = Color3.fromRGB(230, 215, 170)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local s = math.clamp((item.size or 1) * 0.5, 0.8, 1.4)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local wood = item.colors[1] or WOOD
			local iron = item.colors[2] or IRON
			local st = { pos = S.ground(G.pos(u) + (dir or S.dir(u)) * 5), d = dir or S.dir(u), pull = 0, drop = 1, logOut = false }
			-- i pezzi della balista (si muovono insieme in draw)
			local function mk(x, y, z, col, mat, shape)
				return S.part({ shape = shape, size = Vector3.new(x, y, z) * s, color = col, mat = mat, life = 6 })
			end
			local P = {
				base = mk(3, 0.8, 5, wood, "Wood"), rail = mk(0.8, 0.4, 6.5, wood, "Wood"),
				armL = mk(3.4, 0.4, 0.4, iron, "Metal"), armR = mk(3.4, 0.4, 0.4, iron, "Metal"),
				cord = mk(5, 0.12, 0.12, ROPE, "Fabric"), log = mk(5, 0.9, 0.9, wood, "Wood", "Cylinder"),
				wL = mk(0.5, 1.8, 1.8, iron, "Metal", "Cylinder"), wR = mk(0.5, 1.8, 1.8, iron, "Metal", "Cylinder"),
			}
			local function put(p, cf)
				if p.Parent then
					p.CFrame = cf
				end
			end
			local function draw()
				local B = S.face(st.pos, st.d) + UP * (st.drop * 14)
				local sw = 0.35 + st.pull * 0.45
				put(P.base, B * CFrame.new(0, 1.2 * s, 0))
				put(P.rail, B * CFrame.new(0, 1.8 * s, -0.5 * s))
				put(P.wL, B * CFrame.new(-1.7 * s, 0.9 * s, 1.2 * s))
				put(P.wR, B * CFrame.new(1.7 * s, 0.9 * s, 1.2 * s))
				put(P.armL, B * CFrame.new(0, 2.1 * s, -3.4 * s) * CFrame.Angles(0, -sw, 0) * CFrame.new(-1.7 * s, 0, 0))
				put(P.armR, B * CFrame.new(0, 2.1 * s, -3.4 * s) * CFrame.Angles(0, sw, 0) * CFrame.new(1.7 * s, 0, 0))
				put(P.cord, B * CFrame.new(0, 2.1 * s, -3.4 * s + math.sin(sw) * 3.4 * s + st.pull * 0.4 * s))
				if not st.logOut then
					put(P.log, B * CFrame.new(0, 2.5 * s, (-1 + st.pull * 1.5) * s) * CFrame.Angles(0, math.pi / 2, 0))
				end
			end
			-- montaggio: i pezzi cadono dal cielo
			S.anim(0.6, function(a)
				st.drop = (1 - a) * (1 - a)
				draw()
			end, function()
				st.drop = 0
				draw()
				S.show("label", st.pos + UP * 5, { tx = "CLONK!", c = wood, size = 1 })
				S.fx("build", { c = wood, pos = st.pos, r = 4 })
			end)
			local function shot(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 70)
				if e then
					local d = G.flatDir(st.pos, G.pos(e))
					if d.Magnitude > 0.5 then
						st.d = d
					end
				end
				st.logOut = false
				local L = 40
				local o = st.pos + UP * 2.5 * s
				S.part({ size = Vector3.new(3, 0.1, L), color = c, neon = true, transp = 0.55, life = 0.85,
					cf = S.face(st.pos + st.d * (L / 2 + 2) + UP * 0.08, st.d) })
				S.say(P.base, "CRIC... CRIC...", ROPE, 0.8)
				S.anim(0.8, function(a)
					st.pull = a
					draw()
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.pull = 0
					st.logOut = true
					draw()
					S.show("label", o + UP * 3, { tx = "TUNK!", c = wood, size = 1.1 })
					local seen, carried = {}, {}
					local last = o
					S.anim(0.55, function(a, dt)
						local p = o + st.d * (2 + (L - 2) * a)
						if P.log.Parent then
							P.log.CFrame = CFrame.lookAt(p, p + st.d) * CFrame.Angles(0, math.pi / 2, 0)
						end
						local hits = S.sweep(u, last, p, 2.6, 10 * k, { knock = 5, fx = item.fx, bag = rec }, seen)
						for i = 1, #hits do
							carried[#carried + 1] = hits[i]
						end
						for i = 1, #carried do
							local v = carried[i]
							if v.alive then
								G.pull(v, (p - last) * 0.85)
							end
						end
						last = p
					end, function()
						local endp = S.ground(o + st.d * L)
						S.show("label", endp + UP * 4, { tx = "TOING!", c = wood, size = 1 })
						S.shake(endp, 1)
						for i = 1, #carried do
							S.hitOne(u, carried[i], 4 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
						end
						-- il tronco si pianta in fondo e vibra, poi torna sulla rotaia (o sparisce)
						S.anim(0.6, function(a)
							if P.log.Parent then
								P.log.CFrame = CFrame.lookAt(endp + UP * 1.5, endp + UP * 1.5 + st.d) * CFrame.Angles(math.rad(-35), math.pi / 2 + math.sin(a * 30) * 0.12 * (1 - a), 0)
							end
						end, function()
							st.logOut = n == 2
							P.log.Transparency = (n == 2) and 1 or 0
							draw()
						end)
					end)
				end)
			end
			for n = 1, 2 do
				G.after(0.8 + (n - 1) * 2.4, function()
					shot(n)
				end, "balista")
			end
			G.after(5.2, function()
				for _, p in pairs(P) do
					S.fade(p, 0.6)
				end
			end, "balista")
		end,
	}
end
