-- SBADIGLIO (stella J, aura): l'aria assonnata attorno a te resta. In piu' sbadigli cosi' forte
-- ("UAAAAHM...") che lo sbadiglio contagia perfino il pavimento: sotto il nemico si apre una BOCCA
-- gigante con le labbra viola, i dentoni e la lingua, che sbadiglia sempre piu' larga (e' l'avviso) e lo
-- tira verso il centro. Poi si richiude di colpo, "GNAM!", lo tiene un attimo e lo risputa in aria,
-- "PTUI!", mezzo addormentato in una nuvola di "ZZZ".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIP = Color3.fromRGB(160, 90, 200)
	local DARK = Color3.fromRGB(45, 15, 40)
	local TONGUE = Color3.fromRGB(240, 120, 150)
	local TOOTH = Color3.fromRGB(250, 250, 240)
	local N = 6

	local function yawn(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LIP
		local c = G.fxColor(item.fx, cL)
		local e = S.enemy(u, 40)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = d:Cross(UP)
		local R = 4.5
		local L = 2.8
		S.say(u.model, "UAAAAHM...", cL, 1.0)
		S.show("glyphs", G.pos(u) + UP * 3, { tx = "Z", c = cL, n = 5 })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = DARK, life = L })
		local tongue = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = TONGUE, life = L })
		local lips, teeth = {}, {}
		for i = 1, N * 2 do
			lips[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cL, life = L })
		end
		for i = 1, 2 do
			teeth[i] = S.part({ size = Vector3.new(1, 0.9, 0.5), color = TOOTH, life = L })
		end
		local st = { open = 0.1 }
		S.loop(function(dt, t)
			if not hole.Parent then
				return false
			end
			local o = st.open
			local h = math.max(0.2, R * o)
			local base = S.face(P + UP * 0.08, d)
			hole.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			hole.Size = Vector3.new(0.1, R * 2, h * 2)
			tongue.CFrame = base * CFrame.new(0, 0.05, h * 0.35) * CFrame.Angles(0, 0, math.pi / 2)
			tongue.Size = Vector3.new(0.12, R * 0.9, h * 0.8)
			-- labbra: arco di sopra (lontano) e arco di sotto (vicino a te)
			for i = 1, N * 2 do
				local j = (i - 1) % N
				local x = -1 + 2 * j / (N - 1)
				local z = math.sqrt(math.max(0, 1 - x * x)) * h + 0.3
				local s = (i <= N) and -1 or 1
				lips[i].CFrame = base * CFrame.new(x * R, 0.4 + math.sin(t * 3 + i) * 0.05, s * z)
			end
			for i = 1, 2 do
				teeth[i].CFrame = base * CFrame.new((i == 1) and -0.6 or 0.6, 0.45, -h + 0.5)
			end
			return true
		end, L)
		S.warn(P, R, 1.1, c)
		S.anim(1.0, function(a)
			st.open = 0.1 + 0.9 * S.ease.out(a)
		end)
		local caught = {}
		S.seq({
			-- lo sbadiglio tira verso il centro
			{ 0.55, function()
				local list = S.targets(u.team, P, R + 3)
				for i = 1, #list do
					local t = list[i].u
					if t.alive then
						G.knock(t, G.flatDir(G.pos(t), P) * 14)
					end
				end
			end },
			{ 1.1, function()
				S.anim(0.1, function(a)
					st.open = 1 - 0.9 * a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "GNAM!", c = cL, size = 1.2 })
				S.shake(P, 0.3)
				local _, list = S.hit(u, P, R, 8 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
				caught = list
			end },
			{ 1.7, function()
				S.anim(0.15, function(a)
					st.open = 0.1 + 0.5 * a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PTUI!", c = TONGUE, size = 1 })
				for i = 1, #caught do
					local t = caught[i].u
					if t.alive then
						S.hitOne(u, t, 3 * k, { knock = 20, up = 30, bag = bag })
						S.status(t, "sleep", 1.2, 1, u)
						S.show("glyphs", G.pos(t) + UP * 2, { tx = "ZZZ", c = cL, n = 6 })
					end
				end
			end },
			{ 2.2, function()
				S.anim(0.3, function(a)
					st.open = 0.6 * (1 - a) + 0.05
				end)
				S.fade(hole, 0.4)
				S.fade(tongue, 0.4)
				for i = 1, N * 2 do
					S.fade(lips[i], 0.4)
				end
				S.fade(teeth[1], 0.4)
				S.fade(teeth[2], 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			yawn(ps, item)
		end,
	}
end
