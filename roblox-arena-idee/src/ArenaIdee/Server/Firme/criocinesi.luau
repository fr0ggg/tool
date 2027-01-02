-- CRIOCINESI (stella K, trap): semini le chiazze di gelo come sempre. In piu' da te parte per terra una
-- scia di cristalli di brina che cresce fino al nemico ("CRIC CRIC CRIC", il cerchio avvisa). Ai suoi piedi
-- sboccia un FIORE DI GHIACCIO gigante: i sei petali si alzano e si chiudono su di lui in un bocciolo
-- ("BOCCIOLO!") che lo congela. Poi il bocciolo si riapre di colpo, "SBOCCIA!", e i petali volano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local WHITE = Color3.fromRGB(240, 250, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or ICE)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local R = 4 * sz
			local Lp = 4.2 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 15))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				S.warn(P, R, 1.05, c)
				S.say(u.model, "BRRR... BRINA!", c, 0.7)
				-- la scia di cristalli
				local D = (Vector3.new(P.X, O.Y, P.Z) - O).Magnitude
				for i = 1, 5 do
					G.after(i * 0.09, function()
						if not S.alive(rec) then
							return
						end
						local p = O + d * (D * i / 6)
						S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.4, 1), color = WHITE, mat = "Ice", transp = 0.2, life = 1.8,
							cf = S.face(p + UP * 0.6, d) * CFrame.Angles(0, i, 0) })
						if i % 2 == 1 then
							S.show("label", p + UP * 2.5, { tx = "CRIC", c = c, size = 0.5 })
						end
					end, "criocinesi brina")
				end
				-- i petali, prima stesi a terra
				local petals = {}
				for i = 1, 6 do
					petals[i] = S.part({ size = Vector3.new(1.9, 0.25, Lp), color = c, mat = "Ice", transp = 0.25, life = 2.6 })
				end
				local st = { th = 0, out = 0 }
				local function put()
					for i = 1, 6 do
						local a = i * math.pi / 3
						local v = Vector3.new(math.cos(a), 0, math.sin(a))
						local hinge = P + v * (1.2 + st.out) + UP * (0.2 + st.out * 0.5)
						if petals[i].Parent then
							petals[i].CFrame = CFrame.lookAt(hinge, hinge + v) * CFrame.Angles(st.th, 0, 0) * CFrame.new(0, 0, -Lp / 2)
						end
					end
				end
				put()
				S.seq({
					{ 0.5, function()
						if not S.alive(rec) then
							return
						end
						S.show("sparkle", P + UP, { c = WHITE, n = 6 })
						S.anim(0.35, function(a)
							st.th = 1.9 * S.ease.out(a)
							put()
						end)
					end },
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BOCCIOLO!", c = c, size = 1.1 })
						S.hit(u, P, R, 8 * k, { knock = 0, freeze = 1.2, fx = item.fx, bag = rec })
					end },
					{ 1.15, function()
						if S.alive(rec) then
							S.warn(P, R + 1, 0.75, c)
							S.say(P + UP * 5, "CRIC... CRIC...", WHITE, 0.6)
						end
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SBOCCIA!", c = c, size = 1.3 })
						S.show("glyphs", P + UP * 3, { tx = "*", c = WHITE, n = 8 })
						S.fx("nova", { c = c, pos = P, r = R + 1 })
						S.hit(u, P, R + 1, 6 * k, { knock = 35, up = 12, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.th = 1.9 - 2.3 * a
							st.out = 6 * a
							put()
						end, function()
							for i = 1, 6 do
								S.fade(petals[i], 0.3)
							end
						end)
					end },
				})
			end, "criocinesi")
		end,
	}
end
