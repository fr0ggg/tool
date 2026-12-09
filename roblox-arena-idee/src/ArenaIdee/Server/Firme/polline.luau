-- POLLINE (stella J, aura): la nube che fa starnutire resta. In piu' una scia di polline dorato vola fino
-- a un FIORE gigante spuntato accanto al nemico: "IMPOLLINATO!". I petali cadono uno dopo l'altro, il cuore
-- del fiore si gonfia e diventa un FRUTTO tondo e maturo, sempre piu' grosso e pesante, e lo stelo si piega
-- fin sopra il nemico (il cerchio e' l'avviso). Poi "TONF!": il frutto si stacca e gli casca addosso, e
-- rotola via tutto contento: "MATURO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 60)
	local PALE = Color3.fromRGB(255, 245, 170)
	local STEM = Color3.fromRGB(70, 150, 60)
	local PETAL = Color3.fromRGB(250, 140, 190)
	local FRUIT = Color3.fromRGB(255, 150, 90)
	local NP = 6

	local function bloom(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local c2 = item.colors[1] or PALE
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = P + side * 4
		local L = 2.6
		local stem = S.part({ size = Vector3.new(0.5, 1, 0.5), color = STEM, life = L })
		local heart = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, life = L })
		local petals = {}
		for i = 1, NP do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.4, 1), color = PETAL, life = L })
		end
		-- h: altezza dello stelo; top: dove sta il cuore del fiore; sc: grandezza del frutto; fallen: petali caduti
		local st = { h = 0.5, top = F + UP * 1, sc = 1.4, fallen = 0 }
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			local base = F + UP * 0.1
			local mid = (base + st.top) / 2
			stem.Size = Vector3.new(0.5, math.max(0.5, (st.top - base).Magnitude), 0.5)
			local dv = st.top - base
			if math.abs(dv.X) + math.abs(dv.Z) < 0.05 then
				stem.CFrame = CFrame.new(mid)
			else
				stem.CFrame = CFrame.lookAt(mid, st.top) * CFrame.Angles(-math.pi / 2, 0, 0)
			end
			heart.Size = Vector3.new(st.sc, st.sc, st.sc)
			heart.CFrame = CFrame.new(st.top + UP * (st.sc * 0.3))
			for i = 1, NP do
				if i > st.fallen then
					local a = i / NP * math.pi * 2 + t * 0.5
					petals[i].CFrame = CFrame.new(st.top + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.3) * CFrame.Angles(0, -a, 0.3)
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.top = F + UP * (1 + 6 * S.ease.back(a))
		end)
		-- la scia di polline vola dal giocatore al fiore
		for i = 1, 6 do
			local g = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = (i % 2 == 0) and c or c2, neon = true, life = 1.2 })
			S.fly(g, G.pos(u) + UP * 2, F + UP * 7, 0.3 + i * 0.03, 2, function()
				S.remove(g)
			end)
		end
		S.seq({
			{ 0.5, function()
				S.show("label", F + UP * 10, { tx = "IMPOLLINATO!", c = c, size = 1.1 })
				S.show("sparkle", F + UP * 7, { c = c, c2 = c2, n = 10 })
				-- i petali cadono uno alla volta
				for i = 1, NP do
					G.after(i * 0.05, function()
						st.fallen = i
						local p = petals[i]
						if p.Parent then
							S.fly(p, p.Position, S.ground(p.Position + side * (i % 3 - 1)) + UP * 0.2, 0.5, 0.5, function()
								S.fade(p, 0.4)
							end)
						end
					end, "polline")
				end
			end },
			-- il cuore diventa un frutto e lo stelo si piega sopra il nemico
			{ 0.75, function()
				heart.Color = FRUIT
				S.warn(P, 3.5, 0.9, c)
				local t0 = st.top
				S.anim(0.65, function(a)
					st.sc = 1.4 + 2.8 * a
					st.top = t0:Lerp(P + UP * 6, S.ease.inOut(a))
				end)
				S.say(F + UP * 9, "CRESCE... CRESCE...", c2, 0.7)
			end },
			{ 1.45, function()
				local t0 = st.top
				S.anim(0.2, function(a)
					st.top = t0:Lerp(P + UP * 0.5, a * a)
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONF!", c = FRUIT, size = 1.3 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.show("props", P + UP, { mode = "ball", c = c, c2 = c2, n = 10, size = 0.3 })
				S.hit(u, P, 3.5, 10 * k, { knock = 14, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				S.say(P + UP * 4, "MATURO!", FRUIT, 0.6)
				local t0 = st.top
				S.anim(0.5, function(a)
					st.top = t0 + d * 6 * a
				end)
				S.fade(heart, 0.6)
				S.fade(stem, 0.4)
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
				bloom(ps, item)
			end, "polline")
		end,
	}
end
