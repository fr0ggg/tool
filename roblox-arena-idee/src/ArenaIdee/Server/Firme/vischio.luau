-- VISCHIO (stella G, aura): la pace attorno a te resta. In piu' un rametto di vischio col fiocco rosso vola
-- sopra la testa del nemico piu' vicino e ci resta appeso: "SOTTO IL VISCHIO!", cuoricini e un cerchio a
-- terra (l'avviso). Poi le sue bacche bianche cadono una dopo l'altra e scoppiano in pallini di vischio
-- appiccicoso: "SPLOC!". Chi c'e' sotto resta incollato e incantato, e la pozza resta li' a rallentare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 160, 70)
	local BERRY = Color3.fromRGB(250, 250, 240)
	local RED = Color3.fromRGB(220, 40, 60)
	local PINK = Color3.fromRGB(255, 120, 180)

	local function kiss(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			S.say(u.model, "NESSUNO DA ABBRACCIARE...", PINK, 1)
			return
		end
		local k = S.mul(item)
		local cg = item.colors[1] or GREEN
		local cw = item.colors[2] or BERRY
		local cr = item.colors[3] or RED
		local c = G.fxColor(item.fx, PINK)
		local bag = { item = item }
		local P = S.ground(G.pos(e))
		local top = P + UP * 9
		-- il rametto: due foglie, il fiocco e tre bacche (parti che seguono un centro che vola)
		local bits = {
			{ S.part({ size = Vector3.new(0.4, 0.25, 2.4), color = cg, life = 3.2 }), Vector3.new(-0.8, 0, 0), CFrame.Angles(0, 0.6, 0.3) },
			{ S.part({ size = Vector3.new(0.4, 0.25, 2.4), color = cg, life = 3.2 }), Vector3.new(0.8, 0, 0), CFrame.Angles(0, -0.6, -0.3) },
			{ S.part({ size = Vector3.new(1.4, 0.8, 0.4), color = cr, life = 3.2 }), Vector3.new(0, 0.6, 0), CFrame.new() },
		}
		local berries = {}
		for i = 1, 3 do
			berries[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cw, life = 3.2 })
		end
		local st = { c = G.pos(u) + UP * 4 }
		S.anim(0.4, function(a)
			st.c = (G.pos(u) + UP * 4):Lerp(top, a) + UP * 3 * 4 * a * (1 - a)
		end)
		S.loop(function(dt, t)
			if not bits[1][1].Parent then
				return false
			end
			local C = st.c + Vector3.new(math.sin(t * 2) * 0.3, 0, 0)
			for i = 1, 3 do
				local b = bits[i]
				b[1].CFrame = CFrame.new(C + b[2]) * b[3]
				if berries[i].Parent and not berries[i]:GetAttribute("Falling") then
					berries[i].CFrame = CFrame.new(C + Vector3.new((i - 2) * 0.5, -0.6, 0))
				end
			end
			return true
		end, 3.2)
		S.seq({
			{ 0.4, function()
				S.show("label", top + UP * 2, { tx = "SOTTO IL VISCHIO!", c = cr })
				S.show("glyphs", P + UP * 3, { tx = "♥", c = c, n = 8, dur = 1 })
				S.warn(P, 5, 1.3, c)
			end },
		})
		for i = 1, 3 do
			S.seq({ { 0.9 + i * 0.15, function()
				local b = berries[i]
				if not b.Parent then
					return
				end
				b:SetAttribute("Falling", true)
				S.fly(b, b.Position, P + Vector3.new((i - 2) * 1.6, 0.3, 0), 0.3, 0)
			end } })
		end
		S.seq({
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLOC!", c = cw })
				for i = 1, 3 do
					S.remove(berries[i])
				end
				S.fx("pop", { c = cw, pos = P + UP, r = 5 })
				local goo = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 9, 9), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = cw, mat = "Glass", transp = 0.35, life = 2.2 })
				local _, list = S.hit(u, P, 5, 10 * k, { knock = 4, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "glue", 1.6, 1, u)
					S.status(list[j].u, "charm", 1.2, 1, u)
					S.show("label", list[j].u, { tx = "APPICCICATO!", c = cg, size = 0.6 })
				end
				-- la pozza rallenta ancora chi ci passa
				for n = 1, 3 do
					G.after(n * 0.5, function()
						local near = S.targets(u.team, P, 4.5)
						for j = 1, #near do
							S.status(near[j].u, "slow", 0.6, 1, u)
						end
						if n == 3 and goo.Parent then
							S.fade(goo, 0.4)
						end
					end, "vischio")
				end
			end },
			{ 2.4, function()
				for i = 1, 3 do
					if bits[i][1].Parent then
						S.fade(bits[i][1], 0.5)
					end
				end
				S.say(top, "PACE FATTA!", cg, 0.8)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			kiss(ps, item)
		end,
	}
end
