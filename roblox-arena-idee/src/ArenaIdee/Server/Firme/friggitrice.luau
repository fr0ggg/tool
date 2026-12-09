-- FRIGGITRICE (stella J, shoot): gli schizzi d'olio a ventaglio restano. Al primo colpo e poi ogni
-- quattro, sotto il nemico si allarga una pozza d'olio dorato che sfrigola ("SFRIII...", il cerchio
-- d'avviso) e dall'alto scende il CESTELLO gigante della friggitrice con il suo manico lungo. "TUFFO!":
-- si cala attorno al nemico e lo frigge un pochino; poi "SCOLA! SCOLA!" sobbalza su e giu' e alla fine
-- con uno strattone lo lancia fuori croccante, in una pioggia di sale: "DORATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OIL = Color3.fromRGB(240, 175, 40)
	local MESH = Color3.fromRGB(150, 150, 155)
	local HANDLE = Color3.fromRGB(30, 30, 35)

	local function cestello(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or OIL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local R = 3.4
		local L = 3
		local S5 = 5
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.5, 0.5), color = c, mat = "Glass", transp = 0.2, life = L })
		local parts = {
			{ S.part({ size = Vector3.new(S5, 0.2, S5), color = MESH, mat = "DiamondPlate", transp = 0.3, life = L }), CFrame.new(0, 0, 0) },
			{ S.part({ size = Vector3.new(S5, 2.2, 0.15), color = MESH, mat = "Metal", transp = 0.5, life = L }), CFrame.new(0, 1.1, S5 / 2) },
			{ S.part({ size = Vector3.new(S5, 2.2, 0.15), color = MESH, mat = "Metal", transp = 0.5, life = L }), CFrame.new(0, 1.1, -S5 / 2) },
			{ S.part({ size = Vector3.new(0.15, 2.2, S5), color = MESH, mat = "Metal", transp = 0.5, life = L }), CFrame.new(S5 / 2, 1.1, 0) },
			{ S.part({ size = Vector3.new(0.15, 2.2, S5), color = MESH, mat = "Metal", transp = 0.5, life = L }), CFrame.new(-S5 / 2, 1.1, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 6), color = item.colors[1] or HANDLE, life = L }), CFrame.new(0, 2.2, S5 / 2 + 3) },
		}
		-- il manico punta verso di te (la Z del cestello e' verso chi spara)
		local st = { y = 9, tilt = 0, r = 0.3 }
		S.loop(function(dt, t)
			if not (pool.Parent and u.alive) then
				return false
			end
			pool.Size = Vector3.new(0.12, st.r * 2, st.r * 2)
			pool.CFrame = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2)
			local base = S.face(P + UP * st.y, d) * CFrame.Angles(st.tilt, 0, 0)
			for i = 1, #parts do
				parts[i][1].CFrame = base * parts[i][2]
			end
			return t < L
		end, L)
		S.anim(0.4, function(a)
			st.r = 0.3 + (R - 0.3) * S.ease.out(a)
		end)
		S.warn(P, R, 1, c)
		S.show("label", P + UP * 5, { tx = "SFRIII...", c = c, size = 0.9 })
		S.show("sparkle", P + UP * 0.5, { c = c, n = 8, r = R })
		S.seq({
			{ 0.3, function()
				S.anim(0.4, function(a)
					st.y = 9 - 9 * S.ease.inOut(a)
				end)
			end },
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "TUFFO!", c, 0.7)
				S.fx("pop", { c = c, pos = P + UP * 0.5, r = R })
				S.hit(u, P, R, 4 * k, { knock = 0, slow = 1, burn = 1, fx = item.fx, bag = w })
			end },
			{ 1.1, function()
				S.show("label", P + UP * 7, { tx = "SCOLA! SCOLA!", c = MESH, size = 1 })
				S.anim(0.6, function(a)
					st.y = 1 + math.abs(math.sin(a * math.pi * 3)) * 1.2
				end)
				S.warn(P, R, 0.8, c)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.y = 1 + 5 * S.ease.out(a)
					st.tilt = 0.9 * a
				end)
				S.say(P + UP * 8, "DORATO!", Color3.fromRGB(255, 205, 60), 0.9)
				S.show("confetti", P + UP * 6, { c = Color3.fromRGB(255, 255, 255), c2 = Color3.fromRGB(255, 205, 60), n = 12 })
				S.hit(u, P, R + 0.4, 8 * k, { knock = 24, up = 18, fx = item.fx, bag = w })
			end },
			{ 2.5, function()
				for i = 1, #parts do
					if parts[i][1].Parent then
						S.fade(parts[i][1], 0.4)
					end
				end
				if pool.Parent then
					S.fade(pool, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.cestT or -10) < 3 then
				return
			end
			w.cestT = G.now()
			cestello(ps, item, w)
		end,
	}
end
