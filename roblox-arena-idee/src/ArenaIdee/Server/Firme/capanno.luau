-- CAPANNO (stella S, build): il capanno degli attrezzi da cui spari dalla finestrella resta. In piu' di fianco
-- al nemico spunta da terra un secondo capanno, vecchio e scricchiolante, con due finestrelle che sembrano occhi...
-- e RESPIRA! Fa un gran respiro, "HHHHHH...", le pareti si gonfiano come guance e le porte tremano (la striscia
-- accesa davanti alle porte e' l'avviso). Poi spalanca le porte e "FIUUUUH!": soffia fuori un ventaccio pieno
-- di foglie secche, bustine di semi e polvere che spazza via chi c'e' davanti. Alla fine si sgonfia tutto,
-- sbuffa "UFF... CHE FATICA." e torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 65)
	local GREEN = Color3.fromRGB(50, 95, 60)
	local GLASS = Color3.fromRGB(170, 210, 230)
	local DUST = Color3.fromRGB(205, 185, 140)
	local BITS = { Color3.fromRGB(200, 120, 40), Color3.fromRGB(230, 200, 60), Color3.fromRGB(250, 250, 245), Color3.fromRGB(150, 90, 40) }

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cG = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, DUST)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 7
		local f = side * -1
		local L = 3.6
		local walls = S.part({ size = Vector3.new(4, 4, 4), color = cW, mat = "WoodPlanks", life = L })
		local roofA = S.part({ size = Vector3.new(3, 0.3, 4.8), color = cG, mat = "Wood", life = L })
		local roofB = S.part({ size = Vector3.new(3, 0.3, 4.8), color = cG, mat = "Wood", life = L })
		local eyeA = S.part({ size = Vector3.new(0.9, 0.9, 0.1), color = GLASS, mat = "Glass", life = L })
		local eyeB = S.part({ size = Vector3.new(0.9, 0.9, 0.1), color = GLASS, mat = "Glass", life = L })
		local doorA = S.part({ size = Vector3.new(1.2, 2.2, 0.15), color = cG, mat = "Wood", life = L })
		local doorB = S.part({ size = Vector3.new(1.2, 2.2, 0.15), color = cG, mat = "Wood", life = L })
		-- y = salita da terra, puff = gonfiore delle pareti, door = apertura porte (0..1), rattle = porte che tremano
		local st = { y = -5, puff = 1, door = 0, rattle = 0 }
		S.loop(function(dt, t)
			if not walls.Parent then
				return false
			end
			local p = st.puff
			local F = S.face(Q + UP * st.y, f)
			walls.Size = Vector3.new(4 * p, 4, 4 * p)
			walls.CFrame = F * CFrame.new(0, 2, 0)
			roofA.CFrame = F * CFrame.new(-1.05 * p, 4.45, 0) * CFrame.Angles(0, 0, 0.55)
			roofB.CFrame = F * CFrame.new(1.05 * p, 4.45, 0) * CFrame.Angles(0, 0, -0.55)
			local blink = (math.sin(t * 2.3) > 0.97) and 0.15 or 0.9
			eyeA.Size = Vector3.new(0.9, blink, 0.1)
			eyeB.Size = Vector3.new(0.9, blink, 0.1)
			eyeA.CFrame = F * CFrame.new(-0.9, 3.1, -2 * p - 0.06)
			eyeB.CFrame = F * CFrame.new(0.9, 3.1, -2 * p - 0.06)
			local r = math.sin(t * 40) * 0.08 * st.rattle
			local ang = st.door * 1.9
			doorA.CFrame = F * CFrame.new(-1.2, 1.1, -2 * p - 0.1) * CFrame.Angles(0, ang + r, 0) * CFrame.new(0.6, 0, 0)
			doorB.CFrame = F * CFrame.new(1.2, 1.1, -2 * p - 0.1) * CFrame.Angles(0, -ang - r, 0) * CFrame.new(-0.6, 0, 0)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = -5 * (1 - S.ease.out(a))
		end, function()
			S.fx("uproot", { pos = Q, r = 3 })
		end)
		local D = Q + f * 2.3
		S.seq({
			{ 0.45, function()
				S.say(Q + UP * 6, "HHHHHH...", cG, 0.9)
				st.rattle = 1
				S.anim(1.1, function(a)
					st.puff = 1 + 0.3 * S.ease.inOut(a)
				end)
			end },
			{ 0.6, function()
				local mid = D + f * 7
				S.part({ size = Vector3.new(5, 0.12, 14), cf = CFrame.lookAt(mid + UP * 0.08, mid + f + UP * 0.08), color = c, neon = true, transp = 0.55, life = 1.1 })
				S.warn(P, 3.5, 1.05, c)
			end },
			{ 1.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.rattle = 0
				S.anim(0.15, function(a)
					st.door = S.ease.out(a)
				end)
				S.anim(0.5, function(a)
					st.puff = 1.3 - 0.4 * a
				end)
				S.show("label", D + UP * 5, { tx = "FIUUUUH!", c = cW, size = 1.4 })
				S.fx("cone", { c = DUST, dir = f, from = D + UP * 1.5, range = 14 })
				S.show("smoke", D + f * 4 + UP, { c = DUST, n = 6 })
				for i = 1, 6 do
					local bit = S.part({ size = Vector3.new(0.8, 0.08, (i % 2 == 0) and 1.1 or 0.6), color = BITS[(i % 4) + 1], life = 1.4 })
					local to = D + f * (12 + i) + side * ((i - 3.5) * 1.2) + UP * (1 + i % 3)
					S.fly(bit, D + UP * 1.5, to, 0.6, 1.5, function()
						S.fade(bit, 0.3)
					end, 2)
				end
				S.line(u, D + UP * 1.5, D + f * 14 + UP * 1.5, 2.5, 9 * k, { knock = 40, up = 10, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				st.door = 0
				S.say(Q + UP * 6, "UFF... CHE FATICA.", cW, 0.8)
			end },
			{ 3.0, function()
				S.anim(0.4, function(a)
					st.y = -5 * a
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "capanno")
		end,
	}
end
