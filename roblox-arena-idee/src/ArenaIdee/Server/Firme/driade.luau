-- DRIADE (stella I, trappola): la ninfa dei boschi chiede aiuto agli alberi: "BOSCO, ABBRACCIALO!".
-- Attorno al nemico (cerchio verde) spuntano sei alberelli che crescono in un attimo, poi si piegano
-- verso il centro e intrecciano i rami sopra di lui in una CUPOLA VIVA ("INTRECCIO!") che lo tiene fermo.
-- Infine la cupola fiorisce di rosa, "FIORITURA!", e i rami si raddrizzano di scatto sbalzandolo via
-- in una pioggia di petali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local PINK = Color3.fromRGB(255, 150, 200)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local leaf = item.colors[1] or LEAF
			local pink = item.colors[3] or PINK
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 255, 120))
			local fwd = dir or S.dir(u, rec.ps.aim)
			local R = 4.2 * math.clamp(item.size or 1, 0.8, 1.4)
			local LT = R * 1.7
			S.say(u.model, "BOSCO, ABBRACCIALO!", c, 1)
			local trunks, crowns = {}, {}
			local st = { grow = 0, tilt = 0 }
			local P
			local function draw()
				for i = 1, N do
					local a = i * math.pi * 2 / N
					local v = Vector3.new(math.cos(a), 0, math.sin(a))
					local B = P + v * R
					local dv = UP * math.cos(st.tilt) - v * math.sin(st.tilt)
					local len = math.max(0.2, LT * st.grow)
					local m = B + dv * (len / 2)
					trunks[i].Size = Vector3.new(0.6, 0.6, len)
					trunks[i].CFrame = CFrame.lookAt(m, m + dv)
					crowns[i].CFrame = CFrame.new(B + dv * len)
					local cs = 0.3 + 2.2 * st.grow
					crowns[i].Size = Vector3.new(cs, cs, cs)
				end
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 16))
					S.warn(P, R, 1.3, c)
					S.show("ring", P, { c = leaf, r = R, dur = 0.6 })
					for i = 1, N do
						trunks[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.2), color = BARK, mat = "Wood", life = 3.8 })
						crowns[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = leaf, mat = "Grass", life = 3.8 })
					end
					draw()
					S.anim(0.6, function(a)
						st.grow = S.ease.back(a)
						draw()
					end)
				end },
				{ 0.9, function()
					if P and S.alive(rec) then
						S.hit(u, P, R, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
						S.anim(0.45, function(a)
							st.tilt = math.asin(math.min(0.95, R / LT)) * S.ease.inOut(a)
							draw()
						end)
					end
				end },
				{ 1.4, function()
					if not (P and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * (LT + 2), { tx = "INTRECCIO!", c = leaf, size = 1.1 })
					local _, list = S.hit(u, P, R, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.2, 1, u)
					end
					S.warn(P, R + 1, 0.9, pink)
				end },
				{ 2.0, function()
					if not (P and S.alive(rec)) then
						return
					end
					for i = 1, N do
						if crowns[i] and crowns[i].Parent then
							crowns[i].Color = pink
						end
					end
					S.say(P + UP * (LT + 1), "FIORITURA!", pink, 0.8)
				end },
				{ 2.3, function()
					if not (P and S.alive(rec)) then
						return
					end
					S.show("confetti", P + UP * 4, { c = pink, c2 = leaf, n = 18 })
					S.hit(u, P, R + 1, 9 * k, { knock = 30, up = 22, fx = item.fx, bag = rec })
					local t0 = st.tilt
					S.anim(0.25, function(a)
						st.tilt = t0 + (-0.5 - t0) * S.ease.out(a)
						draw()
					end, function()
						for i = 1, N do
							S.fade(trunks[i], 0.8)
							S.fade(crowns[i], 0.8)
						end
					end)
				end },
			})
		end,
	}
end
