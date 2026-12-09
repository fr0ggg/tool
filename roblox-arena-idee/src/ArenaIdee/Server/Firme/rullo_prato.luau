-- RULLO DA PRATO (stella N, throw): il rullo che rotola e schiaccia resta. In piu' accanto al nemico si
-- mette all'opera un RULLONE GIGANTE da giardiniere pignolo: "PRATO ALL'INGLESE!". Passa avanti e indietro
-- tre volte sopra il nemico (la striscia accesa e' l'avviso) e dietro di se' lascia le righe chiare e scure
-- di un prato perfetto. All'ultima passata il nemico resta stirato e intontito: "PIATTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(150, 215, 110)
	local DARK = Color3.fromRGB(60, 140, 55)
	local IRON = Color3.fromRGB(110, 115, 125)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or DARK
			local c = G.fxColor(item.fx, LIGHT)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local R, W, L = 1.6 * sz, 4.2 * sz, 16
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local d = G.flatDir(G.pos(u), e and G.pos(e) or (G.pos(u) + dir * 14))
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local st = { pos = S.ground(G.pos(u) + d * 14) + side * L / 2, roll = 0 }
				local drum = S.part({ shape = "Cylinder", size = Vector3.new(W, R * 2, R * 2), color = cR, mat = "Metal", life = 3.3 })
				local axle = S.part({ shape = "Cylinder", size = Vector3.new(W + 0.6, 0.5, 0.5), color = IRON, mat = "Metal", life = 3.3 })
				local bar = S.part({ size = Vector3.new(0.3, 0.3, 4.5), color = IRON, mat = "Metal", life = 3.3 })
				S.loop(function()
					if not drum.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos + UP * R, st.pos + UP * R + side)
					drum.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.roll, 0, 0)
					axle.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					bar.CFrame = cf * CFrame.Angles(math.rad(-40), 0, 0) * CFrame.new(0, 0, 2.6)
					return S.alive(rec)
				end, 3.3)
				S.say(st.pos + UP * 5, "PRATO ALL'INGLESE!", LIGHT, 0.9)
				-- una passata: corsia accesa, poi il rullo la percorre lasciando la riga d'erba
				local function pass(t0, n)
					local E, a0, b0
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						E = S.ground(e and e.alive and G.pos(e) or (G.pos(u) + d * 14))
						local s = (n % 2 == 1) and 1 or -1
						a0 = E + side * (L / 2) * s
						b0 = E - side * (L / 2) * s
						st.pos = a0
						S.part({ size = Vector3.new(W, 0.12, L), color = c, neon = true, transp = 0.55, life = 0.6, cf = CFrame.lookAt(E + UP * 0.1, E + UP * 0.1 + side) })
						S.warn(E, W * 0.6, 0.6, c)
					end, "rullo avviso")
					G.after(t0 + 0.6, function()
						if not (S.alive(rec) and u.alive and E) then
							return
						end
						local seen, last = {}, a0
						S.anim(0.4, function(a)
							local p = a0:Lerp(b0, a)
							st.pos = p
							st.roll = st.roll + ((n % 2 == 1) and 0.35 or -0.35)
							S.sweep(u, last + UP, p + UP, W * 0.55, 4 * k, { knock = 6, slow = 1.2, fx = item.fx, bag = rec }, seen)
							last = p
						end)
						S.part({ size = Vector3.new(W * 0.95, 0.08, L), color = (n % 2 == 1) and LIGHT or DARK, mat = "Grass", life = 2.2, cf = CFrame.lookAt(E + UP * 0.06, E + UP * 0.06 + side) + d * ((n - 2) * W * 0.95) })
						S.show("label", E + UP * 5, { tx = (n == 3) and "PIATTO!" or "RRRUM!", c = cR, size = (n == 3) and 1.4 or 1 })
						S.show("props", E, { mode = "cube", c = LIGHT, c2 = DARK, n = 6, size = 0.3 })
						if n == 3 then
							S.hit(u, E, W * 0.6, 2 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
							S.show("confetti", E + UP * 3, { c = LIGHT, c2 = DARK, n = 14 })
						end
					end, "rullo passata")
				end
				pass(0, 1)
				pass(0.75, 2)
				pass(1.5, 3)
				G.after(2.7, function()
					S.say(drum, "PERFETTO.", LIGHT, 0.6)
					S.fade(drum, 0.4)
					S.fade(axle, 0.4)
					S.fade(bar, 0.4)
				end, "rullo fine")
			end, "rullo prato")
		end,
	}
end
