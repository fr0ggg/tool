-- TIMO (stella T, aura): thyme come time, attorno a te il tempo dei nemici rallenta, come sempre. In piu'
-- accanto al nemico si disegna una pista con la linea del traguardo a scacchi e arriva una TARTARUGA con un
-- vasetto di timo fiorito sul guscio: "PERMESSO...". Lui e' cosi' al rallentatore che perfino lei lo supera,
-- e passando gli da' una spallata (il cerchio e' l'avviso): "SORPASSO!". Poi sotto i suoi piedi spunta il
-- PODIO, gradino del secondo posto: "ARGENTO!", e scatta su lanciandolo in aria. La tartaruga: "LENTO MA PRIMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local THYME = Color3.fromRGB(70, 110, 60)
	local LILAC = Color3.fromRGB(190, 150, 230)
	local SHELL = Color3.fromRGB(120, 140, 70)
	local POT = Color3.fromRGB(200, 110, 70)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local GOLD = Color3.fromRGB(240, 195, 60)

	local function race(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or THYME
		local cF = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cF)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = d:Cross(UP).Unit
		local A = P - d * 8 + side * 1.6
		local F = P + d * 7 + side * 1.6
		local L = 3.5
		local ok, turtle = pcall(S.prop, "reptile", "tortoise", { SHELL, cT }, 2.4)
		if not ok then
			turtle = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = SHELL, life = L })
		end
		S.remove(turtle, L)
		local pot = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.1, 1.1), color = POT, life = L })
		local herb = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cT, mat = "Grass", life = L })
		local bloom = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cF, neon = true, life = L })
		local checks = {}
		for i = 1, 6 do
			checks[i] = S.part({ size = Vector3.new(1, 0.08, 1), color = (i % 2 == 0) and Color3.new(1, 1, 1) or Color3.new(0.1, 0.1, 0.1), life = L, cf = S.face(S.ground(F + d * 1.2 + side * (i - 3.5)) + UP * 0.05, d) })
		end
		local gold = S.part({ size = Vector3.new(2.6, 0.2, 2.6), color = GOLD, mat = "Metal", life = L })
		local silver = S.part({ size = Vector3.new(3, 0.2, 3), color = SILVER, mat = "Metal", transp = 1, life = L })
		-- pos = dove sta la tartaruga, gh = altezza del gradino d'oro, sh = gradino d'argento
		local st = { pos = A, gh = 0.2, sh = 0.2, Q = P, wig = 0 }
		local th = 1.8
		S.loop(function(dt, t)
			if st.done or not pot.Parent then
				return false
			end
			local g = S.ground(st.pos) + UP * st.gh
			local cf = S.face(g, d) * CFrame.Angles(0, math.sin(t * 9) * st.wig, 0)
			pcall(S.place, turtle, cf * CFrame.new(0, 0.2, 0))
			pot.CFrame = cf * CFrame.new(0, th + 0.3, 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			herb.CFrame = cf * CFrame.new(0, th + 1.2, 0.2)
			bloom.CFrame = cf * CFrame.new(0.2, th + 1.8, 0.1)
			gold.Size = Vector3.new(2.6, st.gh, 2.6)
			gold.CFrame = CFrame.new(S.ground(F) + UP * (st.gh / 2))
			silver.Size = Vector3.new(3, st.sh, 3)
			silver.CFrame = CFrame.new(st.Q + UP * (st.sh / 2))
			return true
		end, L)
		S.status(e, "slow", 2.2, 0.5, u)
		S.say(herb, "PERMESSO...", cF, 0.7)
		S.warn(P, 3.2, 0.9, c)
		st.wig = 0.12
		S.anim(1.9, function(a)
			st.pos = A:Lerp(F, a)
		end)
		S.seq({
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SORPASSO!", c = cF, size = 1 })
				S.show("glyphs", P + UP * 2, { tx = "<<", c = cF, n = 6, mode = "burst" })
				S.hit(u, P + side * 1.6, 3.2, 5 * k, { knock = 16, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				if not (u.alive and e.alive) then
					return
				end
				st.Q = S.ground(G.pos(e))
				silver.Transparency = 0
				S.warn(st.Q, 3, 0.7, c)
			end },
			{ 1.95, function()
				st.wig = 0
				S.anim(0.25, function(a)
					st.gh = 0.2 + 2.2 * S.ease.back(a)
				end)
				S.say(herb, "LENTO MA PRIMO!", cT, 1)
				S.show("confetti", S.ground(F) + UP * 4, { c = GOLD, c2 = cF, n = 14 })
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.sh = 0.2 + 1.6 * a
				end)
				S.show("label", st.Q + UP * 6, { tx = "ARGENTO!", c = SILVER, size = 1.2 })
				S.hit(u, st.Q, 3, 7 * k, { knock = 6, up = 30, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				st.done = true
				for _, p in ipairs({ pot, herb, bloom, gold, silver }) do
					S.fade(p, 0.3)
				end
				for i = 1, 6 do
					S.fade(checks[i], 0.3)
				end
				pcall(S.fade, turtle, 0.3)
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
				race(ps, item)
			end, "timo")
		end,
	}
end
