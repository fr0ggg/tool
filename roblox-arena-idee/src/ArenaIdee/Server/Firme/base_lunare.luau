-- BASE LUNARE (stella L, shield): la cupola pressurizzata protegge te e i tuoi amici come sempre. In piu'
-- dietro al nemico spunta il portello di una CAMERA STAGNA con la sirena rossa che gira: "ATTENZIONE:
-- DEPRESSURIZZAZIONE!". La porta scorre di lato e l'aria risucchia dentro il nemico tra sbuffi di polvere,
-- poi il portello si richiude di colpo e lo risputa fuori lontano: "SFIIIUU... PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(190, 195, 205)
	local RED = Color3.fromRGB(255, 50, 40)
	local DARK = Color3.fromRGB(30, 35, 45)
	local DUST = Color3.fromRGB(210, 210, 200)

	local function airlock(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[2] or METAL
		local c = G.fxColor(item.fx, RED)
		local T = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local D = T + d * 6
		local cf = S.face(D, -d)
		-- il portello: due stipiti, architrave, porta scorrevole, sirena
		local parts = {
			S.part({ size = Vector3.new(1, 7, 1.2), cf = cf * CFrame.new(-2.6, 3.5, 0), color = cM, mat = "DiamondPlate", life = 2.9 }),
			S.part({ size = Vector3.new(1, 7, 1.2), cf = cf * CFrame.new(2.6, 3.5, 0), color = cM, mat = "DiamondPlate", life = 2.9 }),
			S.part({ size = Vector3.new(6.2, 1, 1.2), cf = cf * CFrame.new(0, 7.3, 0), color = cM, mat = "DiamondPlate", life = 2.9 }),
			S.part({ size = Vector3.new(4.2, 6.4, 0.3), cf = cf * CFrame.new(0, 0, 0.6), color = DARK, mat = "Glass", transp = 0.3, life = 2.9 }),
		}
		local door = S.part({ size = Vector3.new(4.2, 6.4, 0.5), color = cM, mat = "Metal", life = 2.9 })
		local siren = S.part({ size = Vector3.new(0.4, 0.4, 2.2), color = c, neon = true, life = 2.9 })
		local st = { open = 0 }
		S.loop(function(dt, tt)
			if not door.Parent then
				return false
			end
			door.CFrame = cf * CFrame.new(st.open * 4.3, 3.3, -0.1)
			if siren.Parent then
				siren.CFrame = cf * CFrame.new(0, 8.2, 0) * CFrame.Angles(0, tt * 9, 0)
			end
			return u.alive
		end, 2.9)
		S.fx("build", { c = cM, pos = D, r = 3 })
		S.say(D + UP * 9.5, "ATTENZIONE: DEPRESSURIZZAZIONE!", c, 1)
		S.warn(T, 6, 0.9, c)
		S.show("ring", T + UP * 0.2, { c = c, r = 6, dur = 0.9 })
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.open = a
				end)
				S.show("label", D + UP * 5, { tx = "SFIIIUU...", c = DUST, size = 1 })
				S.warn(D, 5, 0.65, c)
				S.hit(u, T, 6, 3 * k, { knock = 1, slow = 1, fx = item.fx, bag = bag })
				-- il risucchio verso il portello
				for n = 0, 2 do
					G.after(n * 0.18, function()
						if not u.alive then
							return
						end
						local list = S.targets(u.team, T, 7)
						for i = 1, #list do
							local tg = list[i].u
							if tg.alive then
								G.knock(tg, G.flatDir(G.pos(tg), D) * 24 + UP * 6)
							end
						end
					end, "base lunare risucchio")
				end
				S.show("smoke", T + UP, { c = DUST, n = 6, r = 3 })
				S.show("props", T + UP, { mode = "ball", c = DUST, n = 6, size = 0.3 })
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.open = 1 - a
				end)
				S.show("label", D + UP * 6, { tx = "PLOF!", c = cM, size = 1.4 })
				S.shake(D, 0.6)
				S.fx("blast", { c = DUST, pos = D + UP * 2, r = 5 })
				S.hit(u, D, 5, 9 * k, { knock = 42, up = 16, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for i = 1, #parts do
					if parts[i].Parent then
						S.fade(parts[i], 0.4)
					end
				end
				if door.Parent then
					S.fade(door, 0.4)
					S.fade(siren, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			airlock(ps, item)
		end,
	}
end
