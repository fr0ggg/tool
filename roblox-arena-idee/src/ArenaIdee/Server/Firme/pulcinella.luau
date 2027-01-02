-- PULCINELLA (stella I, melee): il batocchio che fa CLAC resta. Al primo colpo e poi ogni terzo accanto al
-- nemico compare la PENTOLA DEI MACCHERONI sul fuoco: "BLUB... BLUB...", il coperchio balla. "POP!":
-- il coperchio salta e i maccheroni volano fuori a fontana e piovono sul nemico (cerchio d'avviso),
-- appiccicosi e lenti da scrollarsi di dosso. Poi sopra di lui si alza un batocchio gigante a due
-- stecche e cala giu': "CLAC!", stordito. "CHE FAME!", e la pentola si rovescia vuota.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POT = Color3.fromRGB(70, 70, 78)
	local PASTA = Color3.fromRGB(250, 215, 110)
	local WOOD = Color3.fromRGB(175, 125, 70)
	local WHITE = Color3.fromRGB(250, 250, 245)

	local function macaroni(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PASTA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + side * 4)
		local pot = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 3, 3), color = POT, mat = "Metal", life = 3.2,
			cf = CFrame.new(Q + UP * 1.6) * CFrame.Angles(0, 0, math.pi / 2) })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.1, 3.1), color = POT, mat = "Metal", life = 3.2,
			cf = CFrame.new(Q + UP * 2.95) * CFrame.Angles(0, 0, math.pi / 2) })
		S.part({ shape = "Ball", size = Vector3.new(2.6, 0.8, 2.6), color = Color3.fromRGB(255, 120, 30), neon = true, transp = 0.3, life = 2.4, cf = CFrame.new(Q + UP * 0.3) })
		S.fx("spawn", { c = WHITE, pos = Q, r = 2 })
		S.say(Q + UP * 5, "BLUB... BLUB...", WHITE, 0.9)
		S.show("smoke", Q + UP * 3.5, { c = WHITE, n = 5, r = 1 })
		S.anim(0.7, function(a)
			if lid.Parent then
				lid.CFrame = CFrame.new(Q + UP * (2.95 + math.abs(math.sin(a * 18)) * 0.5)) * CFrame.Angles(math.sin(a * 23) * 0.15, 0, math.pi / 2)
			end
		end)
		S.seq({
			{ 0.6, function()
				if u.alive then
					S.warn(P, 3.6, 0.65, c)
				end
			end },
			{ 0.75, function()
				if not (u.alive and lid.Parent) then
					return
				end
				S.show("label", Q + UP * 5, { tx = "POP!", c = WHITE, size = 0.9 })
				S.fly(lid, lid.Position, S.ground(Q - side * 3) + UP * 0.2, 0.5, 5, nil, 2)
				for i = 1, 8 do
					local m = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.35, 0.35), color = item.colors[2] or PASTA, life = 2.2 })
					local ang = i * 0.785
					local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1 + (i % 3))) + UP * 0.2
					S.fly(m, Q + UP * 3, to, 0.5 + (i % 3) * 0.03, 6, nil, 1 + i % 2)
				end
			end },
			{ 1.27, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "MACCHERONI!", c = c, size = 1 })
				S.hit(u, P, 3.6, 3 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = w })
			end },
		})
		-- il batocchio gigante a due stecche
		local pivot = P - d * 6.5 + UP * 1
		local slatA = S.part({ size = Vector3.new(1.5, 0.3, 7), color = item.colors[3] or WOOD, mat = "Wood", transp = 1, life = 3.2 })
		local slatB = S.part({ size = Vector3.new(1.5, 0.3, 7), color = item.colors[3] or WOOD, mat = "Wood", transp = 1, life = 3.2 })
		local grip = S.part({ size = Vector3.new(0.6, 0.6, 2.2), color = Color3.fromRGB(40, 35, 35), transp = 1, life = 3.2 })
		local function bat(th, gap)
			local dirv = d * math.cos(th) + UP * math.sin(th)
			local cf = CFrame.lookAt(pivot, pivot + dirv)
			slatA.CFrame = cf * CFrame.new(0, gap, -6.5)
			slatB.CFrame = cf * CFrame.new(0, -gap, -6.5)
			grip.CFrame = cf * CFrame.new(0, 0, -0.1)
		end
		S.seq({
			{ 1.4, function()
				if not (u.alive and slatA.Parent) then
					return
				end
				slatA.Transparency = 0
				slatB.Transparency = 0
				grip.Transparency = 0
				S.warn(P, 3.2, 0.75, WHITE)
				S.anim(0.5, function(a)
					bat(1.35 * S.ease.back(a), 0.35)
				end)
			end },
			{ 2.15, function()
				if not (u.alive and slatA.Parent) then
					return
				end
				S.anim(0.14, function(a)
					bat(1.35 * (1 - a), 0.35 - 0.2 * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CLAC!", c = WHITE, size = 1.4 })
					S.shake(P, 0.8)
					S.hit(u, P, 3.2, 8 * k, { knock = 18, stun = 0.8, fx = item.fx, bag = w })
					S.say(Q + UP * 4, "CHE FAME!", c, 0.8)
					if pot.Parent then
						S.anim(0.3, function(a)
							if pot.Parent then
								pot.CFrame = CFrame.new(Q + UP * (1.6 - 0.4 * a)) * CFrame.Angles(a * 1.5, 0, math.pi / 2)
							end
						end)
						S.fade(pot, 0.8)
					end
					S.fade(slatA, 0.6)
					S.fade(slatB, 0.6)
					S.fade(grip, 0.6)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.pentolaT or -10) < 2.8 then
				return
			end
			w.pentolaT = G.now()
			macaroni(ps, item, w)
		end,
	}
end
