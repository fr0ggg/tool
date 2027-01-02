-- BORA (stella I, forza): la raffica gelida normale resta. Al primo colpo e poi uno si' e uno no arriva la
-- BORA vera, che non soffia mai dritta ma a REFOLI: scende dall'alto in diagonale, alle tue spalle, a
-- strappi sempre piu' forti ("REFOLO 1", "REFOLO 2", "REFOLO 3!"), ognuno col suo cerchio d'avviso e
-- spruzzi gelati. Sul lampione dietro al nemico crescono ghiaccioli di traverso; l'ultimo refolo lo congela.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(205, 235, 255)
	local POLE = Color3.fromRGB(70, 75, 85)
	local GUST = {
		{ dmg = 3, knock = 18, tx = "REFOLO 1" },
		{ dmg = 4, knock = 28, tx = "REFOLO 2" },
		{ dmg = 7, knock = 45, tx = "REFOLO 3!" },
	}

	local function bora(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		local P0 = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P0)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il lampione sottovento, con i ghiaccioli che crescono di traverso
		local L = S.ground(P0 + d * 8 + side * 2.5)
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.5, 0.5), color = POLE, mat = "Metal", life = 3.8, cf = CFrame.new(L + UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2) })
		local lamp = S.part({ size = Vector3.new(1.4, 0.6, 1.4), color = Color3.fromRGB(255, 230, 150), neon = true, life = 3.8, cf = CFrame.new(L + UP * 7.2) })
		local icicles = {}
		S.say(G.pos(u) + UP * 5, "ARRIVA LA BORA... TENETEVI!", c, 0.9)
		local function gust(n)
			if not (u.alive and pole.Parent) then
				return
			end
			local g = GUST[n]
			local tgt = S.enemy(u, 45)
			local P = S.ground(tgt and G.pos(tgt) or P0)
			local C = P - d * 2
			S.warn(C, 5.5, 0.6, c)
			G.after(0.6, function()
				if not u.alive then
					return
				end
				-- il refolo scende dall'alto in diagonale
				local from = C - d * 16 + UP * 14
				for i = -1, 1 do
					local s = S.part({ size = Vector3.new(0.3, 0.3, 7), color = Color3.new(1, 1, 1), neon = true, transp = 0.35, life = 0.5 })
					local off = side * (i * 2)
					S.anim(0.25, function(a)
						local p = from:Lerp(C + d * 4, a) + off
						if s.Parent then
							s.CFrame = CFrame.lookAt(p, p + (C - from).Unit)
						end
					end, function()
						S.fade(s, 0.2)
					end)
				end
				G.after(0.22, function()
					if not u.alive then
						return
					end
					S.show("label", C + UP * (5 + n), { tx = g.tx, c = c, size = 0.7 + n * 0.2 })
					S.show("sparkle", C + UP * 2, { c = c, n = 6 + n * 3 })
					S.hit(u, C, 5.5, g.dmg * k, { knock = g.knock, up = 4 + n * 3, freeze = (n == 3) and 1 or nil, slow = (n < 3) and 1 or nil, fx = item.fx, bag = bag })
					-- un ghiacciolo di traverso in piu' sul lampione
					local ic = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.5, 1.2 + n * 0.6), color = c, mat = "Ice", transp = 0.1, life = 3.8 - n * 0.6 })
					ic.CFrame = CFrame.lookAt(L + UP * (6.2 - n * 0.5), L + UP * (6.2 - n * 0.5) + d) * CFrame.new(0, 0, -(0.6 + n * 0.3)) * CFrame.Angles(0, math.pi, 0)
					icicles[#icicles + 1] = ic
					if n == 3 then
						S.flash(C, c, 7)
						S.show("label", L + UP * 9, { tx = "BRRR!", c = ICE, size = 0.9 })
					end
				end, "bora")
			end, "bora")
		end
		S.seq({
			{ 0.2, function() gust(1) end },
			{ 1.0, function() gust(2) end },
			{ 1.8, function() gust(3) end },
			{ 3.3, function()
				S.fade(pole, 0.4)
				S.fade(lamp, 0.4)
				for i = 1, #icicles do
					S.fade(icicles[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			bora(ps, item)
		end,
	}
end
