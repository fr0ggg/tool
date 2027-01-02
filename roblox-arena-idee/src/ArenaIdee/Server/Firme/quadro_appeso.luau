-- QUADRO (stella J, throw): il quadro che vola e confonde resta. In piu' davanti a te compare un quadro
-- appeso al suo chiodo: una marina con il cielo, il sole e le onde dipinte che si muovono davvero.
-- "MARE MOSSO...": le onde si alzano, il quadro si inclina in avanti e a terra si accende la corsia.
-- "SPLASH!": un'onda vera esce dalla tela e travolge chi trova; poi salta fuori anche un pesce dipinto
-- che piomba sul nemico ("BLUB!"). Alla fine il quadro e' rimasto senza mare: "ASCIUTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(225, 180, 60)
	local SKY = Color3.fromRGB(130, 190, 240)
	local SEA = Color3.fromRGB(30, 90, 180)
	local FOAM = Color3.fromRGB(235, 245, 255)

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
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local gold = item.colors[1] or GOLD
			local sea = item.colors[2] or SEA
			local c = G.fxColor(item.fx, sea)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u)) + d * 3.5
				local nail = A + UP * 7.5 * z
				local L = 3.3
				local W = 6 * z
				-- pezzi del quadro: { parte, posizione rispetto al chiodo }
				local bits = {}
				local function add(spec, off)
					spec.life = L
					local p = S.part(spec)
					bits[#bits + 1] = { p, off }
					return p
				end
				add({ size = Vector3.new(W, 2 * z, 0.2), color = SKY }, CFrame.new(0, -1.6 * z, 0))
				local seaP = add({ size = Vector3.new(W, 2 * z, 0.2), color = sea }, CFrame.new(0, -3.6 * z, 0))
				add({ shape = "Cylinder", size = Vector3.new(0.1, 1.3 * z, 1.3 * z), color = Color3.fromRGB(255, 210, 60), neon = true },
					CFrame.new(1.8 * z, -1.4 * z, -0.15) * CFrame.Angles(0, math.pi / 2, 0))
				local waves = {}
				for i = 1, 3 do
					waves[i] = add({ size = Vector3.new(W * 0.8, 0.25, 0.1), color = FOAM }, CFrame.new(0, (-2.9 - i * 0.55) * z, -0.15))
				end
				add({ size = Vector3.new(W + 0.6, 0.4, 0.4), color = gold, mat = "Metal" }, CFrame.new(0, -0.6 * z, 0))
				add({ size = Vector3.new(W + 0.6, 0.4, 0.4), color = gold, mat = "Metal" }, CFrame.new(0, -4.6 * z, 0))
				add({ size = Vector3.new(0.4, 4.4 * z, 0.4), color = gold, mat = "Metal" }, CFrame.new(-W / 2 - 0.1, -2.6 * z, 0))
				add({ size = Vector3.new(0.4, 4.4 * z, 0.4), color = gold, mat = "Metal" }, CFrame.new(W / 2 + 0.1, -2.6 * z, 0))
				add({ size = Vector3.new(0.3, 0.3, 0.6), color = Color3.fromRGB(80, 80, 85), mat = "Metal" }, CFrame.new(0, 0, 0.2))
				local st = { tilt = 0, waves = 0.2 }
				S.loop(function(dt, t)
					if not (seaP.Parent and S.alive(rec)) then
						return false
					end
					local base = CFrame.lookAt(nail, nail + d) * CFrame.Angles(st.tilt, 0, 0)
					for i = 1, #bits do
						local b = bits[i]
						local off = b[2]
						for j = 1, 3 do
							if b[1] == waves[j] then
								off = off * CFrame.new(math.sin(t * 5 + j * 1.7) * st.waves * 2, math.cos(t * 6 + j) * st.waves, 0)
							end
						end
						b[1].CFrame = base * off
					end
					return t < L
				end, L)
				S.say(nail + UP, "MARE MOSSO...", c, 0.9)
				S.anim(0.6, function(a)
					st.waves = 0.2 + a * 0.5
				end)
				local B = P + d * 2
				S.seq({
					{ 0.55, function()
						if not S.alive(rec) then
							return
						end
						S.part({ size = Vector3.new(W * 0.8, 0.1, (B - A).Magnitude), color = c, neon = true, transp = 0.5, life = 0.8,
							cf = CFrame.lookAt((A + B) / 2 + UP * 0.08, B + UP * 0.08) })
						S.warn(P, 3, 0.8, c)
						S.anim(0.5, function(a)
							st.tilt = S.ease.back(a) * 0.9
						end)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", A + UP * 6, { tx = "SPLASH!", c = FOAM, size = 1.3 })
						local wave = S.part({ size = Vector3.new(W, 3, 2), color = sea, mat = "Glass", transp = 0.25, life = 0.9 })
						local seen = {}
						local prev = A + UP * 1.5
						S.anim(0.45, function(a)
							if not wave.Parent then
								return
							end
							local p = A:Lerp(B, a) + UP * 1.5
							wave.Size = Vector3.new(W * (0.8 + a * 0.4), 3 - a, 2)
							wave.CFrame = CFrame.lookAt(p, p + d)
							S.sweep(u, prev, p, 2.8, 8 * k, { knock = 26, fx = item.fx, bag = rec }, seen)
							prev = p
						end, function()
							S.fx("pop", { c = FOAM, pos = B + UP, r = 3 })
							S.fade(wave, 0.3)
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 2.5, 0.65, c)
						local fish = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.fromRGB(250, 140, 40), life = 1.2 })
						S.say(fish, "BLUB!", Color3.fromRGB(250, 140, 40), 0.8)
						S.fly(fish, nail - UP * 3, P + UP * 0.8, 0.65, 6, function()
							S.remove(fish)
							if not u.alive then
								return
							end
							S.show("label", P + UP * 5, { tx = "BLUB!", c = Color3.fromRGB(250, 140, 40), size = 1 })
							local _, list = S.hit(u, P, 2.5, 4 * k, { knock = 6, fx = item.fx, bag = rec })
							for j = 1, #(list or {}) do
								S.status(list[j].u, "confuse", 1.5, 1, u)
							end
						end, 2)
					end },
					{ 2.6, function()
						if seaP.Parent then
							seaP.Color = Color3.fromRGB(225, 210, 170)
							S.show("label", nail + UP * 1.5, { tx = "ASCIUTTO!", c = gold, size = 0.9 })
						end
					end },
					{ 2.8, function()
						for i = 1, #bits do
							if bits[i][1].Parent then
								S.fade(bits[i][1], 0.4)
							end
						end
					end },
				})
			end, "quadro")
		end,
	}
end
