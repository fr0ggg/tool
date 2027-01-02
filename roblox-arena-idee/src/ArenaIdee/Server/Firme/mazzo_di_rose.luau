-- MAZZO DI ROSE (stella S, melee): le sventolate col mazzo di rose restano. Al primo colpo e poi ogni
-- quattro il PROFUMO delle rose diventa un nastro rosa che si vede: esce ondeggiando dal mazzo, vola fino
-- al nemico e gli fa il giro sotto il naso (il cerchio e' l'avviso). "MMMH... CHE PROFUMO!": lui si stacca
-- da terra e galleggia sognante. Poi davanti a lui spunta un BOCCIOLO gigante che SBOCCIA di scatto,
-- "FLOOOF!": i petali che si aprono lo spingono via in una pioggia di cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROSE = Color3.fromRGB(225, 40, 70)
	local PINK = Color3.fromRGB(255, 150, 190)
	local LEAF = Color3.fromRGB(60, 160, 70)
	local ND = 10
	local NP = 5

	local function scent(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.roseT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or ROSE
		local cL = item.colors[2] or LEAF
		local cP = item.colors[3] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local dots = {}
		for i = 1, ND do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * (1 - i * 0.04), color = cP, neon = true, transp = 0.3, life = L })
		end
		local nose = P + UP * 4.3
		-- len: quanto e' arrivato il nastro (0..1), curl: quanto si arriccia attorno al naso
		local st = { len = 0, curl = 0 }
		S.loop(function(dt, t)
			if not (dots[1].Parent and u.root) then
				return false
			end
			local O = u.root.Position + d * 1.5 + UP * 1
			for i = 1, ND do
				local s = (i / ND) * st.len
				local p = O:Lerp(nose, s) + side * math.sin(t * 6 + i * 0.9) * 0.9 * (1 - s) + UP * math.sin(s * math.pi) * 2.5
				local cu = st.curl * math.max(0, (i - ND + 4) / 4)
				if cu > 0 then
					local ang = t * 7 + i
					p = p:Lerp(nose + (side * math.cos(ang) + d * math.sin(ang)) * 1.3, cu)
				end
				dots[i].CFrame = CFrame.new(p)
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.len = S.ease.out(a)
		end, function()
			S.anim(0.2, function(a)
				st.curl = a
			end)
		end)
		S.warn(P, 3, 0.75, c)
		-- il bocciolo: gambo, foglie, cuore e petali chiusi davanti al nemico
		local B = S.ground(P - d * 2.4)
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.45, 0.45), color = cL, life = L })
		local leaf1 = S.part({ size = Vector3.new(1.4, 0.15, 0.7), color = cL, life = L })
		local leaf2 = S.part({ size = Vector3.new(1.4, 0.15, 0.7), color = cL, life = L })
		local core = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cR, life = L })
		local petals = {}
		for i = 1, NP do
			petals[i] = S.part({ size = Vector3.new(1.3, 2.4, 0.3), color = (i % 2 == 0) and cR or cP, mat = "Fabric", life = L })
		end
		local bs = { y = -5, open = 0 }
		local face = CFrame.lookAt(B, B + d)
		S.loop(function()
			if not core.Parent then
				return false
			end
			local base = face * CFrame.new(0, bs.y, 0)
			stem.CFrame = base * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			leaf1.CFrame = base * CFrame.new(0.8, 1.5, 0) * CFrame.Angles(0, 0, 0.5)
			leaf2.CFrame = base * CFrame.new(-0.8, 2.2, 0) * CFrame.Angles(0, 0, -0.5)
			local head = base * CFrame.new(0, 4.4, 0) * CFrame.Angles(-math.pi / 2 * bs.open * 0.9, 0, 0)
			core.CFrame = head
			for i = 1, NP do
				local ang = i * 2 * math.pi / NP
				petals[i].CFrame = head * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -0.55) * CFrame.Angles(-0.25 - 1.2 * bs.open, 0, 0) * CFrame.new(0, 1, 0)
			end
			return true
		end, L)
		S.seq({
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.say(nose + UP * 2, "MMMH... CHE PROFUMO!", cP, 0.8)
				local n, list = S.hit(u, P, 3, 3 * k, { knock = 0, up = 7, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "lift", 0.8)
				end
				S.show("sparkle", nose, { c = cP, n = 8 })
			end },
			{ 0.95, function()
				S.anim(0.3, function(a)
					bs.y = -5 * (1 - S.ease.back(a))
				end)
				S.warn(P, 3.6, 0.7, c)
			end },
			{ 1.65, function()
				S.anim(0.15, function(a)
					bs.open = S.ease.back(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FLOOOF!", c = cR, size = 1.3 })
				S.show("confetti", B + UP * 4, { c = cR, c2 = cP, n = 10 })
				local n, list = S.hit(u, B, 4.8, 9 * k, { knock = 28, up = 8, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "charm", 1.2)
				end
				for i = 1, ND do
					S.fade(dots[i], 0.25)
				end
			end },
			{ 2.3, function()
				for _, p in ipairs({ stem, leaf1, leaf2, core, petals[1], petals[2], petals[3], petals[4], petals[5] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.roseT or 0) then
				return
			end
			G.after(0.1, function()
				scent(ps, item, w)
			end, "mazzo_di_rose")
		end,
	}
end
