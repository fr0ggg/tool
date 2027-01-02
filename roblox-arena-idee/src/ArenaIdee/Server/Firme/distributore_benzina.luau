-- DISTRIBUTORE DI BENZINA (stella J, bomb): davanti a te spunta una pompa di benzina tutta rossa che si
-- mette a saltellare verso il nemico, "BOING! BOING!", e a ogni salto sbrodola una pozza dalla pistola
-- ("GLU GLU"). Si ferma accanto a lui, sul display legge "PIENO!"... e dall'altra parte della scia
-- scocca una scintilla, "CLIC!": la fiammella corre lungo le pozze fino alla pompa e "KABOOM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 35)
	local YEL = Color3.fromRGB(255, 205, 40)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local OIL = Color3.fromRGB(60, 45, 70)
	local NHOP = 4

	local function pump(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 130, 30))
		local cR = item.colors[1] or RED
		local e = S.enemy(u, 60)
		local tp = e and S.ground(G.pos(e)) or S.front(u, 16, rec.ps.aim)
		local dir = G.flatDir(G.pos(u), tp)
		local A = S.ground(G.pos(u) + dir * 4)
		local B = S.ground(tp - dir * 2.5)
		-- la pompa: corpo, display, cappello, tubo e pistola
		local pieces = {
			{ p = S.part({ size = Vector3.new(2.2, 3.8, 1.6), color = cR, life = 4 }), off = CFrame.new(0, 1.9, 0) },
			{ p = S.part({ size = Vector3.new(1.6, 1, 0.1), color = WHITE, neon = true, life = 4 }), off = CFrame.new(0, 2.9, -0.82) },
			{ p = S.part({ size = Vector3.new(2.5, 0.5, 1.9), color = item.colors[2] or YEL, life = 4 }), off = CFrame.new(0, 4.05, 0) },
			{ p = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.3, 0.3), color = Color3.fromRGB(30, 30, 30), life = 4 }), off = CFrame.new(1.25, 1.6, 0) * CFrame.Angles(0, 0, math.pi / 2) },
			{ p = S.part({ size = Vector3.new(0.4, 0.5, 1.2), color = Color3.fromRGB(120, 120, 130), mat = "Metal", life = 4 }), off = CFrame.new(1.25, 0.5, -0.4) },
		}
		local function put(cf)
			for i = 1, #pieces do
				if pieces[i].p.Parent then
					pieces[i].p.CFrame = cf * pieces[i].off
				end
			end
		end
		local face = S.face(A, dir)
		put(face * CFrame.new(0, -4, 0))
		S.fx("uproot", { pos = A, r = 3 })
		S.anim(0.3, function(a)
			put(face * CFrame.new(0, -4 * (1 - S.ease.back(a)), 0))
		end)
		S.say(pieces[3].p, "SI PARTE!", cR, 0.7)
		S.warn(B, 6, 2.2, c)
		local puddles = {}
		local hopT = 0.32
		for h = 1, NHOP do
			G.after(0.3 + (h - 1) * hopT, function()
				local from = A:Lerp(B, (h - 1) / NHOP)
				local to = A:Lerp(B, h / NHOP)
				S.anim(hopT, function(a)
					local p = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
					put(S.face(p, dir) * CFrame.Angles(math.sin(a * math.pi) * 0.25, 0, 0))
				end, function()
					local pd = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.6, 2.6), cf = CFrame.new(to + UP * 0.07 + dir * 0.6) * CFrame.Angles(0, 0, math.pi / 2), color = OIL, transp = 0.2, life = 3 })
					puddles[#puddles + 1] = pd
					S.show("label", to + UP * 5, { tx = (h % 2 == 1) and "BOING!" or "GLU GLU", c = (h % 2 == 1) and cR or OIL, size = 0.7 })
				end)
			end, "pompa salto")
		end
		-- PIENO! e la scintilla in fondo alla scia
		G.after(1.65, function()
			S.say(pieces[2].p, "PIENO!", WHITE, 0.9)
			S.show("sparkle", A + UP, { c = YEL, n = 8 })
			S.show("label", A + UP * 3, { tx = "CLIC!", c = YEL, size = 0.8 })
		end, "pompa pieno")
		G.after(1.9, function()
			if not (u.alive and S.alive(rec)) then
				return
			end
			local flame = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, life = 1 })
			local seen = {}
			local last = A + UP
			S.anim(0.5, function(a)
				local p = A:Lerp(B, a) + UP
				if flame.Parent then
					flame.CFrame = CFrame.new(p)
				end
				local n = math.floor(a * #puddles + 0.5)
				for i = 1, n do
					if puddles[i] and puddles[i].Parent and puddles[i].Material ~= Enum.Material.Neon then
						puddles[i].Material = Enum.Material.Neon
						puddles[i].Color = c
					end
				end
				S.sweep(u, last, p, 1.6, 4 * k, { knock = 8, burn = 1, fx = item.fx, bag = rec }, seen)
				last = p
			end, function()
				S.remove(flame)
			end)
		end, "pompa miccia")
		G.after(2.45, function()
			if not (u.alive and S.alive(rec)) then
				return
			end
			S.fx("boom", { c = c, pos = B + UP * 2, r = 7 })
			S.show("label", B + UP * 7, { tx = "KABOOM!", c = c, size = 1.6 })
			S.show("smoke", B + UP * 3, { c = Color3.fromRGB(70, 60, 60), n = 10 })
			S.shake(B, 1.4)
			S.hit(u, B, 6, 14 * k, { knock = 45, up = 16, burn = 2, fx = item.fx, bag = rec })
			for i = 1, #pieces do
				local p = pieces[i].p
				if p.Parent then
					local out = B + Vector3.new(math.random(-8, 8), 6 + i, math.random(-8, 8))
					S.fly(p, p.Position, out, 0.6, 3, function()
						S.fade(p, 0.3)
					end, 2)
				end
			end
			for i = 1, #puddles do
				if puddles[i].Parent then
					S.fade(puddles[i], 0.6)
				end
			end
		end, "pompa kaboom")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			S.seq({ { 0.25, function()
				pump(rec)
			end } })
		end,
	}
end
