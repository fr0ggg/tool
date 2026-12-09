-- ARCHEOLOGO (stella R, throw): il fossile che fa tremare il suolo resta. In piu' attorno al nemico si
-- pianta uno SCAVO: quattro picchetti e lo spago a quadrato (il riquadro e' l'avviso). Un pennellino
-- gigante spolvera la terra, "PIANO, PIANO...", e salta fuori un'AMMONITE enorme, una conchiglia fossile a
-- spirale che si mette a rotolare come una ruota e lo travolge. "E C'E' DELL'ALTRO!": dal buco schizza un
-- vaso di coccio che gli atterra in testa come un elmetto, "CLONK!". Cartellino: "REPERTO N. 1!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(215, 190, 140)
	local BONE = Color3.fromRGB(235, 225, 200)
	local CLAY = Color3.fromRGB(190, 105, 65)
	local STRING = Color3.fromRGB(240, 60, 60)
	local W = 4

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BONE
				local cS = item.colors[2] or SAND
				local c = G.fxColor(item.fx, STRING)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local F = CFrame.fromMatrix(P, side, UP)
				local corners = { Vector3.new(W, 0, W), Vector3.new(-W, 0, W), Vector3.new(-W, 0, -W), Vector3.new(W, 0, -W) }
				local bits = {}
				for i = 1, 4 do
					local a = F * corners[i]
					local b = F * corners[(i % 4) + 1]
					bits[#bits + 1] = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = Color3.fromRGB(150, 110, 70), mat = "Wood", cf = CFrame.new(a + UP * 0.8), life = L })
					bits[#bits + 1] = S.part({ size = Vector3.new(0.1, 0.1, W * 2), color = STRING, neon = true, cf = CFrame.lookAt((a + b) / 2 + UP * 1.3, b + UP * 1.3), life = L })
				end
				local dirt = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), color = cS, mat = "Sand", life = L })
				dirt.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
				local handle = S.part({ size = Vector3.new(0.4, 3, 0.4), color = Color3.fromRGB(200, 60, 50), life = 1.4 })
				local brush = S.part({ size = Vector3.new(1.8, 0.8, 0.5), color = Color3.fromRGB(240, 220, 160), life = 1.4 })
				S.loop(function(dt, t)
					if not handle.Parent then
						return false
					end
					local cf = CFrame.new(P + side * math.sin(t * 9) * 2 + UP * 2) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.5)
					handle.CFrame = cf * CFrame.new(0, 1.2, 0)
					brush.CFrame = cf * CFrame.new(0, -0.6, 0)
					return true
				end, 1.4)
				S.say(P + UP * 6, "SCAVO IN CORSO... PIANO, PIANO...", cS, 0.9)
				S.warn(P, W, 1.1, c)
				for i = 1, 3 do
					G.after(i * 0.3, function()
						S.show("smoke", P + UP * 0.5, { c = cS, n = 3 })
					end, "archeologo polvere")
				end
				local A0 = P - d * 1.5
				local B0 = P + d * 10
				S.seq({
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "UN'AMMONITE!", c = cB, size = 1.2 })
						local shell = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 4.6, 4.6), color = cB, mat = "Slate", life = 1.6 })
						local swirl = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 3, 3), color = cS, mat = "Slate", life = 1.6 })
						local core = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.4, 1.4), color = cB, mat = "Slate", life = 1.6 })
						local seen = {}
						local last = A0
						S.anim(0.7, function(a)
							local p = A0:Lerp(B0, a)
							local cf = CFrame.fromMatrix(p + UP * 2.3, side, UP) * CFrame.Angles(-a * 9, 0, 0)
							shell.CFrame = cf
							swirl.CFrame = cf * CFrame.new(0.05, 0.4, 0.3)
							core.CFrame = cf * CFrame.new(0.1, 0.8, 0.7)
							if S.alive(rec) and u.alive then
								S.sweep(u, last, p, 2.6, 8 * k, { knock = 16, up = 6, fx = item.fx, bag = rec }, seen)
							end
							last = p
						end, function()
							S.fade(shell, 0.4)
							S.fade(swirl, 0.4)
							S.fade(core, 0.4)
						end)
					end },
					{ 2.0, function()
						S.say(P + UP * 6, "E C'E' DELL'ALTRO!", cS, 0.6)
						S.warn(P, 3, 0.7, c)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local body = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.6, 2.4), color = CLAY, life = 1.6 })
						local neck = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = CLAY, life = 1.6 })
						S.anim(0.5, function(a)
							local p = P + UP * (1 + 9 * math.sin(a * math.pi) + 3 * a)
							local flip = CFrame.new(p) * CFrame.Angles(a * math.pi, 0, 0)
							body.CFrame = flip
							neck.CFrame = flip * CFrame.new(0, 1.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
						end, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 7, { tx = "CLONK!", c = CLAY, size = 1.2 })
								S.hit(u, P, 3, 6 * k, { knock = 2, stun = 0.9, fx = item.fx, bag = rec })
							end
						end)
					end },
					{ 3.0, function()
						S.say(P + UP * 8, "REPERTO N. 1!", cB, 0.7)
					end },
					{ 3.4, function()
						for i = 1, #bits do
							S.fade(bits[i], 0.4)
						end
						S.fade(dirt, 0.4)
					end },
				})
			end, "archeologo")
		end,
	}
end
