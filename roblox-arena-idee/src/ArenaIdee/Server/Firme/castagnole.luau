-- CASTAGNOLE (stella I, throw): le palline fritte che rimbalzano restano. Al primo lancio e poi ogni quarto
-- accanto al nemico compare una PADELLA con tre castagnole che si gonfiano sfrigolando ("SFRIII...").
-- Saltano fuori una alla volta e gli piovono addosso, "POP!", ognuna sul suo cerchietto. Poi le tre
-- palline rotolano insieme al centro, si appiccicano in una SUPER-CASTAGNOLA zuccherata che gli cade
-- in testa: "PLOFF!", e rimbalza via lasciando una nuvola di zucchero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAN = Color3.fromRGB(45, 45, 50)
	local GOLDEN = Color3.fromRGB(215, 145, 60)
	local SUGAR = Color3.fromRGB(255, 255, 250)

	local function fry(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local gold = item.colors[1] or GOLDEN
		local c = G.fxColor(item.fx, gold)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + side * 4.5)
		local pan = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4, 4), color = PAN, mat = "Metal", life = 2.6,
			cf = CFrame.new(Q + UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2) })
		local handle = S.part({ size = Vector3.new(0.5, 0.3, 3), color = Color3.fromRGB(80, 50, 30), mat = "Wood", life = 2.6,
			cf = CFrame.lookAt(Q + side * 3.3 + UP * 0.6, Q + side * 5 + UP * 0.6) })
		local balls = {}
		for i = 1, 3 do
			local a = i * 2.09
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = gold, mat = "Sand", life = 3.2,
				cf = CFrame.new(Q + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.9 + UP * 0.9) })
		end
		S.say(Q + UP * 4, "SFRIII...", gold, 0.8)
		S.show("smoke", Q + UP * 1.5, { c = SUGAR, n = 4, r = 1.2 })
		S.anim(0.5, function(a)
			for i = 1, 3 do
				if balls[i].Parent then
					local s = 0.6 + 0.8 * a + math.sin(a * 30 + i) * 0.05
					balls[i].Size = Vector3.new(s, s, s)
				end
			end
		end)
		for n = 1, 3 do
			S.seq({ { 0.45 + (n - 1) * 0.3, function()
				if not (u.alive and balls[n].Parent) then
					return
				end
				local tgt = S.enemy(u, 45)
				local T = tgt and S.ground(G.pos(tgt)) or P
				local spot = S.ground(T + Vector3.new(math.cos(n * 2.09), 0, math.sin(n * 2.09)) * 0.8)
				S.warn(spot, 2.4, 0.55, c)
				S.fly(balls[n], balls[n].Position, spot + UP * 0.7, 0.55, 6, function()
					if not u.alive then
						return
					end
					S.show("label", spot + UP * (4 + n * 0.5), { tx = "POP!", c = gold, size = 0.8 })
					S.hit(u, spot, 2.4, 3 * k, { knock = 10, up = 8, fx = item.fx, bag = w })
				end)
			end } })
		end
		S.seq({
			{ 1.75, function()
				if not u.alive then
					return
				end
				local tgt = S.enemy(u, 45)
				local T = tgt and S.ground(G.pos(tgt)) or P
				S.warn(T, 3.6, 0.7, c)
				S.fade(pan, 0.5)
				S.fade(handle, 0.5)
				for i = 1, 3 do
					local b = balls[i]
					if b.Parent then
						S.fly(b, b.Position, T + UP * 5, 0.45, 2)
					end
				end
				G.after(0.45, function()
					if not u.alive then
						return
					end
					for i = 1, 3 do
						S.remove(balls[i])
					end
					S.say(T + UP * 8, "SUPER-CASTAGNOLA!", gold, 0.6)
					local big = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = gold, mat = "Sand", life = 1.6, cf = CFrame.new(T + UP * 5) })
					local dust = S.part({ shape = "Ball", size = Vector3.new(3.3, 3.3, 3.3), color = SUGAR, transp = 0.6, mat = "Sand", life = 1.6, cf = CFrame.new(T + UP * 5) })
					S.anim(0.2, function(a)
						local p = T + UP * (5 - 3.4 * a * a)
						if big.Parent then
							big.CFrame = CFrame.new(p)
							dust.CFrame = CFrame.new(p)
						end
					end, function()
						if not u.alive then
							return
						end
						S.show("label", T + UP * 6, { tx = "PLOFF!", c = gold, size = 1.3 })
						S.fx("poof", { c = SUGAR, pos = T + UP, r = 3.5 })
						S.hit(u, T, 3.6, 8 * k, { knock = 16, up = 18, fx = item.fx, bag = w })
						local away = S.ground(T + d * 7) + UP * 1.6
						S.fly(big, big.Position, away, 0.6, 4)
						S.fly(dust, dust.Position, away, 0.6, 4)
						S.fade(big, 0.9)
						S.fade(dust, 0.9)
					end)
				end, "castagnole super")
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.padellaT or -10) < 3 then
				return
			end
			w.padellaT = G.now()
			fry(ps, item, w)
		end,
	}
end
