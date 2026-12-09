-- MODULO LUNARE (stella L, strike): sopra il nemico scende piano un modulo d'atterraggio dorato, col getto
-- dei retrorazzi che solleva la polvere (cerchio d'avviso). "ALLUNAGGIO... OPS!": il motore fa "PFUT!", il
-- modulo cade di botto, rimbalza sulle zampe a molla e riatterra (secondo cerchio). Poi conto alla
-- rovescia: la parte di sopra riparte verso il cielo ("SI RIPARTE!") e la fiammata del decollo lancia in
-- aria chi e' sotto. Per terra resta la base dorata con le quattro zampe.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 185, 60)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local FLAME = Color3.fromRGB(255, 150, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local cG = item.colors[1] or GOLD
			local cS = item.colors[2] or SILVER
			local cF = G.fxColor(item.fx, FLAME)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 4.5 * z
				local ok, m = pcall(S.model, item, { height = 5 * z })
				local lander = ok and m or S.part({ size = Vector3.new(4, 4, 4) * z, color = cG, mat = "Foil" })
				S.remove(lander, 3.9)
				local flame = S.part({ shape = "Ball", size = Vector3.new(1.4, 3, 1.4) * z, color = cF, neon = true, transp = 0.2, life = 3.9 })
				local st = { y = 30, jet = 1, tilt = 0 }
				S.loop(function(dt, t)
					if not (lander.Parent and S.alive(rec)) then
						return false
					end
					local cf = S.face(P + UP * st.y, d) * CFrame.Angles(st.tilt, 0, math.sin(t * 7) * st.tilt)
					S.place(lander, cf)
					if flame.Parent then
						local f = st.jet * (0.85 + math.random() * 0.3)
						flame.Size = Vector3.new(1.4 * z, 3 * z * f + 0.05, 1.4 * z)
						flame.CFrame = cf * CFrame.new(0, -1.2 * z * f, 0)
						flame.Transparency = st.jet > 0.05 and 0.2 or 1
					end
					return true
				end, 3.9)
				S.warn(P, R, 1.0, cF)
				S.show("smoke", P + UP, { c = cS, n = 6, r = R })
				S.say(lander, "ALLUNAGGIO...", cG, 0.8)
				S.anim(0.8, function(a)
					st.y = 30 - 25 * S.ease.out(a)
				end)
				S.seq({
					{ 0.8, function()
						st.jet = 0
						S.say(lander, "OPS! PFUT!", cF, 0.5)
						S.anim(0.2, function(a)
							st.y = 5 - 5 * a * a
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("thud", { pos = P, r = R })
						S.show("label", P + UP * 7, { tx = "BOING!", c = cG, size = 1.1 })
						S.hit(u, P, R, 6 * k, { knock = 14, fx = item.fx, bag = rec })
						S.warn(P, R, 0.6, cF)
						st.tilt = 0.12
						S.anim(0.6, function(a)
							st.y = 7 * 4 * a * (1 - a)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tilt = 0
						S.fx("quake", { pos = P, r = R + 2 })
						S.hit(u, P, R, 4 * k, { knock = 10, slow = 1, fx = item.fx, bag = rec })
						S.show("count", lander, { n = 2, tx = "VIA!", c = cF })
						S.warn(P, R, 0.9, cF)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- resta la base con le zampe, la parte di sopra decolla
						S.part({ size = Vector3.new(3, 1.4, 3) * z, cf = S.face(P + UP * 1.5 * z, d), color = cG, mat = "Foil", life = 1.8 })
						for i = 1, 4 do
							local a = i * math.pi / 2 + math.pi / 4
							local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2 * z
							S.part({ size = Vector3.new(0.25, 2.7, 0.25) * z, cf = CFrame.lookAt((q + P + UP * 1.5 * z) / 2, P + UP * 1.5 * z) * CFrame.Angles(math.pi / 2, 0, 0), color = cS, life = 1.8 })
						end
						st.jet = 1.6
						S.say(lander, "SI RIPARTE!", cG, 0.8)
						S.fx("blast", { c = cF, pos = P + UP, r = R })
						S.hit(u, P, R, 8 * k, { knock = 10, up = 20, fx = item.fx, bag = rec })
						S.anim(1.0, function(a)
							st.y = 2 + 45 * a * a
						end)
					end },
					{ 3.4, function()
						if lander.Parent then
							S.fade(lander, 0.4)
						end
					end },
				})
			end, "modulo lunare")
		end,
	}
end
