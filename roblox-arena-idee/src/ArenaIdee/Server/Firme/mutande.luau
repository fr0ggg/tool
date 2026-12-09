-- MUTANDE (stella C): davanti a te spuntano due paletti con l'elastico delle mutande teso in mezzo:
-- una fionda di biancheria! L'elastico si tira indietro ("TIRA..."), sul nemico compare il cerchio, e
-- "BOING!": le mutande volano ad arco e si infilano sulla testa del nemico, che gira a vuoto senza
-- vedere niente ("NON VEDO!"). Due tiri, poi l'ultimo colpo: i MUTANDONI a pois, grandi il doppio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local BAND = Color3.fromRGB(255, 120, 170)

	-- le mutande: corpo, elastico in vita e due buchi per le gambe (posizionate rispetto a un CFrame)
	local function pants(c1, c2, s)
		local ps = {
			{ S.part({ size = Vector3.new(2, 1.1, 0.5) * s, color = c1, mat = "Fabric", life = 9 }), CFrame.new() },
			{ S.part({ size = Vector3.new(2.1, 0.3, 0.6) * s, color = c2, mat = "Fabric", life = 9 }), CFrame.new(0, 0.6 * s, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 0.6) * s, shape = "Ball", color = c2, life = 9 }), CFrame.new(-0.55 * s, -0.45 * s, 0) },
			{ S.part({ size = Vector3.new(0.6, 0.6, 0.6) * s, shape = "Ball", color = c2, life = 9 }), CFrame.new(0.55 * s, -0.45 * s, 0) },
		}
		local o = { parts = ps }
		function o:at(cf)
			for i = 1, #ps do
				if ps[i][1].Parent then
					ps[i][1].CFrame = cf * ps[i][2]
				end
			end
		end
		function o:gone()
			for i = 1, #ps do
				S.remove(ps[i][1])
			end
		end
		return o
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.new(1, 1, 1)
			local c2 = item.colors[2] or Color3.fromRGB(230, 50, 60)
			local band = G.fxColor(item.fx, BAND)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local fork = spot + UP * 2.6
			local posts = {}
			for i = 1, 2 do
				local g = spot + side * (i == 1 and 1.6 or -1.6)
				posts[i] = S.part({ size = Vector3.new(0.4, 3, 0.4), cf = CFrame.new(g + UP * 1.5), color = WOOD, mat = "Wood", life = 8.5 })
			end
			S.fx("uproot", { pos = spot, r = 3 })
			local elastic = { S.part({ size = Vector3.new(0.15, 0.15, 1), color = band, neon = true, life = 8.5 }), S.part({ size = Vector3.new(0.15, 0.15, 1), color = band, neon = true, life = 8.5 }) }
			local function stretch(i, a, b)
				local p = elastic[i]
				if p.Parent then
					p.Size = Vector3.new(0.15, 0.15, math.max(0.1, (b - a).Magnitude))
					p.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end

			local shots = math.clamp(2 + (item.count or 1), 3, 4)
			local function shoot(n)
				if not (S.alive(rec) and u.alive) or n > shots then
					return
				end
				local big = n == shots
				local s = (big and 2 or 1) * math.clamp(item.size or 1, 0.8, 1.5)
				local p = pants(c1, big and band or c2, s)
				local e = S.enemy(u, 50)
				local goal = e and G.pos(e) or (spot + dir * 20)
				local aimDir = G.flatDir(spot, goal)
				S.say(fork, big and "MUTANDONI!" or "TIRA...", band, 0.8)
				S.warn(S.ground(goal), big and 4.5 or 3, 0.8, band)
				S.anim(0.8, function(a)
					local back = fork - aimDir * (0.5 + 4 * S.ease.out(a)) + UP * math.sin(a * 30) * 0.1
					p:at(CFrame.lookAt(back, back + aimDir))
					stretch(1, posts[1].Position + UP * 1.4, back)
					stretch(2, posts[2].Position + UP * 1.4, back)
				end, function()
					stretch(1, posts[1].Position + UP * 1.4, fork)
					stretch(2, posts[2].Position + UP * 1.4, fork)
					if not (S.alive(rec) and u.alive) then
						p:gone()
						return
					end
					S.say(fork, big and "BOING-OING!" or "BOING!", band, 0.6)
					local from = fork - aimDir * 4.5
					local to = S.ground(goal) + UP * 4.5
					local fly = p.parts[1][1]
					local flying = true
					S.fly(fly, from, to, 0.5, 6, function()
						flying = false
						local hitR = big and 4.5 or 3
						local landed = nil
						local list = G.targets(u.team, S.ground(goal), hitR + 1)
						if list[1] then
							landed = list[1].u
						end
						if landed then
							S.show("label", G.pos(landed) + UP * 4, { tx = big and "CIAFF!!" or "CIAF!", c = band })
							S.hit(u, S.ground(goal), hitR, (big and 9 or 5) * k, { knock = 10, fx = item.fx, bag = rec })
							S.status(landed, "confuse", big and 2.5 or 1.6, 1, u)
							S.say(G.pos(landed) + UP * 5, "NON VEDO!", Color3.new(1, 1, 1), 1.2)
							S.show("glyphs", landed, { tx = "?!", c = band, n = 8, mode = "orbit", dur = 1.6 })
							-- le mutande restano infilate in testa e girano col nemico
							local t0 = G.now()
							S.loop(function()
								if not (landed.alive and S.alive(rec)) or G.now() - t0 > 1.8 then
									S.fx("poof", { pos = G.pos(landed) + UP * 3, r = 2, c = c1 })
									p:gone()
									return false
								end
								local hp = G.pos(landed) + UP * ((landed.height or 5) * 0.55 + 0.4 * s)
								p:at(CFrame.new(hp) * CFrame.Angles(0, (G.now() - t0) * 4, 0) * CFrame.Angles(-math.pi / 2, 0, 0))
								return true
							end, 2.5)
						else
							S.say(S.ground(goal) + UP * 2, "FLOP", c1, 0.6)
							p:at(CFrame.new(S.ground(goal) + UP * 0.3) * CFrame.Angles(-math.pi / 2, 0, 0))
							for i = 1, #p.parts do
								S.fade(p.parts[i][1], 0.8)
							end
						end
						G.after(0.6, function()
							shoot(n + 1)
						end, "mutande")
					end, 1.5)
					-- gli altri pezzi seguono il corpo che vola
					S.loop(function()
						if not (flying and fly.Parent) then
							return false
						end
						for i = 2, #p.parts do
							local q = p.parts[i]
							if q[1].Parent then
								q[1].CFrame = fly.CFrame * q[2]
							end
						end
						return true
					end, 0.7)
				end)
			end
			G.after(0.5, function()
				shoot(1)
			end, "mutande")
			-- alla fine i paletti tornano sotto terra
			G.after(7.8, function()
				for i = 1, 2 do
					S.fade(posts[i], 0.4)
					S.fade(elastic[i], 0.4)
				end
			end, "mutande")
		end,
	}
end
