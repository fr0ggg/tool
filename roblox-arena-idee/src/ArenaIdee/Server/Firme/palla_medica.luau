-- PALLA MEDICA (stella H, buff): la cura normale resta. In piu' sollevi sopra la testa la palla medica
-- (con la sua croce verde) e barcolli: "UFF... PESA UN QUINTALE!". Sotto il nemico si accende il cerchio,
-- poi la lanci a due mani: vola lenta e pesantissima e cade con un "TUMP!" che crepa il terreno e lascia
-- chi c'e' sotto lento. Poi la palla rimbalza indietro fino a te: "PRESA!", e ti cura ancora un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(95, 60, 35)
	local CROSS = Color3.fromRGB(70, 230, 110)

	local function pass(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, CROSS)
		local BR = 1.6 * math.clamp(item.size or 1, 0.8, 1.5)
		local ball = S.part({ shape = "Ball", size = Vector3.new(BR * 2, BR * 2, BR * 2), color = item.colors[1] or LEATHER, mat = "Fabric", life = 4 })
		local cx = S.part({ size = Vector3.new(BR * 1.1, BR * 0.35, BR * 2.05), color = c, neon = true, life = 4 })
		local cy = S.part({ size = Vector3.new(BR * 0.35, BR * 1.1, BR * 2.05), color = c, neon = true, life = 4 })
		local st = { spin = 0 }
		local function put(p, d)
			if ball.Parent then
				local cf = S.face(p, d or Vector3.new(0, 0, -1)) * CFrame.Angles(st.spin, 0, 0)
				ball.CFrame = cf
				cx.CFrame = cf
				cy.CFrame = cf
			end
		end
		S.say(u.model, "UFF... PESA UN QUINTALE!", c, 1.1)
		-- sollevata a fatica, barcollando
		S.anim(1.1, function(a)
			if u.alive and u.root then
				local wob = math.sin(a * 22) * 0.6 * (1 - a * 0.5)
				put(G.pos(u) + UP * (1 + 4 * S.ease.out(a)) + u.root.CFrame.RightVector * wob, u.root.CFrame.LookVector)
			end
		end)
		local P, d
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				P = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
				d = G.flatDir(G.pos(u), P)
				S.warn(P, 5, 1.3, c)
			end },
			{ 1.15, function()
				if not (u.alive and ball.Parent and P) then
					return
				end
				S.say(u.model, "HOP!", c, 0.5)
				local from = ball.Position
				S.anim(0.6, function(a)
					st.spin = st.spin - 0.12
					put(from:Lerp(P + UP * BR, a) + UP * (6 * 4 * a * (1 - a)), d)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TUMP!", c = Color3.new(1, 1, 1), size = 1.3 })
					S.fx("crater", { pos = P, r = 4 })
					S.fx("quake", { pos = P, r = 6 })
					S.shake(P, 1.2)
					S.hit(u, P, 5, 10 * k, { knock = 15, up = 18, slow = 1.5, fx = item.fx, bag = bag })
					-- rimbalza indietro fino a te in due salti
					local home = G.pos(u)
					local mid = S.ground(P:Lerp(home, 0.55)) + UP * BR
					S.anim(0.4, function(a)
						st.spin = st.spin + 0.15
						put((P + UP * BR):Lerp(mid, a) + UP * (3 * 4 * a * (1 - a)), -d)
					end, function()
						S.fx("thud", { pos = mid, r = 1.5 })
						S.anim(0.4, function(a)
							if u.alive then
								st.spin = st.spin + 0.15
								put(mid:Lerp(G.pos(u) + UP * 2, a) + UP * (2 * 4 * a * (1 - a)), -d)
							end
						end, function()
							if not u.alive then
								return
							end
							S.say(u.model, "PRESA!", c, 0.7)
							S.fx("heal", { amt = 6, pos = G.pos(u) })
							G.heal(u, 6 * math.min(k, 1.5), u)
							S.fade(ball, 0.4)
							S.fade(cx, 0.4)
							S.fade(cy, 0.4)
						end)
					end)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pass(ps, item)
		end,
	}
end
