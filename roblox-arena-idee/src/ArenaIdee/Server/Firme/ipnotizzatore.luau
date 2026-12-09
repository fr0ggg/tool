-- IPNOTIZZATORE (stella J, beam): il raggio del pendolo resta. In piu' davanti al nemico si apre una grande
-- SPIRALE viola che gira, con il cerchio d'avviso sotto di lui: "GUARDA LA SPIRALE...", e il conto
-- 3... 2... 1... Se non scappa, al tuo "SNAP!" crede di essere una GALLINA: gli spuntano le ali e la
-- cresta, "COCCODE'!", fa tre saltelli sbattendo le ali tra le piume e alla fine depone un uovo gigante,
-- "COT!", che dopo un attimo fa "CRAC!" e scoppia sotto di lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(170, 110, 230)
	local DEEP = Color3.fromRGB(70, 30, 120)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local COMB = Color3.fromRGB(230, 40, 40)

	local function trance(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		-- la spirale: disco scuro + quattro bracci che girano
		local C = P - d * 3.5 + UP * 4
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5, 5), color = DEEP, life = 1.6 })
		local arms = {}
		for i = 1, 4 do
			arms[i] = S.part({ size = Vector3.new(0.35, 2.3, 0.1), color = (i % 2 == 0) and c1 or WHITE, neon = true, life = 1.6 })
		end
		local face = S.face(C, d)
		disc.CFrame = face * CFrame.Angles(0, math.pi / 2, 0)
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			for i = 1, 4 do
				local a = t * 6 + i * math.pi / 2
				arms[i].CFrame = face * CFrame.new(0, 0, -0.15) * CFrame.Angles(0, 0, a) * CFrame.new(0, 1.15, 0) * CFrame.Angles(0, 0, 0.6)
			end
			return true
		end, 1.6)
		S.say(C + UP * 3.5, "GUARDA LA SPIRALE...", c1, 1.0)
		S.show("count", C + UP * 2, { n = 3, tx = "SNAP!", c = c1 })
		S.warn(P, 4, 1.2, c)
		local chick, wings, comb
		S.seq({
			{ 1.2, function()
				S.fx("poof", { c = c1, pos = C, r = 3 })
				S.remove(disc)
				for i = 1, 4 do
					S.remove(arms[i])
				end
				if not u.alive then
					return
				end
				S.show("label", G.pos(u) + UP * 5, { tx = "SNAP!", c = WHITE, size = 1 })
				local _, list = S.hit(u, P, 4, 5 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 2.2, 1, u)
				end
				chick = list[1] and list[1].u
				if not chick then
					return
				end
				wings = {
					S.part({ size = Vector3.new(0.3, 1.4, 2), color = WHITE, mat = "Fabric", life = 2 }),
					S.part({ size = Vector3.new(0.3, 1.4, 2), color = WHITE, mat = "Fabric", life = 2 }),
				}
				comb = S.part({ size = Vector3.new(0.3, 0.8, 1.2), color = COMB, life = 2 })
				S.loop(function(dt, t)
					if not (comb.Parent and chick.alive) then
						S.remove(comb)
						S.remove(wings[1])
						S.remove(wings[2])
						return false
					end
					local cp = CFrame.new(G.pos(chick)) * CFrame.Angles(0, math.atan2(-d.X, -d.Z), 0)
					local flap = math.sin(t * 25) * 0.7
					wings[1].CFrame = cp * CFrame.new(-1.3, 0.3, 0) * CFrame.Angles(0, 0, -flap)
					wings[2].CFrame = cp * CFrame.new(1.3, 0.3, 0) * CFrame.Angles(0, 0, flap)
					comb.CFrame = cp * CFrame.new(0, 2.6, 0)
					return true
				end, 2)
				S.say(chick.model or comb, "COCCODE'!", COMB, 0.9)
			end },
		})
		-- tre saltelli da gallina
		for n = 1, 3 do
			S.seq({
				{ 1.25 + n * 0.35, function()
					if chick and chick.alive and u.alive then
						S.hitOne(u, chick, 0, { knock = 0, up = 12, bag = w })
						S.show("glyphs", G.pos(chick), { tx = "~", c = WHITE, n = 4 })
					end
				end },
			})
		end
		-- l'uovo
		local E
		S.seq({
			{ 2.35, function()
				if not u.alive then
					return
				end
				E = S.ground(chick and chick.alive and G.pos(chick) or P)
				local egg = S.part({ shape = "Ball", size = Vector3.new(1.6, 2.1, 1.6), color = WHITE, life = 1, cf = CFrame.new(E + UP * 1) })
				S.show("label", E + UP * 3, { tx = "COT!", c = WHITE, size = 0.8 })
				S.warn(E, 3.5, 0.65, COMB)
				S.anim(0.6, function(a)
					if egg.Parent then
						egg.CFrame = CFrame.new(E + UP * 1) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.2 * a)
					end
				end, function()
					S.remove(egg)
				end)
			end },
			{ 3.0, function()
				if not (E and u.alive) then
					return
				end
				S.show("label", E + UP * 4, { tx = "CRAC!", c = Color3.fromRGB(255, 220, 80), size = 1.2 })
				S.fx("poof", { c = Color3.fromRGB(255, 220, 80), pos = E + UP, r = 3.5 })
				S.hit(u, E, 3.5, 6 * k, { knock = 30, up = 10, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() - (w.ipnoT or -10) < 5 then
				return
			end
			w.ipnoT = G.now()
			trance(ps, item, w)
		end,
	}
end
