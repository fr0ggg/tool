-- TIMONE (stella G, mischia): il timone colpisce girando come sempre. Al primo colpo e poi ogni tre, sopra
-- il nemico compare un timone fantasma che gira da solo: "BARRA A DRITTA!". Il nemico viene GOVERNATO come
-- una barca e scivola di lato, mentre accanto a lui spunta da terra uno scoglio (cerchio d'avviso).
-- "SCOGLIO!": ci sbatte contro, e il capitano esclama "OPS... TERRA IN VISTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(130, 85, 45)
	local ROCK = Color3.fromRGB(110, 110, 120)

	local function steer(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = S.enemy(u, 25)
		if not foe then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(205, 150, 60))
		local cw = item.colors[1] or WOOD
		local P = S.ground(G.pos(foe))
		local face = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-face.Z, 0, face.X)
		if math.random() < 0.5 then
			side = -side
		end
		local R = P + side * 3.5
		S.warn(R, 4.5, 1, c)
		S.say(u.model, "BARRA A DRITTA!", c, 0.9)
		-- il timone fantasma sopra il nemico: cerchio, due raggi incrociati e il mozzo
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 5, 5), color = cw, transp = 0.45, life = 1.8 })
		local bar1 = S.part({ size = Vector3.new(0.35, 6.4, 0.35), color = cw, life = 1.8 })
		local bar2 = S.part({ size = Vector3.new(0.35, 6.4, 0.35), color = cw, life = 1.8 })
		local hub = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = c, neon = true, life = 1.8 })
		local rock = S.part({ shape = "Ball", size = Vector3.new(4, 3.4, 4), color = ROCK, mat = "Slate", life = 2.6 })
		S.anim(1, function(a, dt)
			local top = (foe.alive and G.pos(foe) or P) + UP * 5.5
			local cf = CFrame.lookAt(top, top + face) * CFrame.Angles(0, 0, a * 9)
			if rim.Parent then
				rim.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				bar1.CFrame = cf
				bar2.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				hub.CFrame = cf
				rock.CFrame = CFrame.new(R + UP * (-2 + 3.2 * S.ease.out(a)))
			end
			-- il nemico scivola di lato verso lo scoglio, come una barca governata
			if foe.alive then
				local d = R - G.pos(foe)
				d = Vector3.new(d.X, 0, d.Z)
				if d.Magnitude > 1.5 then
					G.pull(foe, d.Unit * math.min(d.Magnitude - 1.5, 5 * dt))
				end
			end
		end)
		S.seq({ { 1, function()
			S.fade(rim, 0.3)
			S.fade(bar1, 0.3)
			S.fade(bar2, 0.3)
			S.fade(hub, 0.3)
			if not u.alive then
				return
			end
			S.fx("thud", { pos = R, r = 3 })
			S.show("label", R + UP * 5, { tx = "SCOGLIO!", c = c })
			S.show("props", R + UP * 2, { c = ROCK, n = 5, mode = "cube" })
			local n = S.hit(u, R, 4.5, 12 * k, { knock = 35, up = 12, stun = 0.6, fx = item.fx, bag = w })
			if n > 0 then
				S.say(u.model, "OPS... TERRA IN VISTA!", c, 1)
			end
			G.after(0.8, function()
				S.fade(rock, 0.6)
			end, "timone scoglio")
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			steer(ps, item, w)
		end,
	}
end
