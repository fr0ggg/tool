-- MOLTIPLICAZIONE (stella P, bomb): il "per" che esplode in cinque bombette resta. In piu' sotto il nemico
-- spunta una cassetta di legno che lo solleva, e poi la torre si moltiplica: "PER DUE!" le cassette
-- diventano due, "PER QUATTRO!", "PER OTTO!": una torre altissima che traballa (ogni volta il cerchio
-- avvisa). "TROPPO ALTA!": la torre si piega e crolla lunga distesa in avanti come un albero tagliato (la
-- striscia per terra mostra dove), "PATATRAC!", e le cassette rimbalzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 140, 80)
	local N = 8
	local H = 2.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(225, 50, 50)
			local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
			local c = G.fxColor(item.fx, cR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = CFrame.lookAt(P, P + d)
				local crates = {}
				for i = 1, N do
					crates[i] = S.part({ size = Vector3.new(H, H, H), color = (i % 2 == 0) and cW or WOOD, mat = "WoodPlanks", life = 3.8, cf = CFrame.new(P - UP * 20) })
				end
				local st = { n = 0, tilt = 0, go = true }
				S.loop(function(dt, t)
					if not (st.go and S.alive(rec)) then
						return false
					end
					local wob = (st.n >= 4) and math.sin(t * 14) * 0.05 * (st.n / N) or 0
					local cf = B * CFrame.Angles(-(st.tilt + wob), 0, 0)
					for i = 1, N do
						local y = (st.n - i + 0.5) * H
						if crates[i].Parent then
							if y < -H then
								crates[i].CFrame = CFrame.new(P - UP * 20)
							else
								crates[i].CFrame = cf * CFrame.new(0, y, 0)
							end
						end
					end
					return true
				end, 3.6)
				-- moltiplica: avviso, poi la torre cresce da sotto e spinge in alto
				local steps = { { 0.6, 1, "UNA CASSETTA..." }, { 1.05, 2, "PER DUE!" }, { 1.5, 4, "PER QUATTRO!" }, { 1.95, 8, "PER OTTO!" } }
				for i = 1, #steps do
					local sp = steps[i]
					G.after(sp[1] - 0.5, function()
						if S.alive(rec) then
							S.warn(P, 2.6, 0.5, c)
						end
					end, "molt avviso")
					G.after(sp[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.n
						S.anim(0.2, function(a)
							st.n = from + (sp[2] - from) * S.ease.out(a)
						end)
						S.show("label", P + UP * (sp[2] * H + 3), { tx = sp[3], c = (i % 2 == 0) and cR or cW, size = 0.8 + i * 0.15 })
						S.fx("thud", { pos = P, r = 2.5 })
						S.hit(u, P, 2.6, 2 * k, { knock = 2, up = 10, fx = item.fx, bag = rec })
					end, "molt cresce")
				end
				-- TROPPO ALTA: la striscia avvisa, poi la torre cade in avanti
				G.after(2.15, function()
					if not S.alive(rec) then
						return
					end
					S.say(crates[1], "TROPPO ALTA!", cR, 0.7)
					local m = P + d * 10 + UP * 0.15
					S.part({ size = Vector3.new(3.2, 0.1, 20), color = c, neon = true, transp = 0.55, life = 0.8, cf = CFrame.lookAt(m, m + d) })
					S.warn(P + d * 10, 3, 0.7, c)
				end, "molt striscia")
				G.after(2.5, function()
					if not S.alive(rec) then
						return
					end
					S.anim(0.4, function(a)
						st.tilt = (math.pi / 2) * a * a
					end)
				end, "molt cade")
				G.after(2.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.go = false
					S.show("label", P + d * 10 + UP * 5, { tx = "PATATRAC!", c = cR, size = 1.4 })
					S.shake(P + d * 10, 1.5)
					S.line(u, P, P + d * 20, 3.2, 9 * k, { knock = 24, up = 6, fx = item.fx, bag = rec })
					for i = 1, N do
						local cr = crates[i]
						if cr.Parent then
							local p0 = cr.Position
							local side = Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and 1 or -1)
							S.fly(cr, p0, S.ground(p0 + side * (3 + i * 0.4)) + UP, 0.45, 3, function()
								S.fade(cr, 0.3)
							end, 1)
						end
					end
				end, "molt fine")
			end, "moltiplicazione")
		end,
	}
end
