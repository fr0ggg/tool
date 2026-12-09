-- GOLFISTA (stella R, shoot): i drive ad arco restano. Al primo colpo e poi ogni quattro, sotto i piedi del
-- nemico si allarga un BUNKER di sabbia (il cerchio e' l'avviso): "BUNKER!", e la sabbia lo rallenta. Dietro
-- di lui spunta una mazza gigante che carica lo swing ("CONCENTRAZIONE...") e "SBRAAASH!": colpo dalla
-- sabbia, una nuvola dorata che lo spara in aria. Per finire arriva il rastrello e liscia la sabbia per
-- bene, avanti e indietro: "TUTTO IN ORDINE.", e il bunker sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 205, 140)
	local WOOD = Color3.fromRGB(150, 110, 60)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(200, 200, 210)
		local c = G.fxColor(item.fx, SAND)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local sand = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = SAND, mat = "Sand", life = L })
		local shaft = S.part({ size = Vector3.new(0.3, 6, 0.3), color = c1, mat = "Metal", life = L })
		local head = S.part({ size = Vector3.new(0.9, 0.8, 1.8), color = c1, mat = "Metal", life = L })
		local st = { r = 0.5, ang = math.rad(-20) }
		local H = P + d * 1.5 + side * 3.2 + UP * 6.5
		S.loop(function()
			if not sand.Parent then
				return false
			end
			sand.Size = Vector3.new(0.3, st.r * 2, st.r * 2)
			sand.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			local cf = CFrame.fromMatrix(H, side, UP) * CFrame.Angles(st.ang, 0, 0)
			shaft.CFrame = cf * CFrame.new(0, -3, 0)
			head.CFrame = cf * CFrame.new(0, -6.2, 0.4)
			return true
		end, L)
		S.anim(0.4, function(a)
			st.r = 0.5 + 4 * S.ease.back(a)
		end)
		S.say(P + UP * 5, "BUNKER!", SAND, 0.6)
		S.warn(P, 4, 1.2, c)
		S.seq({
			{ 0.5, function()
				if u.alive then
					S.hit(u, P, 4, 3 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = bag })
				end
				S.say(H, "CONCENTRAZIONE...", c1, 0.6)
				S.anim(0.6, function(a)
					st.ang = math.rad(-20 - 90 * S.ease.out(a))
				end)
			end },
			{ 1.1, function()
				S.anim(0.12, function(a)
					st.ang = math.rad(-110 + 170 * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBRAAASH!", c = SAND, size = 1.3 })
					S.show("props", P + UP, { c = SAND, n = 10, mode = "cube" })
					S.show("smoke", P + UP, { c = SAND, n = 6 })
					S.hit(u, P, 4, 8 * k, { knock = 14, up = 16, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.6, function()
				S.fade(shaft, 0.3)
				S.fade(head, 0.3)
				local stick = S.part({ size = Vector3.new(0.25, 0.25, 5), color = WOOD, life = 1.5 })
				local rake = S.part({ size = Vector3.new(3, 0.4, 0.4), color = WOOD, life = 1.5 })
				S.anim(1.1, function(a)
					local x = math.sin(a * math.pi * 3) * 2.5
					local base = P + d * x + UP * 0.4
					rake.CFrame = CFrame.fromMatrix(base, side, UP)
					local top = base + UP * 2.6 - d * 3.5
					stick.CFrame = CFrame.lookAt((base + top) / 2, top)
				end, function()
					S.say(P + UP * 4, "TUTTO IN ORDINE.", SAND, 0.6)
					S.fade(stick, 0.3)
					S.fade(rake, 0.3)
					S.anim(0.3, function(a)
						st.r = 4.5 * (1 - a) + 0.1
					end)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bunkT or 0) then
				return
			end
			w.bunkT = G.now() + 3.5
			G.after(0.1, function()
				go(ps, item)
			end, "golfista")
		end,
	}
end
