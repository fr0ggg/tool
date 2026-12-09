-- COUSCOUS (stella T, strike): la pioggia di granelli che rallenta la zona resta. In piu' sopra il nemico si
-- inclina un MESTOLO gigante e versa un filo continuo di couscous, "SHHHHH...": il mucchietto dorato gli
-- cresce attorno ai piedi (il cerchio e' l'avviso) finche' ci resta dentro fino alle caviglie, lento lento.
-- Ma il couscous va sgranato! Arriva una FORCHETTONA che passa di traverso nel mucchio come un rastrello,
-- "SGRANA!": i granelli volano dappertutto belli soffici e il nemico vola via con loro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRAIN = Color3.fromRGB(235, 200, 110)
	local WOOD = Color3.fromRGB(165, 115, 65)
	local STEEL = Color3.fromRGB(200, 205, 215)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GRAIN
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local S0 = P + UP * 12 - side * 1.5
		local cup = S.part({ shape = "Ball", size = Vector3.new(3.4, 2.2, 3.4), color = WOOD, mat = "Wood", life = L })
		local handle = S.part({ size = Vector3.new(0.5, 0.5, 6), color = WOOD, mat = "Wood", life = L })
		local stream = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.7, 0.7), color = cG, mat = "Sand", transp = 1, life = L })
		local heap = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.2, 0.5), color = cG, mat = "Sand", life = L })
		local fork = {}
		fork[1] = S.part({ size = Vector3.new(0.6, 0.35, 6), color = STEEL, mat = "Metal", life = L })
		for i = 2, 5 do
			fork[i] = S.part({ size = Vector3.new(0.3, 0.3, 3), color = STEEL, mat = "Metal", life = L })
		end
		-- tilt = inclinazione del mestolo, pour = filo che cade, hp = mucchio (0..1), fx = posizione della forchetta
		local st = { tilt = 0, pour = 0, hp = 0, fpos = P - d * 9, fvis = false }
		S.loop(function(dt, tt)
			if not cup.Parent then
				return false
			end
			local cf = CFrame.fromMatrix(S0, side, UP) * CFrame.Angles(0, 0, -st.tilt * 1.9)
			cup.CFrame = cf
			handle.CFrame = cf * CFrame.new(-1.6, 0.6, 0) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0, 3)
			local h = 11 * st.pour
			stream.Size = Vector3.new(math.max(0.1, h), 0.7, 0.7)
			stream.CFrame = CFrame.new(P + UP * (11.5 - h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			heap.Size = Vector3.new(0.5 + 7 * st.hp, 0.2 + 3.2 * st.hp, 0.5 + 7 * st.hp)
			heap.CFrame = CFrame.new(P + UP * (0.2 + 0.4 * st.hp))
			for i = 1, 5 do
				fork[i].Transparency = st.fvis and 0 or 1
			end
			local base = CFrame.fromMatrix(st.fpos + UP * 1.2, side, UP)
			fork[1].CFrame = base * CFrame.new(0, 0, 3)
			for i = 2, 5 do
				fork[i].CFrame = base * CFrame.new((i - 3.5) * 0.7, 0, -1.4)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.tilt = S.ease.out(a)
		end)
		S.warn(P, 3.8, 1.0, c)
		S.seq({
			{ 0.25, function()
				stream.Transparency = 0.15
				S.say(P + UP * 8, "SHHHHH...", cG, 0.9)
				S.anim(0.2, function(a)
					st.pour = a
				end)
				S.anim(0.75, function(a)
					st.hp = a
				end)
			end },
			{ 1.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "FINO ALLE CAVIGLIE!", c = cG, size = 0.9 })
				S.hit(u, P, 3.8, 6 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = rec })
				S.anim(0.25, function(a)
					st.pour = 1 - a
					st.tilt = 1 - a
				end, function()
					stream.Transparency = 1
				end)
				st.fvis = true
				S.warn(P - d * 1.5, 5, 0.9, c)
				S.say(fork[1], "VA SGRANATO!", STEEL, 0.8)
			end },
			{ 1.6, function()
				S.anim(0.3, function(a)
					st.fpos = (P - d * 9):Lerp(P + d * 6, a)
				end)
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SGRANA!", c = cG, size = 1.4 })
				S.show("confetti", P + UP * 2, { c = cG, c2 = Color3.fromRGB(250, 230, 160), n = 24 })
				for i = 1, 5 do
					local g = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cG, life = 0.8 })
					S.fly(g, P + UP * 1.5, S.ground(P + d * (4 + i) + side * ((i - 3) * 2)), 0.6, 4 + i)
				end
				S.hit(u, P - d * 1.5, 5, 8 * k, { knock = 22, up = 18, fx = item.fx, bag = rec })
				S.anim(0.3, function(a)
					st.hp = 1 - a
				end)
			end },
			{ 2.45, function()
				S.fade(cup, 0.3)
				S.fade(handle, 0.3)
				S.fade(heap, 0.3)
				for i = 1, 5 do
					S.fade(fork[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "couscous")
		end,
	}
end
