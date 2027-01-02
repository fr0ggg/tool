-- TROUSSE (stella S, transform): il trucco da diva ti trasforma in una superstar che vola, come sempre. In piu'
-- accanto al nemico si apre a mezz'aria la PALETTE dei colori con il suo pennellone: "QUALE COLORE...?". Il
-- pennello pesca nel rosa, poi nell'oro, poi nel lilla, e ogni volta tampona per terra sotto di lui un cerchio
-- di cipria colorata (e' l'avviso): "PUF!" rosa che spinge, "PUF!" oro che stordisce, "PUF!" lilla che rallenta.
-- Per finire il pennello gli disegna attorno una grande STELLA dorata che salta su dal pavimento: "DIVA!", e lui
-- vola in alto tutto incantato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CASE = Color3.fromRGB(245, 150, 190)
	local GOLD = Color3.fromRGB(240, 200, 90)
	local PANS = { Color3.fromRGB(255, 120, 170), Color3.fromRGB(240, 200, 90), Color3.fromRGB(180, 140, 240) }
	local WOOD = Color3.fromRGB(60, 40, 45)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CASE
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = CFrame.lookAt(P - d * 3 + side * 4 + UP * 3, P + side * 4 + UP * 3)
		local L = 3.4
		local base = S.part({ size = Vector3.new(3.8, 0.5, 2.6), color = cC, life = L, cf = B })
		local lid = S.part({ size = Vector3.new(3.8, 0.3, 2.6), color = cC, mat = "Glass", life = L })
		local pans = {}
		for i = 1, 3 do
			pans[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = PANS[i], life = L, cf = B * CFrame.new((i - 2) * 1.1, 0.3, 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.3, 0.3), color = WOOD, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.fromRGB(250, 235, 225), mat = "Fabric", life = L })
		-- open = coperchio, bp = punta del pennello, tipC = colore pescato
		local st = { open = 0, bp = (B * CFrame.new(0, 2.5, 0)).Position }
		S.loop(function(dt, t)
			if not base.Parent then
				return false
			end
			lid.CFrame = B * CFrame.new(0, 0.25, 1.3) * CFrame.Angles(st.open * 1.9, 0, 0) * CFrame.new(0, 0.15, -1.3)
			local bp = st.bp + UP * math.sin(t * 6) * 0.15
			tip.CFrame = CFrame.new(bp)
			stick.CFrame = CFrame.lookAt(bp + UP * 1.9, bp) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		S.say(base, "QUALE COLORE...?", cC, 0.8)
		local effects = { { knock = 14 }, { knock = 4, stun = 0.4 }, { knock = 4, slow = 1.5 } }
		for i = 1, 3 do
			local t0 = 0.95 + (i - 1) * 0.55
			G.after(t0 - 0.6, function()
				if not u.alive then
					return
				end
				S.warn(P, 3, 0.6, PANS[i])
				local from = st.bp
				local pan = pans[i].Position + UP * 0.5
				S.anim(0.25, function(a)
					st.bp = from:Lerp(pan, a)
				end, function()
					tip.Color = PANS[i]
					S.anim(0.3, function(a)
						st.bp = pan:Lerp(P + UP * 0.8, a) + UP * math.sin(a * math.pi) * 3
					end)
				end)
			end, "trousse pesca")
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "PUF!", c = PANS[i], size = 0.9 })
				S.show("smoke", P + UP, { c = PANS[i], c2 = Color3.new(1, 1, 1), n = 8, r = 3 })
				local o = effects[i]
				S.hit(u, P, 3, 3 * k, { knock = o.knock, stun = o.stun, slow = o.slow, fx = item.fx, bag = bag })
			end, "trousse tampona")
		end
		local star = {}
		S.seq({
			{ 2.15, function()
				if not u.alive then
					return
				end
				tip.Color = cG
				S.warn(P, 5.5, 0.75, c)
				S.say(P + UP * 6, "UN TOCCO DI STELLA...", cG, 0.6)
				for j = 1, 5 do
					local a1 = j * math.pi * 2 / 5
					local a2 = (j + 2) * math.pi * 2 / 5
					local v1 = P + (side * math.cos(a1) + d * math.sin(a1)) * 5 + UP * 0.15
					local v2 = P + (side * math.cos(a2) + d * math.sin(a2)) * 5 + UP * 0.15
					G.after(j * 0.1, function()
						if u.alive then
							st.bp = v1 + UP * 0.7
							star[j] = S.part({ size = Vector3.new(0.45, 0.2, (v2 - v1).Magnitude), color = cG, neon = true, life = 1.2, cf = CFrame.lookAt((v1 + v2) / 2, v2) })
						end
					end, "trousse stella")
				end
			end },
			{ 2.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "DIVA!", c = cG, size = 1.4 })
				S.show("sparkle", P + UP * 2, { c = cG, c2 = cC, n = 18, r = 5 })
				for j = 1, 5 do
					if star[j] and star[j].Parent then
						local cf0 = star[j].CFrame
						S.anim(0.3, function(a)
							if star[j].Parent then
								star[j].CFrame = cf0 + UP * 4 * S.ease.out(a)
							end
						end)
					end
				end
				local _, list = S.hit(u, P, 5.5, 6 * k, { knock = 10, up = 24, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "charm", 1.2, 1, u)
				end
			end },
			{ 3.1, function()
				S.fade(base, 0.25)
				S.fade(lid, 0.25)
				S.fade(stick, 0.25)
				S.fade(tip, 0.25)
				for i = 1, 3 do
					S.fade(pans[i], 0.25)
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
			G.after(0.15, function()
				go(ps, item)
			end, "trousse")
		end,
	}
end
