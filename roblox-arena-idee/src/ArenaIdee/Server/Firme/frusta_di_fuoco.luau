-- FRUSTA DI FUOCO (stella G, melee): gli schiocchi infuocati restano. Al primo colpo e poi ogni quattro
-- la frusta vola dal nemico e diventa una CORDA DA SALTARE di fuoco: un capo lo tiene la frusta, l'altro
-- un folletto di fiamma che grida "SALTA!". A terra si accende la riga dove passa la corda, che gira due
-- volte rasoterra ("FRUSH!"): chi non salta si scotta. Alla fine "SCHIOCCO!" e la corda si spegne.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local DEEP = Color3.fromRGB(230, 50, 20)
	local N = 10

	local function jumprope(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local half, H = 6, 4.3
		local E1 = P - side * half + UP * H
		local E2 = P + side * half + UP * H
		-- i due capi: il manico della frusta e il folletto di fiamma
		local handle = S.part({ size = Vector3.new(0.5, 2.2, 0.5), cf = CFrame.new(E1 - UP * 0.6), color = Color3.fromRGB(90, 50, 30), mat = "Wood", life = 2.6 })
		local imp = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), cf = CFrame.new(E2 + UP * 0.3), color = c, neon = true, life = 2.6 })
		local eyes = S.part({ size = Vector3.new(0.9, 0.3, 0.2), cf = CFrame.lookAt(E2 + UP * 0.5 - d * 0.9, E2 - d * 5), color = Color3.fromRGB(30, 10, 0), life = 2.6 })
		local rope = {}
		for i = 1, N do
			rope[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = (i % 2 == 0) and c or DEEP, neon = true, life = 2.6 })
		end
		-- la riga a terra dove passa la corda (avviso fisso per tutti e due i giri)
		local strip = S.part({ size = Vector3.new(1.6, 0.1, half * 2), cf = S.face(P + UP * 0.07, side), color = c, neon = true, transp = 0.5, life = 2 })
		S.warn(P, 2, 0.7, c)
		S.say(imp, "SALTA!", Color3.new(1, 1, 1), 0.9)
		-- la corda gira: ferma in alto, poi passa rasoterra a 0,75 s e a 1,55 s
		local omega = 2 * math.pi / 0.8
		local theta = 0
		S.loop(function(dt, t)
			if not rope[1].Parent or t > 2.1 then
				return false
			end
			theta = (t < 0.35) and 0 or (math.pi + omega * (t - 0.75))
			local swing = UP * math.cos(theta) + d * math.sin(theta)
			for i = 1, N do
				local s = (i - 0.5) / N
				local p = E1:Lerp(E2, s) + swing * (H - 0.4) * math.sin(math.pi * s)
				rope[i].CFrame = CFrame.new(p)
			end
			return true
		end, 2.3)
		for n = 1, 2 do
			S.seq({ { 0.75 + (n - 1) * 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FRUSH!", c = c, size = 1 })
				S.fx("line", { c = c, from = P - side * half + UP * 0.5, to = P + side * half + UP * 0.5, w = 0.5 })
				local seen = {}
				S.sweep(u, P - side * half + UP * 1.5, P + side * half + UP * 1.5, 1.6, 7 * k, { knock = 12, up = 10, burn = 1.5, fx = item.fx, bag = w }, seen)
			end } })
		end
		S.seq({ { 1.95, function()
			S.show("label", E2 + UP * 2, { tx = "SCHIOCCO!", c = c, size = 1.1 })
			S.fx("poof", { pos = E2, r = 2, c = c })
			for i = 1, N do
				S.fade(rope[i], 0.3)
			end
			S.remove(imp)
			S.remove(eyes)
			S.fade(handle, 0.3)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			jumprope(ps, item, w)
		end,
	}
end
