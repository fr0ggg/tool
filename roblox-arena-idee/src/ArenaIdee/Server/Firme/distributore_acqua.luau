-- DISTRIBUTORE D'ACQUA (stella S, buff): la pausa all'erogatore che fa bere e riprendere la squadra resta.
-- In piu' accanto a te spunta il distributore dell'ufficio col boccione, che fa "GLU... GLU..." e resta a
-- secco: "BOCCIONE VUOTO!". "CAMBIO BOCCIONE!": quello vuoto salta giu' dalla cima, cade di lato e parte
-- rotolando come una boccia lungo la corsia azzurra (l'avviso) fino al nemico: "TRAVOLTO!". In fondo il
-- tappo salta e l'ultima acqua fa uno spruzzo alto. Intanto dal cielo cala un boccione nuovo, "GLUGLUGLU!",
-- e il distributore ti porge un bicchierino: "SALUTE!", un sorso di vita in piu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 242, 245)
	local BLUE = Color3.fromRGB(90, 170, 240)
	local TAPR = Color3.fromRGB(220, 60, 60)
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function cooler(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cB)
		local O = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (O + Vector3.new(0, 0, -14)))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP).Unit
		local C = O + side * 4
		local F = S.face(C, d)
		local L = 3.7
		local body = S.part({ size = Vector3.new(2.2, 4, 2.2), color = cW, life = L })
		local panel = S.part({ size = Vector3.new(1.6, 1.6, 0.15), color = cB, life = L })
		local tap1 = S.part({ size = Vector3.new(0.35, 0.5, 0.5), color = TAPR, life = L })
		local tap2 = S.part({ size = Vector3.new(0.35, 0.5, 0.5), color = cB, life = L })
		local jug = S.part({ shape = "Cylinder", size = Vector3.new(2.8, 2.4, 2.4), color = cB, mat = "Glass", transp = 0.35, life = L })
		local lane = S.part({ size = Vector3.new(3.4, 0.08, 0.2), color = cB, neon = true, transp = 0.6, life = L })
		local st = { rise = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local B = F * CFrame.new(0, -4 * (1 - st.rise), 0)
			body.CFrame = B * CFrame.new(0, 2, 0)
			panel.CFrame = B * CFrame.new(0, 2.6, -1.15)
			tap1.CFrame = B * CFrame.new(-0.45, 2.1, -1.3)
			tap2.CFrame = B * CFrame.new(0.45, 2.1, -1.3)
			return u.alive
		end, L)
		local JC = F * CFrame.new(0, 5.4, 0) * V
		jug.CFrame = JC - UP * 4
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
			jug.CFrame = JC - UP * 4 * (1 - st.rise)
		end)
		local E = S.ground(P + d * 6)
		local A = C + d * 2.2
		local len = (E - A).Magnitude
		S.seq({
			{ 0.35, function()
				S.say(jug, "GLU... GLU...", cB, 0.5)
				S.show("glyphs", JC.Position, { tx = "o", c = cW, n = 5, mode = "rise" })
			end },
			{ 0.75, function()
				S.say(jug, "BOCCIONE VUOTO!", cB, 0.6)
				jug.Transparency = 0.7
				lane.Size = Vector3.new(3.4, 0.08, len)
				lane.CFrame = CFrame.lookAt(A + d * (len / 2) + UP * 0.06, E + UP * 0.06)
				S.warn(P, 4, 1, c)
				S.warn(E, 4.5, 1.6, c)
			end },
			{ 1.0, function()
				S.say(body, "CAMBIO BOCCIONE!", cW, 0.6)
				local j0 = jug.CFrame
				S.anim(0.3, function(a)
					local p = j0.Position:Lerp(A + UP * 1.2, a) + UP * 3 * math.sin(a * math.pi)
					jug.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, math.pi / 2 * (1 - a))
				end)
			end },
			{ 1.35, function()
				local seen = {}
				local last = A + UP * 1.2
				S.anim(0.75, function(a)
					local p = A:Lerp(E, a) + UP * 1.2
					jug.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(-a * len / 1.2, 0, 0)
					if u.alive then
						local hits = S.sweep(u, last + UP * 1.5, p + UP * 1.5, 2.6, 9 * k, { knock = 16, up = 14, fx = item.fx, bag = bag }, seen)
						if #hits > 0 then
							S.show("label", p + UP * 5, { tx = "TRAVOLTO!", c = cB, size = 1.1 })
						end
					end
					last = p
				end, function()
					if not u.alive then
						return
					end
					S.show("label", E + UP * 6, { tx = "SPRUZZ!", c = c, size = 1 })
					S.fx("geyser", { c = c, pos = E, r = 4.5 })
					S.hit(u, E, 4.5, 5 * k, { knock = 6, up = 22, fx = item.fx, bag = bag })
					S.fade(jug, 0.4)
				end)
			end },
			{ 1.45, function()
				local nj = S.part({ shape = "Cylinder", size = Vector3.new(2.8, 2.4, 2.4), color = cB, mat = "Glass", transp = 0.3, life = L - 1.45 })
				S.anim(0.4, function(a)
					nj.CFrame = JC + UP * 14 * (1 - a * a)
				end, function()
					S.say(nj, "GLUGLUGLU!", cB, 0.6)
					S.show("glyphs", JC.Position, { tx = "o", c = cW, n = 8, mode = "rise" })
				end)
				G.after(1.75, function()
					if nj.Parent then
						S.fade(nj, 0.3)
					end
				end, "distributore nuovo")
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				local cup = S.part({ size = Vector3.new(0.7, 0.9, 0.7), color = cW, life = 1 })
				S.fly(cup, (F * CFrame.new(0, 1.8, -1.5)).Position, G.pos(u) + UP * 1.5, 0.35, 2, function()
					if not u.alive then
						return
					end
					S.say(u.model, "SALUTE!", cB, 0.6)
					G.heal(u, 5, u)
					S.fx("heal", { amt = 5, pos = G.pos(u) + UP * 2 })
					S.fade(cup, 0.2)
				end)
			end },
			{ 3.2, function()
				for _, p in ipairs({ body, panel, tap1, tap2, lane }) do
					S.fade(p, 0.3)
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
				cooler(ps, item)
			end, "distributore_acqua")
		end,
	}
end
