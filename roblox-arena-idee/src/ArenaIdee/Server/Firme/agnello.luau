-- AGNELLO (stella H, aura): la tenerezza che fa passare a tutti la voglia di attaccarti resta. In piu'
-- un agnellino salta giu' accanto a te ("BEEE!") e fa il GIROTONDO attorno al nemico: a ogni saltello
-- spunta una margherita, finche' non lo chiude in un cerchio di fiori (cerchio rosa = avviso). "PRATO
-- D'AMORE!": i fiori sbocciano, lui resta incantato a guardarli, e l'agnellino gli salta in braccio: "SMACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local WHITE = Color3.fromRGB(255, 255, 250)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local N = 5

	local function dance(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local R = 4.5
		local lamb = S.model(item, { height = 2.2 })
		S.remove(lamb, 3.8)
		local here = S.ground(G.pos(u) + Vector3.new(-d.Z, 0, d.X) * 2.5)
		S.place(lamb, S.face(here, d))
		S.say(lamb, "BEEE!", WHITE, 0.7)
		local spots, flowers = {}, {}
		for i = 1, N do
			local ang = math.pi + (i - 1) / N * math.pi * 2
			spots[i] = S.ground(P + CFrame.Angles(0, ang, 0):VectorToWorldSpace(d) * R)
		end
		local cur = here
		for i = 1, N do
			G.after(0.1 + (i - 1) * 0.25, function()
				if not (lamb.Parent and u.alive) then
					return
				end
				local to = spots[i]
				S.fly(lamb, cur, to, 0.24, 2.2, function()
					if not lamb.Parent then
						return
					end
					S.place(lamb, S.face(to, G.flatDir(to, P)))
					local petals = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.3, 1.3), color = item.colors[2] or WHITE, life = 3.3,
						cf = CFrame.new(to + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2) })
					local heart = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = GOLD, life = 3.3, cf = CFrame.new(to + UP * 0.7) })
					flowers[#flowers + 1] = { petals, heart, to }
					S.show("sparkle", to + UP, { c = WHITE, n = 3 })
				end)
				cur = to
			end, "agnello saltello")
		end
		G.after(1.0, function()
			if u.alive then
				S.warn(P, R, 0.8, c)
				S.show("ring", P + UP * 0.3, { c = c, r = R, dur = 0.8 })
			end
		end, "agnello avviso")
		G.after(1.8, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "PRATO D'AMORE!", c = c, size = 1.2 })
			S.show("glyphs", P + UP * 3, { tx = "♥", c = c, n = 8, mode = "swirl", r = 3 })
			for i = 1, #flowers do
				local f = flowers[i]
				S.anim(0.3, function(a)
					if f[1].Parent then
						f[1].Size = Vector3.new(0.15, 1.3 + 1.4 * a, 1.3 + 1.4 * a)
						f[1].CFrame = CFrame.new(f[3] + UP * (0.6 + a)) * CFrame.Angles(0, 0, math.pi / 2)
						f[2].CFrame = CFrame.new(f[3] + UP * (0.7 + a))
					end
				end)
			end
			local _, list = S.hit(u, P, R, 4 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "charm", 1.4, 1, u)
			end
			S.warn(P, 2.5, 0.55, WHITE)
		end, "agnello fiori")
		G.after(2.35, function()
			if not (u.alive and lamb.Parent) then
				return
			end
			S.fly(lamb, cur, P, 0.25, 3, function()
				S.show("label", P + UP * 5, { tx = "SMACK!", c = PINK, size = 1.2 })
				S.show("confetti", P + UP * 2, { c = PINK, c2 = WHITE, n = 12 })
				S.hit(u, P, 2.5, 4 * k, { knock = 25, up = 12, fx = item.fx, bag = bag })
				S.fade(lamb, 0.6)
				for i = 1, #flowers do
					S.fade(flowers[i][1], 0.5)
					S.fade(flowers[i][2], 0.5)
				end
			end)
		end, "agnello bacio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			dance(ps, item)
		end,
	}
end
