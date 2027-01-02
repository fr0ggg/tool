-- FUMO (stella J, bomba): una pallina grigia rotola fino al nemico e scoppia in una nube di fumo ("PUFF!").
-- Dal fumo alle sue spalle si alzano due MANI grigie che gli tappano gli occhi: "CUCU'! CHI SONO?" e lui
-- resta confuso, senza vedere dove va. Poi le mani si staccano, si allargano (secondo cerchio) e battono
-- forte proprio davanti alla sua faccia: "CLAP!", lo sbalzano stordito e si sfanno in sbuffi di fumo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(110, 110, 120)
	local DARK = Color3.fromRGB(45, 45, 55)

	-- una mano di fumo: palmo + tre dita (offset rispetto al palmo)
	local function hand(col)
		local h = { parts = {} }
		h.parts[1] = { S.part({ shape = "Ball", size = Vector3.new(2.2, 2.4, 1), color = col, transp = 0.25, life = 3.4 }), CFrame.new() }
		for i = 1, 3 do
			local p = S.part({ shape = "Ball", size = Vector3.new(0.6, 1.8, 0.6), color = col, transp = 0.25, life = 3.4 })
			h.parts[i + 1] = { p, CFrame.new((i - 2) * 0.65, 1.7, 0) * CFrame.Angles(0, 0, (2 - i) * 0.15) }
		end
		return h
	end
	local function put(h, cf)
		for i = 1, #h.parts do
			local p = h.parts[i]
			if p[1].Parent then
				p[1].CFrame = cf * p[2]
			end
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or SMOKE)
			local P, d, side
			local hands = {}
			local st = { pose = 0, gap = 1 }
			-- 0 = nascoste a terra dietro di lui, 1 = sugli occhi; gap = distanza fra le mani
			local function pose()
				if not P then
					return
				end
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					local rest = P + d * 2.5 + side * s * 2 + UP * (st.pose * 3.6 - 1)
					local eyes = P - d * 0.9 + side * s * 0.7 * st.gap + UP * 3.6
					local at = rest:Lerp(eyes, math.clamp(st.pose, 0, 1))
					put(hands[i], CFrame.lookAt(at, at + d) * CFrame.Angles(0, 0, s * 0.3))
				end
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					side = Vector3.new(-d.Z, 0, d.X)
					S.warn(P, 5, 0.8, c)
					local ball = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = DARK, life = 1 })
					S.fly(ball, G.pos(u) + UP * 1, P + UP * 0.7, 0.8, 2, function()
						S.remove(ball)
					end, 3)
				end },
				{ 1.0, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PUFF!", c = c })
					S.fx("cloud", { pos = P, r = 6, c = c, time = 2.6 })
					S.hit(u, P, 5, 4 * k, { knock = 6, fx = item.fx, bag = rec })
					hands[1] = hand(c)
					hands[2] = hand(c)
					pose()
					S.warn(P, 4, 0.7, c)
					S.anim(0.6, function(a)
						st.pose = S.ease.out(a)
						pose()
					end)
				end },
				{ 1.7, function()
					if not (S.alive(rec) and u.alive and hands[1]) then
						return
					end
					S.show("label", P + UP * 7, { tx = "CUCU'! CHI SONO?", c = Color3.new(1, 1, 1) })
					local n, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.4)
						S.show("glyphs", list[i].u, { tx = "?", c = c, n = 5 })
					end
				end },
				-- le mani si allargano (avviso) e battono davanti alla faccia
				{ 2.2, function()
					if not (S.alive(rec) and hands[1]) then
						return
					end
					S.warn(P, 4.5, 0.6, DARK)
					S.anim(0.45, function(a)
						st.gap = 1 + 4 * S.ease.out(a)
						pose()
					end)
				end },
				{ 2.8, function()
					if not (S.alive(rec) and u.alive and hands[1]) then
						return
					end
					S.anim(0.08, function(a)
						st.gap = 5 - 4.4 * a
						pose()
					end, function()
						S.show("label", P + UP * 6, { tx = "CLAP!", c = Color3.new(1, 1, 1), size = 1.4 })
						S.shake(P, 0.8)
						S.hit(u, P, 4.5, 8 * k, { knock = 28, stun = 0.8, fx = item.fx, bag = rec })
						S.show("smoke", P + UP * 3, { c = c, n = 8 })
						for i = 1, 2 do
							for j = 1, #hands[i].parts do
								S.fade(hands[i].parts[j][1], 0.5)
							end
						end
					end)
				end },
			})
		end,
	}
end
