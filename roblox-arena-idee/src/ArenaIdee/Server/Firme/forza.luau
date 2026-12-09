-- FORZA (stella T, buff): muscoli gonfi e colpi molto piu' forti, come sempre. In piu' accanto a te compare il
-- BARATTOLO DI CETRIOLINI che nessuno riesce ad aprire: trema tutto, "NNNGH... NIENTE!". "DAMMI QUA.": una mano
-- gigante afferra il coperchio e con un solo giro, "CRAC!", lo fa schizzare via come un frisbee dritto sul nemico
-- (il cerchio e' l'avviso): "TONK!". Dal barattolo aperto saltano fuori tre cetriolini che gli rimbalzano
-- addosso uno dopo l'altro, "BOING! BOING! BOING!". "BASTAVA UN PO' DI FORZA."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 245)
	local RED = Color3.fromRGB(210, 45, 45)
	local PICKLE = Color3.fromRGB(110, 160, 60)
	local SKIN = Color3.fromRGB(240, 190, 150)

	local function jar(ps, item)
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
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local d0 = S.dir(u, ps.aim)
		local side = Vector3.new(-d0.Z, 0, d0.X)
		local J = S.ground(G.pos(u) + side * 4 + d0 * 2)
		local L = 3.4
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 2.6, 2.6), color = GLASS, mat = "Glass", transp = 0.45, life = L, cf = CFrame.new(J + UP * 1.7) * CFrame.Angles(0, 0, math.pi / 2) })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.8, 2.8), color = cR, mat = "Metal", life = L, cf = CFrame.new(J + UP * 3.6) * CFrame.Angles(0, 0, math.pi / 2) })
		local pk = {}
		for i = 1, 3 do
			pk[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 2, 0.7), color = PICKLE, mat = "SmoothPlastic", life = L, cf = CFrame.new(J + UP * 1.6 + side * (i - 2) * 0.7) })
		end
		local hand = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.4, 2.6), color = SKIN, life = 1.2, cf = CFrame.new(J + UP * 9) })
		S.say(glass, "NNNGH... NIENTE!", Color3.fromRGB(255, 255, 255), 0.7)
		-- il barattolo trema: nessuno riesce ad aprirlo
		S.anim(0.6, function(a)
			if glass.Parent then
				local wob = math.sin(a * 40) * 0.12
				glass.CFrame = CFrame.new(J + UP * 1.7) * CFrame.Angles(wob, 0, math.pi / 2)
			end
		end)
		local P
		S.seq({
			{ 0.4, function()
				if u.alive then
					S.say(u.model, "DAMMI QUA.", cR, 0.6)
				end
				-- la mano gigante scende sul coperchio
				S.anim(0.3, function(a)
					if hand.Parent then
						hand.CFrame = CFrame.new(J + UP * (9 - 4.8 * a))
					end
				end)
				if e.alive then
					P = S.ground(G.pos(e))
					S.warn(P, 3.5, 0.95, c)
				end
			end },
			{ 0.8, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", J + UP * 6, { tx = "CRAC!", c = cR, size = 1 })
				S.anim(0.2, function(a)
					if hand.Parent then
						hand.CFrame = CFrame.new(J + UP * 4.2) * CFrame.Angles(0, a * 2.5, 0)
					end
				end, function()
					S.fade(hand, 0.3)
				end)
				-- il coperchio parte come un frisbee
				local from = J + UP * 3.6
				S.anim(0.55, function(a)
					if lid.Parent then
						local p = from:Lerp(P + UP * 2.5, a) + UP * math.sin(a * math.pi) * 1.5
						lid.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 25, math.pi / 2)
					end
				end)
			end },
			{ 1.35, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONK!", c = c, size = 1.2 })
				S.fx("pop", { c = cR, pos = P + UP * 2, r = 2.5 })
				S.hit(u, P, 3.5, 7 * k, { knock = 20, stun = 0.4, fx = item.fx, bag = bag })
				S.fly(lid, lid.Position, S.ground(P + G.flatDir(J, P) * 6) + UP * 0.3, 0.5, 3)
				S.warn(P, 3.5, 1.2, c)
			end },
			{ 1.5, function()
				if not P then
					return
				end
				for i = 1, 3 do
					G.after((i - 1) * 0.2, function()
						if not (u.alive and pk[i].Parent) then
							return
						end
						S.fly(pk[i], pk[i].Position, P + UP * 1.5, 0.6, 6, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * (5 + i * 0.6), { tx = "BOING!", c = PICKLE, size = 0.9 })
							S.hit(u, P, 3.5, 2.5 * k, { knock = 6 + i * 4, up = 6, fx = item.fx, bag = bag })
							S.fly(pk[i], pk[i].Position, S.ground(P + side * (i - 2) * 3) + UP * 0.4, 0.4, 3)
							S.fade(pk[i], 0.8)
						end, 2)
					end, "forza cetriolino")
				end
			end },
			{ 2.7, function()
				if u.alive then
					S.say(u.model, "BASTAVA UN PO' DI FORZA.", cR, 0.8)
				end
				S.fade(glass, 0.4)
				S.fade(lid, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			jar(ps, item)
		end,
	}
end
