-- SFOGLIATELLA (stella K, throw): le sfogliatelle croccanti che si piantano restano. Al primo lancio e poi
-- ogni quarto sopra di te compare una sfogliatella gigante, dorata e fragrante: i suoi strati si aprono a
-- ventaglio uno dopo l'altro ("CRIC... CRIC..."), mentre per terra si accende la corsia fino al nemico.
-- Poi gli strati partono in fila come foglie croccanti, "CRAC! CRAC! CRAC!", e si piantano a terra; per
-- ultimo il cuore di ricotta gli atterra addosso in una nuvola di zucchero a velo: "SPOLVERATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(215, 150, 60)
	local CARAMEL = Color3.fromRGB(175, 105, 40)
	local RICOTTA = Color3.fromRGB(255, 245, 225)
	local SUGAR = Color3.fromRGB(255, 255, 255)
	local N = 5

	local function fan(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or GOLD
		local cB = item.colors[2] or CARAMEL
		local c = G.fxColor(item.fx, cA)
		local A = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local H = A + UP * 6 - d * 1
		local leaves = {}
		for i = 1, N do
			leaves[i] = { p = S.part({ shape = "Ball", size = Vector3.new(1.3, 2.8, 0.3), color = (i % 2 == 0) and cB or cA, life = 3.2 }) }
		end
		local heart = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = RICOTTA, life = 3.2, cf = CFrame.new(H) })
		local st = { open = 0 }
		S.loop(function()
			if not heart.Parent then
				return false
			end
			for i = 1, N do
				local L = leaves[i]
				if not L.free and L.p.Parent then
					local roll = (i - (N + 1) / 2) * 0.42 * st.open
					L.p.CFrame = CFrame.lookAt(H, H + d) * CFrame.Angles(0, 0, roll) * CFrame.new(0, 0.6 + 1.1 * st.open, 0.1 * i)
				end
			end
			if not st.heartFree then
				heart.CFrame = CFrame.new(H)
			end
			return true
		end, 3.2)
		S.say(heart, "CRIC... CRIC...", cA, 0.8)
		S.anim(0.6, function(a)
			st.open = S.ease.back(a)
		end)
		S.fx("line", { from = A + d * 2 + UP * 0.2, to = P + UP * 0.2, c = c, w = 0.8 })
		S.warn(P, 3.2, 1.7, c)
		for i = 1, N do
			G.after(0.65 + (i - 1) * 0.22, function()
				local L = leaves[i]
				if not (u.alive and L.p.Parent) then
					return
				end
				L.free = true
				local from = L.p.Position
				local side = Vector3.new(-d.Z, 0, d.X)
				local to = P + side * ((i - 3) * 0.8) + UP * 0.8
				local seen = {}
				local prev = from
				S.anim(0.22, function(a)
					local p = from:Lerp(to, a)
					if L.p.Parent then
						L.p.CFrame = CFrame.lookAt(p, p + (to - from).Unit) * CFrame.Angles(math.pi / 2, 0, 0)
					end
					if u.alive then
						S.sweep(u, prev, p, 1.3, 2 * k, { knock = 5, fx = item.fx, bag = w }, seen)
					end
					prev = p
				end, function()
					S.show("label", to + UP * 3, { tx = "CRAC!", c = cB, size = 0.8 })
					if L.p.Parent then
						L.p.CFrame = CFrame.new(to) * CFrame.Angles(0.3 * (i - 3), 0, 0.25)
					end
				end)
			end, "sfogliatella")
		end
		G.after(1.7, function()
			S.warn(P, 3.2, 0.6, SUGAR)
		end, "sfogliatella")
		G.after(1.9, function()
			if not (u.alive and heart.Parent) then
				return
			end
			st.heartFree = true
			S.fly(heart, H, P + UP * 0.8, 0.4, 5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPOLVERATA!", c = SUGAR, size = 1.3 })
				S.show("smoke", P + UP * 2, { c = SUGAR, r = 4 })
				S.fx("poof", { c = SUGAR, pos = P + UP, r = 4 })
				local _, list = S.hit(u, P, 3.2, 6 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1.4)
				end
				S.fade(heart, 0.5)
				for j = 1, N do
					S.fade(leaves[j].p, 0.6)
				end
			end)
		end, "sfogliatella")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.sfoT or -10) < 3.5 then
				return
			end
			w.sfoT = G.now()
			fan(ps, item, w)
		end,
	}
end
