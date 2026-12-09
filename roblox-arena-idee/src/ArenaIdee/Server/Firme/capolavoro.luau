-- CAPOLAVORO (stella I, strike): dietro al nemico sale da terra una tela gigante con la cornice d'oro e
-- un quadro di ARTE MODERNA: un quadrato rosso, un cerchio giallo e un triangolo blu. Le tre forme
-- saltano fuori dal quadro una alla volta e piombano sul nemico ("TONF!", "ZAC!", "BOING!"), ognuna
-- col suo cerchio. Poi la tela rimasta bianca gli crolla addosso: "FINITO!" e chi e' sotto resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 180, 50)
	local CANVAS = Color3.fromRGB(245, 240, 225)
	local SHAPES = {
		{ shape = nil, c = Color3.fromRGB(230, 50, 50), at = Vector3.new(-1.3, 5.6, 0), word = "TONF!" },
		{ shape = "Ball", c = Color3.fromRGB(255, 215, 40), at = Vector3.new(1.4, 4.4, 0), word = "BOING!" },
		{ shape = "Wedge", c = Color3.fromRGB(50, 90, 230), at = Vector3.new(-0.6, 2.4, 0), word = "ZAC!" },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or GOLD)
			local H, Wd = 8, 6
			local P, d, B, target
			local st = { rise = 0, tilt = 0 }
			local group = {}
			local function hinge()
				return CFrame.lookAt(B, B - d) * CFrame.new(0, -H * (1 - st.rise), 0) * CFrame.Angles(st.tilt, 0, 0)
			end
			local function put()
				local h = hinge()
				for i = 1, #group do
					local g = group[i]
					if g.p.Parent and not g.free then
						g.p.CFrame = h * g.rel
					end
				end
			end
			local function add(spec, rel)
				spec.life = 4.6
				local p = S.part(spec)
				group[#group + 1] = { p = p, rel = rel }
				return group[#group]
			end
			local shapes = {}
			S.seq({
				{ 0.2, function()
					target = S.enemy(u, 55)
					P = target and S.ground(G.pos(target)) or S.ground(spot or S.front(u, 14))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					B = P + d * 5
					add({ size = Vector3.new(Wd, H, 0.3), color = CANVAS, mat = "Fabric" }, CFrame.new(0, H / 2, 0))
					add({ size = Vector3.new(Wd + 1, 0.6, 0.5), color = GOLD, mat = "Metal" }, CFrame.new(0, H, 0))
					add({ size = Vector3.new(Wd + 1, 0.6, 0.5), color = GOLD, mat = "Metal" }, CFrame.new(0, 0.3, 0))
					add({ size = Vector3.new(0.6, H, 0.5), color = GOLD, mat = "Metal" }, CFrame.new(-Wd / 2, H / 2, 0))
					add({ size = Vector3.new(0.6, H, 0.5), color = GOLD, mat = "Metal" }, CFrame.new(Wd / 2, H / 2, 0))
					for i = 1, 3 do
						local sh = SHAPES[i]
						shapes[i] = add({ shape = sh.shape, size = Vector3.new(1.8, 1.8, 0.4), color = sh.c }, CFrame.new(sh.at.X, sh.at.Y, -0.3))
					end
					S.fx("uproot", { pos = B, r = 4 })
					S.anim(0.5, function(a)
						st.rise = S.ease.back(a)
						put()
					end)
					S.say(B + UP * (H + 2), "ARTE MODERNA!", c, 0.9)
				end },
			})
			-- le forme saltano fuori dal quadro una alla volta
			for i = 1, 3 do
				S.seq({ { 0.8 + (i - 1) * 0.55, function()
					local g = shapes[i]
					if not (S.alive(rec) and u.alive and g and g.p.Parent) then
						return
					end
					local Q = (target and target.alive) and S.ground(G.pos(target)) or P
					S.warn(Q, 2.8, 0.6, SHAPES[i].c)
					g.free = true
					S.fly(g.p, g.p.Position, Q + UP * 0.9, 0.6, 5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = SHAPES[i].word, c = SHAPES[i].c, size = 1 })
						S.fx("pop", { c = SHAPES[i].c, pos = Q + UP, r = 2.5 })
						S.hit(u, Q, 2.8, 4 * k, { knock = 12, fx = item.fx, bag = rec })
						S.fade(g.p, 0.4)
					end, 2)
				end } })
			end
			-- la tela bianca crolla sul nemico
			S.seq({
				{ 2.5, function()
					if not (S.alive(rec) and B) then
						return
					end
					S.say(B + UP * (H + 2), "MANCA QUALCOSA...", c, 0.6)
					S.warn(B - d * (H / 2), H / 2 + 0.5, 0.8, c)
				end },
				{ 2.8, function()
					if not B then
						return
					end
					S.anim(0.5, function(a)
						st.tilt = -math.pi / 2 * a * a
						put()
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local L = B - d * (H / 2)
						S.show("label", L + UP * 5, { tx = "FINITO!", c = GOLD, size = 1.3 })
						S.show("confetti", L + UP, { c = GOLD, c2 = SHAPES[1].c })
						S.shake(L, 0.8)
						S.fx("thud", { pos = L, r = 5 })
						S.hit(u, L, H / 2 + 0.5, 10 * k, { knock = 10, stun = 1, fx = item.fx, bag = rec })
					end)
				end },
				{ 4, function()
					for i = 1, #group do
						S.fade(group[i].p, 0.5)
					end
				end },
			})
		end,
	}
end
