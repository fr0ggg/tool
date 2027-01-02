-- RAGGIO INGRANDITORE (stella H, buff): diventi un gigante come sempre. In piu' la pistola a raggi resta a
-- fluttuare accanto a te e mira un sassolino ai piedi del nemico: "ZIP!", il sasso cresce e spinge via chi
-- ha vicino; "ZIIP!", cresce ancora (il cerchio d'avviso si allarga ogni volta). Al terzo raggio diventa un
-- macigno troppo grosso, trema "TROPPO GRANDE!" e scoppia in mille pietre: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAY = Color3.fromRGB(255, 150, 40)
	local STONE = Color3.fromRGB(130, 125, 115)
	local METAL = Color3.fromRGB(170, 175, 185)

	local function grow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or RAY)
		local body = S.part({ size = Vector3.new(1, 1.2, 2), color = item.colors[1] or RAY, life = 3.4 })
		local barrel = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.6, 0.6), color = item.colors[2] or METAL, mat = "Metal", life = 3.4 })
		local dish = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = item.colors[2] or METAL, mat = "Metal", life = 3.4 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = 3.4 })
		local st = { P = nil, kick = 0 }
		local function tipPos()
			return tip.Position
		end
		S.loop(function(dt, t)
			if not (u.alive and u.root and body.Parent) then
				return false
			end
			local hand = u.root.Position + u.root.CFrame.RightVector * 4 + UP * (4 + math.sin(t * 4) * 0.3)
			local look = st.P and (st.P - hand).Unit or u.root.CFrame.LookVector
			local cf = CFrame.lookAt(hand, hand + look) * CFrame.new(0, 0, st.kick)
			body.CFrame = cf
			barrel.CFrame = cf * CFrame.new(0, 0.1, -1.6) * CFrame.Angles(0, math.rad(90), 0)
			dish.CFrame = cf * CFrame.new(0, 0.1, -2.5) * CFrame.Angles(0, math.rad(90), 0)
			tip.CFrame = cf * CFrame.new(0, 0.1, -2.9)
			return t < 3.3
		end, 3.4)
		S.say(u.model, "PIU' GRANDE!", c, 0.8)
		local rock = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = STONE, mat = "Slate", life = 3.2, cf = CFrame.new(G.pos(u) - UP * 30) })
		local R = 0.3
		local function setR(r)
			R = r
			if rock.Parent and st.P then
				rock.Size = Vector3.new(r * 2, r * 2, r * 2)
				rock.CFrame = CFrame.new(st.P + UP * r)
			end
		end
		local function zap(r, dmg, word, nextR)
			if not (u.alive and st.P and rock.Parent) then
				return
			end
			S.show("beamto", st.P + UP * R, { from = tipPos(), c = c, size = 0.6, dur = 0.4 })
			S.anim(0.1, function(a)
				st.kick = 0.6 * (1 - a)
			end)
			S.show("label", st.P + UP * (r * 2 + 3), { tx = word, c = c, size = 0.8 + r * 0.08 })
			local r0 = R
			S.anim(0.22, function(a)
				setR(r0 + (r - r0) * S.ease.back(a))
			end)
			S.hit(u, st.P, r + 0.5, dmg, { knock = 30, fx = item.fx, bag = bag })
			if nextR then
				S.warn(st.P, nextR + 0.5, 0.65, c)
			end
		end
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				st.P = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
				setR(0.3)
				S.warn(st.P, 2.5, 0.6, c)
			end },
			{ 0.9, function() zap(2, 2 * k, "ZIP!", 3.5) end },
			{ 1.55, function() zap(3.5, 3 * k, "ZIIP!", 5.5) end },
			{ 2.2, function()
				if not (u.alive and st.P and rock.Parent) then
					return
				end
				S.show("beamto", st.P + UP * R, { from = tipPos(), c = c, size = 0.8, dur = 0.4 })
				local P = st.P
				S.anim(0.3, function(a)
					setR(3.5 + 1.5 * a)
					if rock.Parent then
						rock.CFrame = rock.CFrame * CFrame.new(math.sin(a * 40) * 0.25, 0, 0)
					end
				end, function()
					if not u.alive then
						return
					end
					S.say(P + UP * 11, "TROPPO GRANDE!", c, 0.6)
					S.show("label", P + UP * 7, { tx = "CRAC!", c = Color3.new(1, 1, 1), size = 1.4 })
					S.show("props", P + UP * 3, { c = STONE, c2 = c, n = 16, mode = "wedge" })
					S.fx("quake", { pos = P, r = 6 })
					S.shake(P, 1.2)
					S.hit(u, P, 6, 8 * k, { knock = 35, up = 22, fx = item.fx, bag = bag })
					S.remove(rock)
					for _, p in ipairs({ body, barrel, dish, tip }) do
						S.fade(p, 0.5)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			grow(ps, item)
		end,
	}
end
