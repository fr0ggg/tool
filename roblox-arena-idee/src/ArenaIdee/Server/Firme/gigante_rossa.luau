-- GIGANTE ROSSA (stella L, aura): il calore rosso che ti avvolge resta. In piu' sopra il nemico compare una
-- stella rossa con due occhioni che si gonfia come un palloncino: "GONF!... GONF!... GONF!", suda goccioloni
-- e sbuffa "UFF, CHE CALDO!" (il cerchio sotto di lei e' l'avviso). Quando e' troppo gonfia butta fuori
-- tutto: "PFFFT!", il suo strato esterno si stacca in un anello di gas rovente che brucia e spinge via.
-- Di lei resta solo un puntino bianco che fa "PLIN... ORA SONO NANA" e cade a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 60, 40)
	local ORANGE = Color3.fromRGB(255, 140, 50)
	local SWEAT = Color3.fromRGB(140, 200, 255)
	local BLACK = Color3.fromRGB(20, 20, 25)

	local function swell(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, item.colors[2] or ORANGE)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14))
			local d = G.flatDir(P, G.pos(u))
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, 1)
			end
			local L = 2.8
			local star = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cR, neon = true, life = L })
			local eyes = {
				S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BLACK, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BLACK, life = L }),
			}
			local side = Vector3.new(-d.Z, 0, d.X)
			local st = { s = 2, y = 9 }
			S.loop(function(dt, t)
				if not star.Parent then
					return false
				end
				local wob = 1 + 0.05 * math.sin(t * 18)
				local C = P + UP * st.y
				star.Size = Vector3.new(st.s * wob, st.s / wob, st.s * wob)
				star.CFrame = CFrame.new(C)
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					if eyes[i].Parent then
						eyes[i].CFrame = CFrame.new(C + d * (st.s * 0.45) + side * (s * st.s * 0.18) + UP * (st.s * 0.12))
					end
				end
				return true
			end, L)
			S.warn(P, 6, 1.45, c)
			S.say(P + UP * 14, "UFF, CHE CALDO!", c, 1)
			for n = 1, 3 do
				G.after((n - 1) * 0.42, function()
					if not star.Parent then
						return
					end
					local from = st.s
					S.anim(0.25, function(a)
						st.s = from + 1.8 * S.ease.back(a)
					end)
					S.show("label", P + UP * (12 + n), { tx = "GONF!", c = cR, size = 0.6 + n * 0.2 })
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = SWEAT, life = 0.8 })
					local off = side * ((n % 2 == 0) and 2 or -2)
					S.fly(drop, P + UP * 9 + off, P + off, 0.6, 0.5, function()
						S.remove(drop)
					end)
				end, "gigante_rossa")
			end
			G.after(1.45, function()
				if not (u.alive and star.Parent) then
					return
				end
				S.show("label", P + UP * 8, { tx = "PFFFT!", c = c, size = 1.4 })
				local shell = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2, 2), color = c, neon = true, transp = 0.4, life = 0.7 })
				S.anim(0.45, function(a)
					local r = 2 + 16 * a
					shell.Size = Vector3.new(0.4, r, r)
					shell.CFrame = CFrame.new(P + UP * 1) * CFrame.Angles(0, 0, math.pi / 2)
					shell.Transparency = 0.4 + 0.6 * a
				end)
				S.show("smoke", P + UP * 3, { c = cR, c2 = c, n = 8 })
				local _, list = S.hit(u, P, 6, 9 * k, { knock = 32, up = 8, burn = 2, fx = item.fx, bag = bag })
				local skip = {}
				for i = 1, #(list or {}) do
					skip[list[i].u] = true
				end
				S.hit(u, P, 9, 3 * k, { knock = 18, fx = item.fx, bag = bag, skip = skip })
				-- resta un puntino bianco
				S.anim(0.3, function(a)
					st.s = 7.4 - 6.8 * a
					star.Color = cR:Lerp(Color3.new(1, 1, 1), a)
				end, function()
					S.say(star, "PLIN... ORA SONO NANA", Color3.new(1, 1, 1), 0.9)
					S.remove(eyes[1])
					S.remove(eyes[2])
					S.anim(0.6, function(a)
						st.y = 9 - 8.5 * a * a
					end, function()
						S.show("sparkle", P + UP, { c = Color3.new(1, 1, 1), n = 6 })
						S.fade(star, 0.3)
					end)
				end)
			end, "gigante_rossa")
		end, "gigante_rossa")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			swell(ps, item)
		end,
	}
end
