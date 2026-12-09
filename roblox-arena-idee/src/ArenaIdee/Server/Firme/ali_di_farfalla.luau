-- ALI DI FARFALLA (stella R, buff): due ali colorate per svolazzare sopra la mischia, come sempre. In piu' fai
-- un battito d'ali piccolissimo, "flap.", ed ecco l'EFFETTO FARFALLA: lo sbuffetto d'aria parte verso il
-- nemico e strada facendo cresce, "fff..." "FFFF!" "FFFFFFF!!", finche' arriva da lui come un mulinello
-- enorme pieno di foglie che lo fa girare in aria (il cerchio e' l'avviso). Quando tutto si calma, una
-- farfallina minuscola gli si posa sulla testa e fa l'ultimo battito: "...flap." PUFF!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(120, 200, 255)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local WIND = Color3.fromRGB(230, 245, 255)
	local LEAFC = Color3.fromRGB(110, 190, 70)

	local function effect(ps, item)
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
		local cA = item.colors[1] or SKY
		local cB = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cA)
		local L = 3.4
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		-- il mulinello: anelli d'aria uno sopra l'altro e foglie che girano
		local rings, leaves = {}, {}
		for i = 1, 4 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = WIND, transp = 0.55, life = L })
		end
		for i = 1, 3 do
			leaves[i] = S.part({ size = Vector3.new(0.5, 0.08, 0.8), color = (i == 2) and cB or LEAFC, life = L })
		end
		-- pos = dove sta il mulinello, s = quanto e' grande
		local st = { pos = O, s = 0.3 }
		S.loop(function(dt, t)
			if not (rings[1].Parent and u.alive) then
				return false
			end
			for i = 1, 4 do
				local D = st.s * (0.8 + i * 0.55)
				rings[i].Size = Vector3.new(0.2, D, D)
				rings[i].CFrame = CFrame.new(st.pos + UP * (st.s * i * 0.9) + Vector3.new(math.cos(t * 8 + i), 0, math.sin(t * 8 + i)) * st.s * 0.15) * CFrame.Angles(0, t * 6, math.pi / 2)
			end
			for i = 1, 3 do
				local an = t * 9 + i * 2.1
				local r = st.s * (1 + i * 0.4)
				leaves[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(an) * r, st.s * (1 + i), math.sin(an) * r)) * CFrame.Angles(t * 5, an, t * 3)
			end
			return true
		end, L)
		S.say(u.model, "flap.", cA, 0.6)
		S.show("label", O + UP * 6, { tx = "EFFETTO FARFALLA!", c = cB, size = 0.9 })
		-- lo sbuffetto cresce strada facendo
		S.anim(1.6, function(a)
			if e.alive and a < 0.7 then
				P = S.ground(G.pos(e))
			end
			st.pos = O:Lerp(P, a)
			st.s = 0.3 + 2.4 * a * a
		end)
		local words = { "fff...", "FFFF!", "FFFFFFF!!" }
		for i = 1, 3 do
			G.after(0.35 + (i - 1) * 0.45, function()
				if u.alive then
					S.show("label", st.pos + UP * (3 + i * 1.2), { tx = words[i], c = WIND, size = 0.5 + i * 0.25 })
				end
			end, "farfalla soffio")
		end
		local lock
		G.after(1.1, function()
			if not u.alive then
				return
			end
			lock = P
			S.warn(lock, 4, 0.7, c)
		end, "farfalla avviso")
		G.after(1.8, function()
			if not (u.alive and lock) then
				return
			end
			S.fx("vortex", { c = WIND, pos = lock + UP, r = 4, time = 0.9 })
			S.show("label", lock + UP * 7, { tx = "WHOOOSH!", c = cA, size = 1.3 })
			S.hit(u, lock, 4, 6 * k, { knock = 6, up = 18, fx = item.fx, bag = bag })
		end, "farfalla mulinello")
		-- calma: la farfallina e l'ultimo battito
		local fly
		G.after(2.05, function()
			if not u.alive then
				return
			end
			S.anim(0.4, function(a)
				st.s = 2.7 * (1 - a) + 0.05
			end)
			lock = e.alive and S.ground(G.pos(e)) or lock
			S.warn(lock, 3, 0.65, c)
			fly = S.prop("bug", "butterfly", { cA, cB }, 0.7)
			S.remove(fly, 1.3)
			S.fly(fly, lock + UP * 9, lock + UP * 4.3, 0.6, 0)
		end, "farfalla arriva")
		G.after(2.7, function()
			if not (u.alive and lock) then
				return
			end
			if fly and fly.Parent then
				S.say(fly, "...flap.", cB, 0.6)
			end
			S.show("label", lock + UP * 6, { tx = "PUFF!", c = cB, size = 1 })
			S.show("sparkle", lock + UP * 3, { c = cA, n = 8 })
			S.fx("pulse", { c = cA, pos = lock + UP, r = 3 })
			S.hit(u, lock, 3, 4 * k, { knock = 22, fx = item.fx, bag = bag })
			for i = 1, 4 do
				S.fade(rings[i], 0.3)
			end
			for i = 1, 3 do
				S.fade(leaves[i], 0.3)
			end
		end, "farfalla flap")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				effect(ps, item)
			end, "ali_di_farfalla")
		end,
	}
end
