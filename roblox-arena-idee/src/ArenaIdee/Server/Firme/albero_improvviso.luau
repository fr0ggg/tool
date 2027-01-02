-- ALBERO IMPROVVISO (stella M, build): l'albero-muro che spunta di colpo resta. In piu' accanto al nemico
-- spunta un secondo alberello, "POP!", cosi' all'improvviso che si spaventa da solo: spalanca due occhioni,
-- "EH?! DOVE SONO?", vede il nemico e va nel panico: "AIUTOOO!". Si tira su le radici come una gonna e
-- scappa correndogli dritto addosso (la striscia verde per terra e' l'avviso), poi si accorge che ha
-- sbagliato strada e ripassa di corsa dall'altra parte. Alla fine si tuffa sotto terra: "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(120, 80, 45)
	local LEAF = Color3.fromRGB(70, 170, 60)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local BLACK = Color3.fromRGB(20, 20, 20)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cLeaf = item.colors[1] or LEAF
			local cBark = item.colors[2] or BARK
			local c = G.fxColor(item.fx, cLeaf)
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
				local A, B = P + side * 5, P - side * 6
				local bits = {}
				local function add(spec, off)
					spec.life = 4
					bits[#bits + 1] = { p = S.part(spec), off = off }
				end
				add({ shape = "Cylinder", size = Vector3.new(4, 1.3, 1.3), color = cBark, mat = "Wood" }, CFrame.new(0, 2.6, 0) * ROT)
				add({ shape = "Ball", size = Vector3.new(4.6, 4, 4.6), color = cLeaf, mat = "Grass" }, CFrame.new(0, 5.6, 0))
				for i = 1, 2 do
					local x = (i == 1) and -0.75 or 0.75
					add({ shape = "Ball", size = Vector3.new(0.9, 1.1, 0.9), color = WHITE }, CFrame.new(x, 5.3, -2.1))
					add({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK }, CFrame.new(x, 5.3, -2.55))
					add({ shape = "Wedge", size = Vector3.new(0.6, 0.6, 1.4), color = cBark, mat = "Wood" }, CFrame.new(x, 0.55, -0.4))
				end
				local st = { pos = A, look = -side, sink = -6, hop = 0, step = 0 }
				S.loop(function()
					if not (S.alive(rec) and bits[1].p.Parent) then
						return false
					end
					local K = S.face(st.pos + UP * (st.sink + st.hop), st.look)
					for i = 1, #bits do
						local off = bits[i].off
						if i == 5 or i == 8 then
							local sg = (i == 5) and 0 or math.pi
							off = CFrame.new(0, 0.5 * math.max(0, math.sin(st.step + sg)), 0) * off
						end
						bits[i].p.CFrame = K * off
					end
					return true
				end, 4)
				-- POP!
				S.anim(0.25, function(a)
					st.sink = -6 + 6 * S.ease.back(a)
				end)
				S.show("label", A + UP * 9, { tx = "POP!", c = c, size = 1 })
				S.fx("uproot", { pos = A, r = 2.5 })
				local function run(from, to, t, dmg, seen)
					st.look = G.flatDir(from, to)
					local last = from
					S.anim(t, function(a)
						st.pos = from:Lerp(to, a)
						st.step = a * 20
						st.hop = 0.6 * math.abs(math.sin(a * math.pi * 5))
						if u.alive then
							S.sweep(u, last, st.pos, 2.2, dmg * k, { knock = 25, up = 8, fx = item.fx, bag = rec }, seen)
						end
						last = st.pos
					end)
				end
				S.seq({
					{ 0.35, function()
						if bits[2].p.Parent then
							S.say(bits[2].p, "EH?! DOVE SONO?", WHITE, 0.7)
						end
					end },
					{ 0.85, function()
						st.look = -side
						if bits[2].p.Parent then
							S.say(bits[2].p, "UN NEMICO! AIUTOOO!", c, 0.9)
						end
						S.warn(P, 3, 0.85, c)
						for i = 0, 5 do
							S.part({ size = Vector3.new(1.6, 0.1, 1.4), cf = S.face(A:Lerp(B, i / 5) + UP * 0.06, side), color = c, neon = true, transp = 0.45, life = 2.3 })
						end
					end },
					{ 1.7, function()
						run(A, B, 0.5, 7, {})
					end },
					{ 2.35, function()
						if bits[2].p.Parent then
							S.say(bits[2].p, "STRADA SBAGLIATA!", c, 0.6)
						end
						run(B, A, 0.5, 4, {})
					end },
					{ 3.0, function()
						S.show("label", A + UP * 6, { tx = "PLOF!", c = c, size = 1 })
						S.fx("poof", { c = cLeaf, pos = A, r = 3 })
						S.anim(0.35, function(a)
							st.sink = -7 * a * a
						end, function()
							for i = 1, #bits do
								S.remove(bits[i].p)
							end
						end)
					end },
				})
			end, "albero improvviso")
		end,
	}
end
