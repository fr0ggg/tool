-- LATTE E BISCOTTI (stella S, buff): la merenda che cura te e gli amici vicini resta. In piu' accanto a te
-- compare il bicchiere di latte, "CIN CIN!", e sotto il nemico sale dal prato un BISCOTTONE con le gocce di
-- cioccolato (il biscotto e' l'avviso). Le gocce tremano e saltano via come popcorn, "POP! POP! POP!", poi
-- il biscotto si crepa nel mezzo, "CRAC...", e si spezza di colpo all'insu' come quando lo rompi con due
-- mani: "CRUNCH!", e lui vola in alto. Il bicchiere intanto si svuota da solo: "GLU GLU... AAAH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COOKIE = Color3.fromRGB(215, 165, 95)
	local CHOC = Color3.fromRGB(80, 45, 25)
	local MILK = Color3.fromRGB(250, 250, 245)
	local GLASS = Color3.fromRGB(200, 230, 255)
	-- mezzo biscotto fatto a strisce: larghezza e distanza dalla piega
	local ROWS = { { 6.2, 0.55 }, { 5.2, 1.6 }, { 3.4, 2.55 } }
	local CHIPS = { { 1.2, 1 }, { -1.6, 1.8 }, { 1.8, -1.4 }, { -0.8, -2 } }

	local function go(ps, item)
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
		local cC = item.colors[2] or COOKIE
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local halves = { {}, {} }
		for h = 1, 2 do
			for r = 1, #ROWS do
				halves[h][r] = S.part({ size = Vector3.new(ROWS[r][1], 0.7, 1.05), color = cC, mat = "Sand", life = L })
			end
		end
		local chips = {}
		for i = 1, #CHIPS do
			chips[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.6, 0.8), color = CHOC, life = L })
		end
		local G0 = U + side * 3 + d * 1
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.8, 1.8), color = GLASS, transp = 0.6, cf = CFrame.new(G0 + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local milk = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.6, 1.6), color = MILK, life = L })
		-- rise = biscotto fuori da terra, fold = piega all'insu' (radianti), shake = tremolio, lvl = latte nel bicchiere
		local st = { rise = 0, fold = 0, shake = 0, lvl = 1, chips = true }
		local F = S.face(P, d)
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			local y = -0.9 + 1.25 * st.rise
			local jit = math.sin(t * 50) * 0.08 * st.shake
			for h = 1, 2 do
				local s = (h == 1) and 1 or -1
				local hinge = F * CFrame.new(jit, y, 0) * CFrame.Angles(s * st.fold, 0, 0)
				for r = 1, #ROWS do
					halves[h][r].CFrame = hinge * CFrame.new(0, 0, -s * ROWS[r][2])
				end
			end
			if st.chips then
				for i = 1, #CHIPS do
					local ch = CHIPS[i]
					local hop = math.max(0, math.sin(t * 22 + i * 2)) * 0.4 * st.shake
					chips[i].CFrame = F * CFrame.new(ch[1] + jit, y + 0.45 + hop, ch[2])
				end
			end
			local lv = math.max(0.05, st.lvl)
			milk.Size = Vector3.new(2.6 * lv, 1.6, 1.6)
			milk.CFrame = CFrame.new(G0 + UP * (0.2 + 1.3 * lv)) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(glass, "CIN CIN!", GLASS, 0.6)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, 4, 0.85, c)
		S.seq({
			{ 0.4, function()
				st.shake = 1
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				st.chips = false
				st.shake = 0
				for i = 1, #CHIPS do
					local p0 = chips[i].Position
					local to = S.ground(P + Vector3.new(math.random() * 10 - 5, 0, math.random() * 10 - 5))
					S.fly(chips[i], p0, to, 0.6, 5, function()
						S.remove(chips[i], 0)
					end)
				end
				S.show("label", P + UP * 5, { tx = "POP! POP! POP!", c = CHOC, size = 1 })
				S.hit(u, P, 4, 4 * k, { knock = 6, up = 6, fx = item.fx, bag = bag })
			end },
			{ 1.1, function()
				st.shake = 0.6
				S.say(P + UP * 5, "CRAC...", cC, 0.6)
				S.warn(P, 4.5, 0.8, cC)
				S.anim(0.7, function(a)
					st.fold = 0.12 * a
				end)
			end },
			{ 1.9, function()
				st.shake = 0
				S.anim(0.15, function(a)
					st.fold = 0.12 + 0.9 * S.ease.out(a)
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRUNCH!", c = cC, size = 1.4 })
				S.fx("poof", { c = cC, pos = P + UP, r = 4 })
				S.hit(u, P, 4.5, 9 * k, { knock = 10, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.say(glass, "GLU GLU... AAAH!", MILK, 0.8)
				S.anim(0.6, function(a)
					st.lvl = 1 - a
				end)
				S.anim(0.5, function(a)
					st.rise = 1 - a
					st.fold = 1.02 * (1 - a)
				end)
			end },
			{ 2.9, function()
				S.fade(glass, 0.25)
				S.fade(milk, 0.25)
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
				go(ps, item)
			end, "latte e biscotti")
		end,
	}
end
