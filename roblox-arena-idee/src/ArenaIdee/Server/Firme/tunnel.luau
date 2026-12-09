-- TUNNEL (stella J, movimento): ti infili sotto terra e sbuchi molto piu' avanti come sempre. In piu' dove
-- sbuchi resta la bocca di una galleria di pietra: dentro si accende un fanale, si sente "TRRR... TRRR..."
-- e per terra si illumina la corsia fino al nemico. "CARRELLO IN USCITA!": dal buio schizza fuori un
-- carrello da miniera stracarico di sassi che travolge chi e' sulla corsia; in fondo inciampa, si
-- ribalta e rovescia tutto il carico sul cerchio segnato: "FRANA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(120, 110, 100)
	local DARK = Color3.fromRGB(15, 12, 10)
	local LAMP = Color3.fromRGB(255, 220, 120)
	local CART = Color3.fromRGB(110, 80, 50)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local stone = item.colors[1] or ROCK
		local c = G.fxColor(item.fx, LAMP)
		local E = S.ground(G.pos(u))
		local e = G.nearestEnemy(u.team, E, 50)
		local side = Vector3.new(-S.dir(u, ps.aim).Z, 0, S.dir(u, ps.aim).X)
		local M = S.ground(E + side * 4)
		local d = e and G.flatDir(M, G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = e and math.clamp((G.pos(e) - M).Magnitude - 1, 8, 22) or 16
		local face = S.face(M, d)
		local mouth = {
			{ S.part({ size = Vector3.new(1.6, 6, 2.5), color = stone, mat = "Slate", life = 3.4 }), CFrame.new(-3, 3, 0) },
			{ S.part({ size = Vector3.new(1.6, 6, 2.5), color = stone, mat = "Slate", life = 3.4 }), CFrame.new(3, 3, 0) },
			{ S.part({ size = Vector3.new(7.6, 1.6, 2.5), color = stone, mat = "Slate", life = 3.4 }), CFrame.new(0, 6.6, 0) },
			{ S.part({ size = Vector3.new(4.4, 5.8, 0.3), color = DARK, life = 3.4 }), CFrame.new(0, 2.9, 1) },
		}
		local lamp = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, transp = 1, life = 3.4 })
		local function put(y)
			for i = 1, #mouth do
				if mouth[i][1].Parent then
					mouth[i][1].CFrame = face * CFrame.new(0, y, 0) * mouth[i][2]
				end
			end
			if lamp.Parent then
				lamp.CFrame = face * CFrame.new(0, y + 2, 0.6)
			end
		end
		put(-8)
		S.fx("uproot", { pos = M, r = 4 })
		S.anim(0.35, function(a)
			put(-8 * (1 - S.ease.out(a)))
		end)
		local F = S.ground(M + d * (L + 3))
		S.seq({
			{ 0.4, function()
				lamp.Transparency = 0
				S.say(M + UP * 8, "TRRR... TRRR...", c, 0.8)
				local lane = S.part({ size = Vector3.new(3.4, 0.1, L), color = c, neon = true, transp = 0.55, life = 0.85,
					cf = S.face(M + d * (L / 2) + UP * 0.08, d), shadow = false })
				S.fade(lane, 0.8)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.warn(F, 4.5, 1.0, stone)
				S.show("label", M + UP * 9, { tx = "CARRELLO IN USCITA!", c = c, size = 1.1 })
				local body = S.part({ size = Vector3.new(3, 2, 3.6), color = item.colors[2] or CART, mat = "Wood", life = 1.6 })
				local load = {}
				for i = 1, 3 do
					load[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = stone, mat = "Slate", life = 1.6 })
				end
				local seen, last = {}, M
				S.anim(0.6, function(a)
					local p = M + d * (L * a)
					local cf = S.face(p + UP * 1.4, d) * CFrame.Angles(math.sin(a * 40) * 0.05, 0, 0)
					if body.Parent then
						body.CFrame = cf
						for i = 1, 3 do
							load[i].CFrame = cf * CFrame.new(i - 2, 1.3, (i % 2) * 0.6 - 0.3)
						end
					end
					if u.alive then
						S.sweep(u, last, p, 2, 6 * k, { knock = 16, fx = item.fx, bag = bag }, seen)
					end
					last = p
				end, function()
					-- inciampa e ribalta il carico
					local tip = S.face(M + d * L + UP * 1.4, d)
					S.anim(0.25, function(a)
						if body.Parent then
							body.CFrame = tip * CFrame.Angles(-a * 1.6, 0, 0)
						end
					end)
					for i = 1, 3 do
						local to = F + Vector3.new(math.random(-15, 15) / 10, 0.5, math.random(-15, 15) / 10)
						S.fly(load[i], load[i].Position, to, 0.4, 5)
					end
					S.fade(body, 0.5)
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", F + UP * 5, { tx = "FRANA!", c = stone, size = 1.3 })
				S.shake(F, 1)
				S.show("props", F + UP, { c = stone, n = 5, mode = "cube" })
				S.hit(u, F, 4.5, 8 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.anim(0.5, function(a)
					put(-8 * a * a)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				run(ps, item)
			end, "tunnel")
		end,
	}
end
