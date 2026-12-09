-- SCUDO DI CORTECCIA (stella M, shield): ti avvolgi di corteccia dura come sempre. In piu' nella tua corteccia
-- spunta un rubinetto di legno con un secchiello appeso, come sugli alberi della linfa dolce: "GLUG... GLUG...",
-- lo sciroppo dorato gocciola dentro. Quando e' pieno, "PRONTO!", il secchiello vola ad arco sul nemico (il
-- cerchio e' l'avviso) e gli si rovescia in testa: "SPLAT!", tutto appiccicoso e col secchio come cappello.
-- Il secchio trema... e salta via con un "PLONK!" che lo fa sobbalzare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(130, 85, 50)
	local SYRUP = Color3.fromRGB(215, 140, 40)
	local PAIL = Color3.fromRGB(170, 175, 185)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	local function tap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, SYRUP)
		local spigot = S.part({ size = Vector3.new(0.4, 0.4, 1.2), color = cW, mat = "Wood", life = 3.4 })
		local pail = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 1.3, 1.3), color = PAIL, mat = "Metal", life = 3.4 })
		local fill = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.1, 1.1), color = c, life = 3.4, transp = 1 })
		local st = { follow = true, lvl = 0 }
		local function front()
			local cf = u.root.CFrame
			local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
			if look.Magnitude < 0.1 then
				look = Vector3.new(0, 0, -1)
			end
			return u.root.Position + look.Unit * 2 + cf.RightVector * 0.8, look.Unit
		end
		S.loop(function()
			if not (u.alive and u.root and spigot.Parent) then
				S.remove(spigot)
				S.remove(pail)
				S.remove(fill)
				return false
			end
			local p, look = front()
			spigot.CFrame = S.face(p + UP * 0.5, look)
			if st.follow then
				pail.CFrame = CFrame.new(p + look * 0.5 - UP * 0.6) * ROT
				fill.CFrame = CFrame.new(p + look * 0.5 - UP * (1.2 - st.lvl)) * ROT
			end
			return true
		end, 3.4)
		S.say(u.model, "GLUG... GLUG...", c, 0.8)
		for i = 1, 4 do
			G.after(i * 0.15, function()
				if spigot.Parent then
					local p, look = front()
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = c, life = 0.3, cf = CFrame.new(p + look * 0.6 + UP * 0.2) })
					S.fly(drop, drop.Position, p + look * 0.5 - UP * 0.5, 0.25, 0)
					fill.Transparency = 0
					st.lvl = i * 0.2
				end
			end, "corteccia goccia")
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		S.seq({
			{ 0.75, function()
				if not (u.alive and pail.Parent) then
					return
				end
				st.follow = false
				S.show("label", pail.Position + UP * 3, { tx = "PRONTO!", c = c, size = 0.9 })
				S.warn(P, 3.4, 0.8, c)
				S.fly(pail, pail.Position, P + UP * 4.5, 0.6, 5, nil, 1)
				S.fly(fill, fill.Position, P + UP * 4.5, 0.6, 5, nil, 1)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.remove(fill)
				S.show("label", P + UP * 7, { tx = "SPLAT!", c = c, size = 1.3 })
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 5, 5), cf = CFrame.new(P + UP * 0.08) * ROT, color = c, transp = 0.2, life = 2 })
				S.fade(puddle, 2)
				local n, list = S.hit(u, P, 3.4, 7 * k, { knock = 2, slow = 2.5, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.5)
				end
				-- il secchio resta in testa come un cappello
				S.loop(function(dt, t)
					if not (pail.Parent and e.alive) then
						return false
					end
					pail.CFrame = CFrame.new(G.pos(e) + UP * 3.2 + Vector3.new(math.sin(t * 40) * 0.08 * t, 0, 0)) * CFrame.Angles(math.pi, 0, 0) * ROT
					return t < 0.9
				end, 1)
			end },
			{ 1.9, function()
				if e.alive then
					S.warn(S.ground(G.pos(e)), 3, 0.6, c)
					S.say(G.pos(e) + UP * 5, "TRRR...", PAIL, 0.5)
				end
			end },
			{ 2.5, function()
				if not (u.alive and e.alive) then
					return
				end
				local ep = G.pos(e)
				S.show("label", ep + UP * 6, { tx = "PLONK!", c = PAIL, size = 1.1 })
				S.hitOne(u, e, 4 * k, { knock = 6, up = 12, fx = item.fx, bag = bag })
				if pail.Parent then
					S.fly(pail, pail.Position, S.ground(ep + Vector3.new(4, 0, 3)), 0.6, 4, function()
						S.fade(pail, 0.3)
					end, 3)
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
			tap(ps, item)
		end,
	}
end
