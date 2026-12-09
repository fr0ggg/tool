-- TENDINA (stella S, buff): ti nascondi dietro la tenda e nessuno ti vede, come sempre. In piu' accanto al
-- nemico scende dall'alto un bastone con una TENDINA chiusa, e sotto spuntano due pantofole che si muovono:
-- "SSST... NON SONO QUI!". E' il nascondiglio piu' vecchio del mondo... ma e' un'esca! "SCIAAAC!": la tenda
-- si spalanca di colpo correndo sul bastone e lo spazza via (il cerchio e' l'avviso). Dietro non c'e'
-- nessuno, solo le pantofole: "BU!". "SCIAC!", si richiude di ritorno e le pantofole scappano da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(150, 40, 60)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local SLIP = Color3.fromRGB(255, 160, 190)
	local HALF = 6.5

	local function esca(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CLOTH
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local rod = S.part({ shape = "Cylinder", size = Vector3.new(HALF * 2, 0.3, 0.3), color = cG, mat = "Metal", life = L })
		local knobs = {}
		for i = 1, 2 do
			knobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cG, mat = "Metal", life = L })
		end
		local folds = {}
		for i = 1, 3 do
			local sh = (i == 2) and 0.82 or 1
			folds[i] = S.part({ size = Vector3.new(1.4, 7, 0.25), color = Color3.new(cC.R * sh, cC.G * sh, cC.B * sh), mat = "Fabric", life = L })
		end
		local slips = {}
		for i = 1, 2 do
			slips[i] = S.part({ size = Vector3.new(0.7, 0.45, 1.4), color = SLIP, mat = "Fabric", life = L })
		end
		-- drop: discesa dall'alto; x: centro della tenda sul bastone; wig: passetti; run: pantofole in fuga
		local st = { drop = 1, x = 4.5, wig = 0, run = nil }
		local rot = CFrame.lookAt(Vector3.new(), sd)
		S.loop(function(dt, t)
			if not rod.Parent then
				return false
			end
			local top = P + UP * (7.8 + 10 * st.drop)
			rod.CFrame = CFrame.new(top) * rot * CFrame.Angles(0, math.pi / 2, 0)
			knobs[1].CFrame = CFrame.new(top + sd * HALF)
			knobs[2].CFrame = CFrame.new(top - sd * HALF)
			for i = 1, 3 do
				local wave = math.sin(t * 6 + i) * 0.15
				folds[i].CFrame = CFrame.new(top + sd * (st.x + (i - 2) * 1.3) - UP * 3.7 + d * wave) * rot * CFrame.Angles(0, math.pi / 2, 0)
			end
			for i = 1, 2 do
				local s = (i == 1) and -0.45 or 0.45
				local base = st.run or (P + sd * 4.5)
				local lift = math.max(0, math.sin(t * 14 + i * math.pi)) * st.wig
				slips[i].CFrame = CFrame.lookAt(base + sd * s + UP * (0.25 + lift), base + sd * s - d * 3)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.drop = 1 - S.ease.out(a)
		end)
		local function sciac(to, dmg, knock)
			local seen = {}
			local x0 = st.x
			local lastE = x0 - 2 * ((to < x0) and 1 or -1)
			S.anim(0.3, function(a)
				st.x = x0 + (to - x0) * S.ease.inOut(a)
				local edge = st.x + 2 * ((to < x0) and -1 or 1)
				S.sweep(u, P + sd * lastE + UP, P + sd * edge + UP, 1.8, dmg * k, { knock = knock, fx = item.fx, bag = bag }, seen)
				lastE = edge
			end)
		end
		S.seq({
			{ 0.4, function()
				st.wig = 0.4
				S.say(folds[2], "SSST... NON SONO QUI!", cC, 0.8)
			end },
			{ 0.9, function()
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SCIAAAC!", c = cC, size = 1.1 })
				sciac(-4, 5, 18)
			end },
			{ 1.95, function()
				st.wig = 1
				S.show("label", P + sd * 4.5 + UP * 3, { tx = "BU!", c = SLIP, size = 0.9 })
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SCIAC!", c = cC, size = 1 })
				sciac(4.5, 7, 22)
			end },
			{ 2.95, function()
				st.wig = 0.6
				local from = P + sd * 4.5
				local to = u.alive and G.pos(u) or from
				S.anim(0.6, function(a)
					st.run = S.ground(from:Lerp(to, a))
				end)
				S.say(from + UP * 2, "NON C'ERO!", SLIP, 0.6)
			end },
			{ 3.35, function()
				for _, p in ipairs({ rod, knobs[1], knobs[2], folds[1], folds[2], folds[3], slips[1], slips[2] }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				esca(ps, item)
			end, "tendina")
		end,
	}
end
