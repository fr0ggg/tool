-- CACCOLA (stella D, arma): gli spari normali restano. Al primo colpo e poi ogni tre fai la faccia concentrata
-- ("MMMH...") mentre la caccola verde si gonfia sul dito; sotto il nemico davanti a te compare il cerchio.
-- "FLICK!": la lanci col pollice. Se lo prende, gli resta attaccata in testa: lui urla "BLEAH!", corre in giro
-- confuso cercando di staccarsela (e intanto pizzica). Alla fine cade a terra in una pozzanghera: "PLOF".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(140, 210, 60)
	local YUCK = { "BLEAH!", "TOGLIETEMELA!", "CHE SCHIFO!" }

	local function flick(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local dir = S.dir(u, ps.aim)
		local blob = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = c, mat = "Glass", life = 5 })
		S.say(u.model, "MMMH...", c, 0.8)
		S.show("glyphs", u, { tx = "?", c = c, n = 3, mode = "rise", dur = 0.7 })
		S.anim(0.75, function(a)
			if blob.Parent and u.alive and u.root then
				local s = 0.2 + a * 0.9
				blob.Size = Vector3.new(s, s, s)
				blob.CFrame = CFrame.new(G.pos(u) + UP * 1.8 + u.root.CFrame.LookVector * 1.2)
			end
		end)
		local target, land
		S.seq({
			{ 0.15, function()
				target = G.nearestEnemy(u.team, G.pos(u) + dir * 12, 16)
				land = target and S.ground(G.pos(target)) or S.ground(G.pos(u) + dir * 14)
				S.warn(land, 3, 0.95, c)
			end },
			{ 0.75, function()
				if not (blob.Parent and u.alive) then
					return
				end
				S.show("label", G.pos(u) + UP * 4, { tx = "FLICK!", c = c })
				S.fly(blob, blob.Position, land + UP * 2, 0.35, 4, nil, 2)
			end },
			{ 1.1, function()
				if not (blob.Parent and u.alive) then
					return
				end
				local t = nil
				if target and target.alive and (Vector3.new(G.pos(target).X - land.X, 0, G.pos(target).Z - land.Z)).Magnitude <= 3.5 then
					t = target
				end
				if not t then
					local list = S.targets(u.team, land, 3)
					t = list[1] and list[1].u
				end
				if not t then
					S.show("label", land + UP * 2, { tx = "SPLAT", c = c, size = 0.8 })
					S.fade(blob, 0.5)
					return
				end
				S.hitOne(u, t, 6 * k, { knock = 0, fx = item.fx, bag = w })
				S.status(t, "confuse", 2.6, 1, u)
				S.status(t, "slow", 2.6, 0.6, u)
				-- attaccata in testa per 2,6 s, pizzica due volte
				local said = 0
				S.anim(2.6, function(a)
					if not (blob.Parent and t.alive) then
						return
					end
					blob.CFrame = CFrame.new(G.pos(t) + UP * ((t.height or 5) * 0.55 + 1)) * CFrame.Angles(0, a * 20, 0)
					local n = math.floor(a * 3) + 1
					if n > said and n <= 3 then
						said = n
						S.say(t.model or blob, YUCK[n], c, 0.8)
						S.show("props", blob, { mode = "ball", c = c, n = 3, size = 0.3 })
						if n >= 2 and u.alive then
							S.hitOne(u, t, 2 * k, { knock = 0, bag = w })
						end
					end
				end, function()
					if not blob.Parent then
						return
					end
					local p = t.alive and S.ground(G.pos(t)) or S.ground(blob.Position)
					S.fly(blob, blob.Position, p + UP * 0.2, 0.3, 1, function()
						S.remove(blob)
						local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3, 3), color = c, mat = "Glass", transp = 0.2,
							cf = CFrame.new(p + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), life = 2 })
						S.show("label", p + UP * 2, { tx = "PLOF", c = c, size = 0.8 })
						S.fade(pud, 1.8)
					end)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			flick(ps, item, w)
		end,
	}
end
