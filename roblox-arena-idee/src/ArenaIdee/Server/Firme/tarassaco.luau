-- TARASSACO (stella H, move): ti attacchi ai semini e plani via come sempre, ma accanto al nemico spunta
-- un tarassaco gigante con la corolla gialla come una criniera e due dentini: "DENTE DI LEONE!".
-- La testa si abbassa e lo morde ("GNAM!"), poi sfiorisce: diventa un soffione bianco che si gonfia
-- ("FFFUUU...") e scoppia in semini che volano via e spingono lontano chi c'e' attorno ("PUFF!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEM = Color3.fromRGB(80, 150, 60)
	local YEL = Color3.fromRGB(255, 205, 40)
	local WHITE = Color3.fromRGB(245, 245, 240)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or YEL)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local st = { grow = 0, bite = 0, P = nil, B = nil, d = S.dir(u, ps.aim) }
		local stem = S.part({ size = Vector3.new(0.5, 0.5, 1), color = STEM, mat = "Grass", life = 3.4 })
		local head = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * sz, color = c, life = 3.4 })
		local petals, teeth = {}, {}
		for i = 1, 12 do
			petals[i] = S.part({ size = Vector3.new(0.6, 1.8, 0.2) * sz, color = c, life = 3.4 })
		end
		for i = 1, 2 do
			teeth[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.7, 0.4) * sz, color = WHITE, life = 3.4 })
		end
		local function put()
			if not (head.Parent and st.B) then
				return
			end
			local top = st.B + UP * (7 * sz * st.grow)
			local hp = top:Lerp(st.P + UP * 2.5, st.bite)
			local look = (st.P + UP * 1.5) - hp
			if look.Magnitude < 0.1 then
				look = st.d
			end
			local hcf = CFrame.lookAt(hp, hp + look.Unit)
			stem.Size = Vector3.new(0.5, 0.5, math.max(0.2, (hp - st.B).Magnitude))
			stem.CFrame = CFrame.lookAt((st.B + hp) / 2, hp)
			head.CFrame = hcf
			for i = 1, 12 do
				petals[i].CFrame = hcf * CFrame.Angles(0, 0, i * math.pi / 6) * CFrame.new(0, 1.8 * sz, -0.3)
			end
			teeth[1].CFrame = hcf * CFrame.new(-0.45 * sz, -0.7 * sz, -1.1 * sz) * CFrame.Angles(math.pi, 0, 0)
			teeth[2].CFrame = hcf * CFrame.new(0.45 * sz, -0.7 * sz, -1.1 * sz) * CFrame.Angles(math.pi, 0, 0)
		end
		S.seq({
			-- spunta accanto al nemico
			{ 0.2, function()
				local e = S.enemy(u, 50)
				st.P = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 14))
				st.d = G.flatDir(G.pos(u), st.P)
				st.B = S.ground(st.P - st.d * 4 * sz)
				S.fx("uproot", { pos = st.B, r = 2 })
				S.anim(0.4, function(a)
					st.grow = S.ease.back(a)
					put()
				end)
				S.say(st.B + UP * 10, "DENTE DI LEONE!", c, 0.9)
				S.warn(st.P, 3.5, 0.85, c)
			end },
			-- morso
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.bite = a
					put()
				end, function()
					S.show("label", st.P + UP * 5, { tx = "GNAM!", c = c, size = 1 })
					S.hit(u, st.P, 3.5, 8 * k, { knock = 20, fx = item.fx, bag = bag })
				end)
			end },
			-- sfiorisce: diventa un soffione
			{ 1.45, function()
				if not head.Parent then
					return
				end
				S.anim(0.3, function(a)
					st.bite = 1 - a
					put()
				end)
				head.Color = WHITE
				head.Material = Enum.Material.Fabric
				for i = 1, 12 do
					petals[i].Color = WHITE
					petals[i].Transparency = 0.3
				end
				for i = 1, 2 do
					teeth[i].Transparency = 1
				end
				S.anim(0.7, function(a)
					if head.Parent then
						head.Size = Vector3.new(2.2, 2.2, 2.2) * sz * (1 + a)
					end
				end)
				S.say(head, "FFFUUU...", WHITE, 0.8)
				S.warn(st.P, 7, 0.8, WHITE)
			end },
			-- PUFF: i semini volano via
			{ 2.3, function()
				if not (head.Parent and u.alive) then
					return
				end
				local hp = head.Position
				S.show("label", hp + UP * 3, { tx = "PUFF!", c = WHITE, size = 1.2 })
				S.show("smoke", hp, { c = WHITE, n = 8, r = 4 })
				for i = 1, 12 do
					local p = petals[i]
					local a = i * math.pi / 6
					local goal = st.P + Vector3.new(math.cos(a), 0, math.sin(a)) * 9 + UP * (3 + (i % 3))
					S.fly(p, p.Position, goal, 0.7, 2, function()
						S.fade(p, 0.4)
					end)
				end
				S.hit(u, st.P, 7, 6 * k, { knock = 45, up = 18, slow = 2, fx = item.fx, bag = bag })
				S.fade(head, 0.3)
				S.fade(stem, 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
