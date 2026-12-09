-- INSALATA (stella R, buff): la vita ti torna un pochino alla volta, come sempre. In piu' sotto il nemico si
-- stende un letto di lattuga (il cerchio verde e' l'avviso) e ai suoi lati scendono due POSATE DA INSALATA
-- di legno giganti: "MESCOLA!". Lo girano come una foglia, "SU!" e "OPLA'!", lanciandolo in aria due volte
-- tra foglie e pomodorini. Alla fine le posate si chiudono di colpo su di lui: "CONDITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(175, 125, 70)
	local LEAF = Color3.fromRGB(120, 200, 80)
	local TOMATO = Color3.fromRGB(230, 60, 50)

	local function toss(ps, item)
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
		local cL = item.colors[1] or LEAF
		local cT = item.colors[2] or TOMATO
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local bed = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8, 8), color = cL, life = L, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local tools = {}
		for s = 1, 2 do
			tools[s] = {
				h = S.part({ size = Vector3.new(0.5, 6, 0.5), color = WOOD, mat = "Wood", life = L }),
				p = S.part({ size = Vector3.new(2.4, 2.6, 0.35), color = WOOD, mat = "Wood", life = L }),
			}
		end
		-- dip: 0 = in alto, 1 = sotto il nemico; gap: distanza dal centro
		local st = { y = 14, dip = 0, gap = 3.2 }
		S.loop(function(dt, t)
			if not bed.Parent then
				return false
			end
			for s = 1, 2 do
				local sg = (s == 1) and 1 or -1
				local base = P + side * sg * st.gap + UP * (st.y + 1.8 - st.dip * 2)
				local f = CFrame.lookAt(base, base - side * sg) * CFrame.Angles(-0.5 + st.dip * 0.9, 0, 0)
				tools[s].p.CFrame = f
				tools[s].h.CFrame = f * CFrame.new(0, 4.2, 0)
			end
			return u.alive
		end, L)
		S.say(P + UP * 6, "MESCOLA!", cL, 0.7)
		S.warn(P, 4, 0.7, c)
		S.anim(0.5, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end)
		local function scoop(t0, word, dmg, opts)
			S.seq({
				{ t0 - 0.25, function()
					S.anim(0.25, function(a)
						st.dip = a
						st.gap = 3.2 - 1.2 * a
					end)
				end },
				{ t0, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = word, c = cL, size = 1.1 })
					S.show("props", P + UP, { c = cL, n = 6, mode = "wedge" })
					S.show("props", P + UP, { c = cT, n = 3, mode = "ball" })
					S.hit(u, P, 4, dmg, opts)
					S.anim(0.3, function(a)
						st.dip = 1 - a
						st.gap = 2 + 1.2 * a
						st.y = 2.5 * math.sin(a * math.pi)
					end)
				end },
			})
		end
		scoop(0.75, "SU!", 4 * k, { knock = 2, up = 16, fx = item.fx, bag = bag })
		S.seq({
			{ 0.9, function()
				S.warn(P, 4, 0.6, c)
			end },
			{ 1.75, function()
				S.warn(P, 3, 0.7, cT)
				S.say(P + UP * 6, "E ORA... L'OLIO!", Color3.fromRGB(230, 200, 70), 0.6)
			end },
		})
		scoop(1.55, "OPLA'!", 4 * k, { knock = 2, up = 20, fx = item.fx, bag = bag })
		S.seq({
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.gap = 3.2 - 2.4 * a
				end)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CONDITA!", c = cT, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cL, c2 = cT, n = 12 })
				S.hit(u, P, 3, 7 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				S.fade(bed, 0.4)
				for s = 1, 2 do
					S.fade(tools[s].h, 0.4)
					S.fade(tools[s].p, 0.4)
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
				toss(ps, item)
			end, "insalata")
		end,
	}
end
