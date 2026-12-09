-- CAZZUOLA (stella I, costruzione): il muretto si tira su come sempre. In piu' la cazzuola gigante parte di
-- corsa e costruisce al volo un MURETTO A PERDIFIATO, dritto da te fino al nemico (la striscia e il cerchio
-- sono l'avviso): "CIAF-TOC! CIAF-TOC!", malta e mattone, malta e mattone, sempre piu' veloce. Ogni mattone
-- che spunta da' una botta a chi ci sta sopra, e l'ultimo, enorme, arriva addosso al nemico: "ULTIMO
-- MATTONE!". Poi il muretto si sbriciola in polvere dal fondo verso di te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local BRICK = Color3.fromRGB(180, 75, 50)
	local MORTAR = Color3.fromRGB(170, 165, 155)
	local NB = 9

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
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cB = item.colors[1] or STEEL
			local cH = item.colors[2] or WOOD
			local fxc = G.fxColor(item.fx, MORTAR)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.5 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				A = S.ground(A + d * 3 + side * 2.5)
				local B = S.ground(P - d * 2.2)
				local D = (B - A).Magnitude
				local T = 3.2
				-- la striscia d'avviso dove correra' il muretto
				local lane = S.part({ size = Vector3.new(1.6, 0.1, D), color = fxc, neon = true, transp = 0.6, life = 1.4,
					cf = CFrame.lookAt((A + B) / 2 + UP * 0.08, B + UP * 0.08) })
				S.fade(lane, 1.3)
				S.warn(P, 3, 1.4, fxc)
				local blade = S.part({ size = Vector3.new(2.6 * sz, 0.2, 2.6 * sz), color = cB, mat = "Metal", life = T })
				local grip = S.part({ shape = "Cylinder", size = Vector3.new(2 * sz, 0.6, 0.6), color = cH, mat = "Wood", life = T })
				local st = { pos = A, bob = 0 }
				S.loop(function(dt, t)
					if not (blade.Parent and S.alive(rec)) then
						return false
					end
					local p = st.pos + UP * (2.6 + math.abs(math.sin(t * 22)) * st.bob)
					local F = CFrame.lookAt(p, p + d) * CFrame.Angles(-0.5, 0, 0)
					blade.CFrame = F * CFrame.Angles(0, math.pi / 4, 0)
					grip.CFrame = F * CFrame.new(0, 0.9, 1.6 * sz) * CFrame.Angles(0, math.pi / 2, 0)
					return true
				end, T)
				S.say(grip, "MURETTO AL VOLO!", cB, 0.7)
				local bricks = {}
				local seen = {}
				for i = 1, NB do
					local big = (i == NB)
					local tm = 0.55 + 0.9 * math.sqrt((i - 1) / (NB - 1))
					G.after(tm, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local p = big and S.ground(P - d * 0.6) or A:Lerp(B, (i - 1) / (NB - 1))
						st.pos = p
						st.bob = 0.8
						local size = big and Vector3.new(3.2, 2.4, 1.8) or Vector3.new(1.4, 1, 1.9)
						local br = S.part({ size = size, color = BRICK, mat = "Brick", life = T - tm + 0.4 })
						bricks[#bricks + 1] = br
						S.anim(0.1, function(a)
							br.CFrame = CFrame.lookAt(p, p + d) * CFrame.new(0, size.Y * (a - 0.5), 0)
						end)
						if big then
							S.show("label", P + UP * 6, { tx = "ULTIMO MATTONE!", c = BRICK, size = 1.3 })
							S.show("props", P + UP * 0.5, { mode = "ball", c = fxc, n = 10, size = 0.4 })
							S.shake(P, 0.6)
							S.hit(u, P, 3, 8 * k, { knock = 20, up = 8, stun = 0.5, fx = item.fx, bag = rec })
						else
							if i % 2 == 1 then
								S.show("label", p + UP * 3, { tx = "CIAF-TOC!", c = cB, size = 0.6 })
							end
							local _, list = S.hit(u, p, 1.4, 2 * k, { knock = 0, up = 6, fx = item.fx, bag = rec, skip = seen })
							for j = 1, #list do
								seen[list[j].u] = true
							end
						end
					end, "cazzuola mattone")
				end
				G.after(2.2, function()
					st.bob = 0
					for i = #bricks, 1, -1 do
						local br = bricks[i]
						G.after((#bricks - i) * 0.06, function()
							if br.Parent then
								S.fx("poof", { c = MORTAR, pos = br.Position, r = 1.2 })
								S.fade(br, 0.2)
							end
						end, "cazzuola polvere")
					end
					S.fade(blade, 0.5)
					S.fade(grip, 0.5)
				end, "cazzuola fine")
			end, "cazzuola")
		end,
	}
end
