-- MARACAS (stella F, sparo): spari i semini come sempre. Ogni sei colpi le maracas fanno "TRRRR!" e i
-- semini si spargono in un tappeto attorno al nemico (il cerchio giallo avvisa). Poi due maracas giganti
-- suonano il ritmo sopra di lui: CIK! CIK! CIAK! e a ogni battuta chi sta sul tappeto viene fatto
-- saltellare a tempo, l'ultima volta piu' in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local YEL = Color3.fromRGB(255, 215, 50)
	local WOOD = Color3.fromRGB(150, 100, 55)

	local function rhythm(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or RED
		local c2 = G.fxColor(item.fx, item.colors[2] or YEL)
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
		local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.4)
		S.say(u.model, "TRRRR!", c1, 0.7)
		S.warn(P, R, 0.9, c2)
		-- il tappeto di semini
		local seeds = {}
		local from = G.pos(u) + UP * 2
		for i = 1, 10 do
			local a = i * 0.63
			local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R * (0.3 + (i % 3) * 0.25)) + UP * 0.2
			seeds[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = c2, life = 2.6 }), at = to }
			S.fly(seeds[i].p, from, to, 0.5, 5)
		end
		-- due maracas giganti sopra di lui (palla + manico)
		local mar = {}
		for i = 1, 2 do
			mar[i] = {
				S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = c1, life = 2.6 }),
				S.part({ size = Vector3.new(0.5, 2.2, 0.5), color = WOOD, mat = "Wood", life = 2.6 }),
			}
		end
		local shake = 0
		S.loop(function(dt, t)
			if not mar[1][1].Parent or t > 2.5 then
				return false
			end
			for i = 1, 2 do
				local sgn = i == 1 and -1 or 1
				local tilt = sgn * (0.5 + shake * math.sin(t * 40) * 0.4)
				local cf = CFrame.new(P + UP * 9 + Vector3.new(sgn * 2.5, 0, 0)) * CFrame.Angles(0, 0, tilt)
				mar[i][1].CFrame = cf
				mar[i][2].CFrame = cf * CFrame.new(0, 2, 0)
			end
			return true
		end, 2.6)
		local beats = { { 0.9, "CIK!", 3, 18 }, { 1.3, "CIK!", 3, 18 }, { 1.7, "CIAK!", 5, 45 } }
		for b = 1, 3 do
			local bt = beats[b]
			G.after(bt[1], function()
				if not u.alive then
					return
				end
				shake = 1
				G.after(0.15, function()
					shake = 0
				end, "maracas")
				S.show("label", P + UP * 6, { tx = bt[2], c = (b == 3) and c1 or c2 })
				S.show("ring", P, { c = c2, r = R })
				if b == 1 then
					S.warn(P, R, 0.85, c2) -- il tappeto resta acceso per le battute dopo
				end
				for i = 1, #seeds do
					local s = seeds[i]
					if s.p.Parent then
						S.fly(s.p, s.at, s.at, 0.3, bt[4] / 15)
					end
				end
				S.hit(u, P, R, bt[3] * k, { knock = 4, up = bt[4], fx = item.fx, bag = w })
			end, "ritmo")
		end
	end

	return {
		onUse = function(ps, item, w)
			if not w or (w.n or 0) % 6 ~= 0 then
				return
			end
			rhythm(ps, item, w)
		end,
	}
end
