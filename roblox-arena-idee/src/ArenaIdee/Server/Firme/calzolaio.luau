-- CALZOLAIO (stella K, shoot): la raffica di chiodini resta. Al primo colpo e poi ogni quattro attorno
-- al nemico si disegna per terra la sagoma di una SUOLA, puntinata di chiodini (l'avviso). Dall'alto cala
-- una suola di cuoio gigante, "PLAF!", e il martelletto del calzolaio la inchioda per bene: "TOC! TOC!
-- TOC!", un colpo ogni volta che si alza. Alla fine il nemico resta incollato li': "RISUOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(120, 70, 35)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local NAIL = Color3.fromRGB(200, 200, 210)

	local function resole(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cL = item.colors[1] or LEATHER
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 170, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local face = S.face(P, d)
		local T = 3.3
		-- la sagoma puntinata: un ovale di chiodini
		for i = 1, 10 do
			local a = i * math.pi * 2 / 10
			local q = (face * CFrame.new(math.cos(a) * 3, 0.1, math.sin(a) * 5)).Position
			S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.5, 0.5), color = NAIL, mat = "Metal", life = 3,
				cf = CFrame.new(q) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		S.warn(P, 3.6, 1.0, c)
		S.say(P + UP * 6, "UNA SUOLA NUOVA!", c, 0.9)
		local st = { y = 18, hy = 6, hz = 0 }
		local front = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6, 6), color = cL, mat = "Fabric", life = T })
		local heel = S.part({ size = Vector3.new(4.4, 0.8, 3.2), color = cL:Lerp(Color3.new(0, 0, 0), 0.3), mat = "Fabric", life = T })
		local handle = S.part({ size = Vector3.new(0.5, 0.5, 6), color = WOOD, mat = "Wood", life = T })
		local hhead = S.part({ size = Vector3.new(1.4, 1.4, 2.4), color = Color3.fromRGB(80, 80, 85), mat = "Metal", life = T })
		S.loop(function(dt, t)
			if not front.Parent then
				return false
			end
			local cf = face * CFrame.new(0, st.y, 0)
			front.CFrame = cf * CFrame.new(0, 0.3, -1.6) * CFrame.Angles(0, 0, math.pi / 2)
			heel.CFrame = cf * CFrame.new(0, 0.4, 3)
			local hp = (face * CFrame.new(1.2, st.hy, st.hz)).Position
			local hc = CFrame.lookAt(hp, hp + d)
			hhead.CFrame = hc * CFrame.Angles(math.pi / 2, 0, 0)
			handle.CFrame = hc * CFrame.new(3, 0.3, 0) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, T)
		S.anim(1.0, function(a)
			st.y = 18 - 17.6 * a * a
		end, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 4, { tx = "PLAF!", c = cL, size = 1.1 })
			S.fx("thud", { pos = P, r = 4 })
			S.hit(u, P, 3.6, 5 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = w })
			S.warn(P, 3.2, 1.6, c)
		end)
		local zs = { -2.5, 2.5, 0 }
		for i = 1, 3 do
			G.after(1.1 + (i - 1) * 0.5, function()
				st.hz = zs[i]
				S.anim(0.35, function(a)
					st.hy = 1.4 + 4 * S.ease.out(a)
				end, function()
					S.anim(0.1, function(a)
						st.hy = 5.4 - 4.4 * a
					end, function()
						if not u.alive then
							return
						end
						local q = (face * CFrame.new(0, 0, zs[i])).Position
						S.show("label", q + UP * 4, { tx = "TOC!", c = c, size = 0.7 + i * 0.15 })
						S.show("sparkle", q + UP, { c = NAIL, n = 5 })
						local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 2, stun = 0.2, fx = item.fx, bag = w })
						if i == 3 and list then
							for _, o in ipairs(list) do
								S.status(o.u, "glue", 1.2)
							end
							S.say(P + UP * 7, "RISUOLATO!", c, 0.9)
						end
					end)
				end)
			end, "calzolaio martello")
		end
		G.after(2.8, function()
			for _, p in ipairs({ front, heel, handle, hhead }) do
				S.fade(p, 0.4)
			end
		end, "calzolaio fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			resole(ps, item, w)
		end,
	}
end
