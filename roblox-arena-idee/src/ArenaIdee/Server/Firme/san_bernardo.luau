-- SAN BERNARDO (stella H, buff): la botticella che ti rimette in piedi resta. In piu' il cagnone resta
-- accanto a te e fa il SOCCORSO AL CONTRARIO: annusa il nemico ("SNIFF SNIFF..."), scava come un matto e
-- gli tira addosso palle di neve finche' non e' SEPOLTO in un mucchio bianco (cerchio = avviso, resta
-- congelato). Poi corre li', abbaia "TI SALVO IO!" e lo tira fuori di colpo: il mucchio esplode e lui vola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(150, 210, 255)
	local BARREL = Color3.fromRGB(140, 90, 45)

	local function rescue(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, ICE)
		local look = u.root.CFrame.LookVector
		look = Vector3.new(look.X, 0, look.Z)
		look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, -1)
		local side = Vector3.new(-look.Z, 0, look.X)
		local dogPos = S.ground(G.pos(u) + side * 3.5)
		local dog = S.model(item, { height = 3.2 })
		S.remove(dog, 4)
		local barrel = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.9, 0.9), color = BARREL, mat = "Wood", life = 4 })
		local function put(p, dir)
			if dog.Parent then
				S.place(dog, S.face(p, dir))
				barrel.CFrame = S.face(p + UP * 1.6 + dir * 1.2, dir)
			end
		end
		put(dogPos, look)
		S.fx("poof", { pos = dogPos, r = 2, c = SNOW })
		S.say(dog, "WOOF! SOCCORSO!", Color3.fromRGB(255, 240, 200), 0.9)
		local e = S.enemy(u, 50)
		if not e then
			S.fade(dog, 0.8)
			S.fade(barrel, 0.8)
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(dogPos, P)
		S.seq({
			{ 0.25, function()
				put(dogPos, d)
				S.say(dog, "SNIFF SNIFF...", SNOW, 0.6)
				S.show("glyphs", dogPos + UP * 3, { tx = "?", c = SNOW, n = 3 })
				S.warn(P, 3.5, 0.85, c)
			end },
			-- scava e tira la neve
			{ 0.45, function()
				if not dog.Parent then
					return
				end
				S.say(dog, "SCAVA SCAVA!", SNOW, 0.7)
				S.pose(dog, "LegFL", CFrame.Angles(math.rad(-50), 0, 0), 0.1)
				S.pose(dog, "LegFR", CFrame.Angles(math.rad(50), 0, 0), 0.1)
				for i = 1, 3 do
					G.after((i - 1) * 0.12, function()
						local ball = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = SNOW, mat = "Snow", life = 0.9 })
						S.fly(ball, dogPos + UP, P + Vector3.new(math.cos(i * 2), 1, math.sin(i * 2)), 0.45, 5)
						S.show("props", dogPos, { mode = "ball", c = SNOW, n = 3, size = 0.3 })
					end, "san bernardo neve")
				end
			end },
			{ 1.1, function()
				S.pose(dog, "LegFL", CFrame.new(), 0.1)
				S.pose(dog, "LegFR", CFrame.new(), 0.1)
				if not u.alive then
					return
				end
				local mound = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SNOW, mat = "Snow", life = 1.6, cf = CFrame.new(P) })
				S.anim(0.2, function(a)
					if mound.Parent then
						mound.Size = Vector3.new(1, 1, 1) * (1 + 5 * a)
					end
				end)
				S.show("label", P + UP * 6, { tx = "SEPOLTO!", c = c, size = 1.1 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, freeze = 1.1, fx = item.fx, bag = bag })
				-- corre a salvarlo
				local to = P - d * 3.5
				S.anim(0.4, function(a)
					put(S.ground(dogPos:Lerp(to, a)), d)
				end)
				G.after(1.1, function()
					S.show("props", P + UP * 2, { mode = "ball", c = SNOW, n = 10, size = 0.5 })
					S.fade(mound, 0.2)
				end, "san bernardo mucchio")
			end },
			{ 1.55, function()
				if u.alive then
					S.say(dog, "TI SALVO IO!", Color3.fromRGB(255, 240, 200), 0.7)
					S.warn(P, 4, 0.65, SNOW)
				end
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SALVATO!", c = SNOW, size = 1.3 })
				S.fx("nova", { c = SNOW, pos = P + UP, r = 4 })
				S.hit(u, P, 4, 8 * k, { knock = 45, up = 30, fx = item.fx, bag = bag })
				S.fade(dog, 0.7)
				S.fade(barrel, 0.7)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rescue(ps, item)
		end,
	}
end
