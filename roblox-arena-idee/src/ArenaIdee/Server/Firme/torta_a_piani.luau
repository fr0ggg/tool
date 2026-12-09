-- TORTA A PIANI (stella G, sradicare): sollevi sopra la testa la torta intera, poi i piani si staccano e
-- volano uno alla volta sul nemico, impilandosi proprio sopra di lui come un palazzo. Ogni piano ha il
-- suo cerchio d'avviso e il suo annuncio da ascensore: "PIANO TERRA!" (panna appiccicosa che rallenta),
-- "PRIMO PIANO!", "ATTICO!"... e per finire cade dall'alto la ciliegina: "LA CILIEGINA!", botto di panna.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHERRY = Color3.fromRGB(210, 20, 40)
	local SIDE = CFrame.Angles(0, 0, math.pi / 2)
	local NAMES = { "PIANO TERRA!", "PRIMO PIANO!", "ATTICO!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size / 3, 0.8, 1.4)
			local cols = { item.colors[1] or Color3.fromRGB(250, 250, 245), item.colors[2] or Color3.fromRGB(255, 200, 215), item.colors[3] or Color3.fromRGB(230, 80, 110) }
			local fxc = G.fxColor(item.fx, cols[2])
			local radii = { 3.4 * sz, 2.6 * sz, 1.9 * sz }
			local H = 1.6 * sz
			local tiers = {}
			for i = 1, 3 do
				tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, radii[i] * 2, radii[i] * 2), color = cols[i], life = 5.5 })
			end
			local cherry = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * sz, color = CHERRY, life = 5.5 })
			local st = { lifted = true, gone = {} }
			-- la torta sopra la testa
			S.loop(function(dt, t)
				if not (st.lifted and tiers[3].Parent and u.alive and u.root) then
					return false
				end
				local top = G.pos(u) + UP * (3 + math.min(1, t / 0.3) * 2)
				for i = 1, 3 do
					if tiers[i].Parent and not st.gone[tiers[i]] then
						tiers[i].CFrame = CFrame.new(top + UP * (H * (i - 1))) * CFrame.Angles(0, t, 0) * SIDE
					end
				end
				if not st.gone[cherry] then
					cherry.CFrame = CFrame.new(top + UP * (H * 2.5 + 0.4))
				end
				return true
			end, 3)
			S.say(u.model, "OOOPLA'!", cols[3], 0.7)
			local P
			local function drop(obj, to, time, rot, done)
				st.gone[obj] = true
				local from = obj.Position
				S.anim(time, function(a)
					if obj.Parent then
						local p = from:Lerp(to, a) + UP * (8 * 4 * a * (1 - a))
						obj.CFrame = CFrame.new(p) * rot
					end
				end, done)
			end
			local steps = {
				{ 0.25, function()
					local e = S.enemy(u, 50)
					P = e and S.ground(G.pos(e)) or S.front(u, 16)
					S.warn(P, radii[1], 0.75, fxc)
				end },
			}
			for i = 1, 3 do
				local tLand = 0.5 + i * 0.5
				if i > 1 then
					steps[#steps + 1] = { tLand - 0.6, function()
						if P and S.alive(rec) then
							S.warn(P, radii[i], 0.6, fxc)
						end
					end }
				end
				steps[#steps + 1] = { tLand - 0.45, function()
					if not (P and S.alive(rec) and u.alive and tiers[i].Parent) then
						return
					end
					drop(tiers[i], P + UP * (H * (i - 0.5)), 0.45, SIDE, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (H * i + 3), { tx = NAMES[i], c = cols[i], size = 1 })
						S.show("props", P + UP * (H * i), { mode = "ball", c = cols[1], c2 = cols[2], n = 6, size = 0.5 })
						S.fx("pop", { c = cols[1], pos = P + UP * (H * i), r = radii[i] })
						local opts = { knock = 10, fx = item.fx, bag = rec }
						if i == 1 then
							opts.slow = 1.6
						elseif i == 3 then
							opts.up = 12
						end
						S.hit(u, P, radii[i], (i == 2 and 5 or 6) * k, opts)
					end)
				end }
			end
			steps[#steps + 1] = { 1.9, function()
				st.lifted = false
				if P and S.alive(rec) then
					S.warn(P, 4 * sz, 0.6, CHERRY)
				end
			end }
			steps[#steps + 1] = { 2.05, function()
				if not (P and S.alive(rec) and u.alive and cherry.Parent) then
					return
				end
				drop(cherry, P + UP * (H * 3 + 0.5), 0.45, CFrame.new(), function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * (H * 3 + 4), { tx = "LA CILIEGINA!", c = CHERRY, size = 1.3 })
					S.show("confetti", P + UP * 4, { c = cols[2], c2 = CHERRY, n = 24 })
					S.fx("boom", { c = cols[1], pos = P + UP * 2, r = 4 * sz })
					S.shake(P, 1)
					S.hit(u, P, 4 * sz, 6 * k, { knock = 45, up = 10, fx = item.fx, bag = rec })
				end)
			end }
			steps[#steps + 1] = { 3.6, function()
				for i = 1, 3 do
					if tiers[i].Parent then
						S.fade(tiers[i], 0.7)
					end
				end
				if cherry.Parent then
					S.fade(cherry, 0.7)
				end
			end }
			S.seq(steps)
		end,
	}
end
