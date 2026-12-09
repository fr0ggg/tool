-- KOALA (stella D, potere): l'abbraccio normale che cura resta. In piu' il koala salta dalla tua spalla
-- sulla testa del nemico (cerchio = avviso) e ci si aggrappa come a un albero: "ZZZ", si addormenta e
-- il nemico, accecato dal pelo, va in confusione. Al risveglio sgranocchia una foglia ("CRUNCH") e
-- salta sul prossimo nemico (o di nuovo sullo stesso). Alla fine torna in braccio e ti cura un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(90, 170, 80)
	local SLEEP = Color3.fromRGB(170, 190, 255)

	local function near(o, p, r)
		local q = G.pos(o)
		return Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude <= r + (o.radius or 1)
	end

	local function cling(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, SLEEP)
		local model = S.model(item, { height = 2 })
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false
				d.CanQuery = false
			end
		end
		S.remove(model, 8)
		local function shoulder()
			return G.pos(u) + UP * 2.5 + (u.root.CFrame.RightVector * 1.2)
		end
		S.place(model, CFrame.new(shoulder()))
		S.say(model, "UN ABBRACCIO?", LEAF, 1)
		local jumps = 0
		local jump
		local function home(from)
			if not (model.Parent and u.alive) then
				return
			end
			S.fly(model, from, shoulder(), 0.5, 4, function()
				if model.Parent and u.alive then
					S.say(model, "COCCOLE!", LEAF, 0.8)
					G.heal(u, 10 * math.clamp(k, 0.8, 1.5), u)
					S.fade(model, 0.5)
				end
			end)
		end
		jump = function(from, t)
			jumps = jumps + 1
			if not (model.Parent and t and t.alive and u.alive) then
				home(from)
				return
			end
			local land = S.ground(G.pos(t))
			S.warn(land, 3, 0.6, c)
			S.fly(model, from, land + UP * 4.5, 0.6, 6, function()
				if not model.Parent then
					return
				end
				if not (t.alive and near(t, land, 3)) then
					S.say(model, "OPS!", LEAF, 0.7)
					S.fx("poof", { pos = land, r = 2, c = LEAF })
					home(S.cf(model).Position)
					return
				end
				S.hitOne(u, t, 6 * k, { knock = 0, fx = item.fx, bag = bag })
				S.status(t, "confuse", 2.2, 1, u)
				S.show("label", t, { tx = "ZZZ", c = c })
				S.pose(model, "LegFL", CFrame.Angles(math.rad(-70), 0, 0), 0.2)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-70), 0, 0), 0.2)
				local zz = 0
				-- aggrappato alla testa, dondola dormendo
				S.anim(2, function(a)
					if not (model.Parent and t.alive) then
						return
					end
					local p = G.pos(t) + UP * (3.2 + math.sin(a * 12) * 0.15)
					S.place(model, CFrame.new(p) * CFrame.Angles(0, a * 0.6, math.sin(a * 8) * 0.15))
					if a > zz then
						zz = a + 0.35
						S.show("sparkle", p + UP * 1.5, { c = c, n = 3 })
					end
				end, function()
					if not model.Parent then
						return
					end
					-- risveglio: la foglia sgranocchiata
					local p = S.cf(model).Position
					local leaf = S.part({ size = Vector3.new(0.15, 0.8, 1.2), shape = "Wedge", color = LEAF, cf = CFrame.new(p + UP * 0.6), life = 0.8 })
					S.spin(leaf, 2, 0.6)
					S.say(model, "CRUNCH!", LEAF, 0.7)
					S.show("props", p + UP, { c = LEAF, n = 4, mode = "wedge" })
					S.pose(model, "LegFL", CFrame.new(), 0.2)
					S.pose(model, "LegFR", CFrame.new(), 0.2)
					S.seq({ { 0.5, function()
						if not model.Parent then
							return
						end
						if jumps >= 2 then
							home(S.cf(model).Position)
							return
						end
						-- il prossimo nemico (se non c'e', ancora lo stesso)
						local nxt = t
						local list = S.targets(u.team, G.pos(t), 25)
						for i = 1, #list do
							if list[i].u ~= t then
								nxt = list[i].u
								break
							end
						end
						jump(S.cf(model).Position, nxt)
					end } })
				end)
			end)
		end
		S.seq({ { 0.4, function()
			if model.Parent and u.alive then
				jump(S.cf(model).Position, S.enemy(u, 35))
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cling(ps, item)
		end,
	}
end
