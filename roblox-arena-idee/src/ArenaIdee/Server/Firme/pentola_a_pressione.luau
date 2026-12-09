-- PENTOLA A PRESSIONE (stella H, bomb): la pentola atterra e saltella verso il nemico a ogni sbuffo di
-- vapore ("PSST!"), con la valvola che gira e la barra PRESSIONE che si riempie. Al "FIIIII!" si accende
-- il cerchio grande: il coperchio parte come un razzo verso il cielo e la pentola scoppia in un anello di
-- vapore bollente. Poi il coperchio ricade proprio sulla testa del nemico: "CLONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEAM = Color3.fromRGB(240, 240, 245)
	local RED = Color3.fromRGB(210, 40, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6; G.report("DBG", tostring(G.now()) .. " " .. table.concat({tostring(1)}, "") .. " " ..  tostring("DBG start")
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cP = item.colors[1] or Color3.fromRGB(190, 190, 200)
			local c = G.fxColor(item.fx, item.colors[2] or RED)
			local Hp = 2.6 * sz
			local pot = S.model(item, { height = Hp })
			S.remove(pot, 3)
			local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6 * sz, 2.6 * sz), color = cP, mat = "Metal", life = 4.5 })
			local valve = S.part({ size = Vector3.new(0.5, 0.6, 0.5), color = c, life = 4.5 })
			local st = { p = S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 6)), lidFree = false, buzz = 0, lp = nil }
			S.loop(function(dt, t)
				if not (lid.Parent and S.alive(rec)) then
					return false
				end
				if pot.Parent then
					S.place(pot, CFrame.new(st.p) * CFrame.Angles(0, 0, math.sin(t * 50) * 0.06 * st.buzz))
				end
				if not st.lidFree then
					st.lp = st.p + UP * (Hp + 0.2 + math.abs(math.sin(t * 30)) * 0.25 * st.buzz)
				end
				lid.CFrame = CFrame.new(st.lp) * CFrame.Angles(0, 0, math.pi / 2)
				valve.CFrame = CFrame.new(st.lp + UP * 0.5) * CFrame.Angles(0, t * (4 + st.buzz * 20), 0)
				return true
			end, 4.5)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local T = e and S.ground(G.pos(e)) or S.ground(st.p + S.dir(u, rec.ps.aim) * 12)
				local d = G.flatDir(st.p, T)
				local goal = T - d * 1.5
				local start = st.p
				S.show("meter", pot, { tx = "PRESSIONE", c = c, dur = 1.4 })
				-- tre saltelli verso il nemico, uno per sbuffo
				for n = 1, 3 do
					G.after((n - 1) * 0.42, function()
						if not (S.alive(rec) and pot.Parent) then
							return
						end
						st.buzz = n * 0.5
						S.say(pot, "PSST!", STEAM, 0.35)
						S.show("smoke", st.p + UP * (Hp + 1), { c = STEAM, n = 2 })
						local a0 = start:Lerp(goal, (n - 1) / 3)
						local a1 = start:Lerp(goal, n / 3)
						S.anim(0.3, function(a)
							st.p = a0:Lerp(a1, a) + UP * (2.2 * 4 * a * (1 - a))
						end)
					end, "pentola")
				end
				local R = 6.5 * sz
				S.seq({
					{ 1.3, function()
						if not S.alive(rec) then
							return
						end
						st.buzz = 3; G.report("DBG", tostring(G.now()) .. " " .. table.concat({tostring(1)}, "") .. " " ..  tostring("DBG fiii", S.alive(rec), u.alive)
						S.say(pot, "FIIIIII!", STEAM, 0.8)
						S.warn(goal, R, 0.8, c)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.lidFree = true
						local l0 = st.lp
						S.anim(0.45, function(a)
							st.lp = l0 + UP * 26 * S.ease.out(a)
						end)
						S.remove(pot); G.report("DBG", tostring(G.now()) .. " " .. table.concat({tostring(1)}, "") .. " " ..  tostring("DBG boom", goal, e and G.pos(e), R, u.team, e and e.team)
						S.boom(u, goal, R, 12 * k, { knock = 35, up = 12, burn = 1.2, fx = item.fx, bag = rec, c = c })
						S.show("ring", goal + UP, { c = STEAM, r = R })
						S.show("smoke", goal + UP * 2, { c = STEAM, n = 6 })
						S.show("shake", goal, { r = 24, size = 0.8 })
					end },
					-- il coperchio ricade sulla testa del nemico
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = (e and e.alive) and S.ground(G.pos(e)) or goal
						S.warn(Q, 3, 0.75, cP)
						S.seq({ { 0.5, function()
							local l0 = Q + UP * 26
							S.anim(0.25, function(a)
								st.lp = l0:Lerp(Q + UP * 0.3, a * a)
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", Q + UP * 6, { tx = "CLONK!", c = cP, size = 1.2 })
								S.fx("thud", { pos = Q, r = 3 })
								S.hit(u, Q, 3, 6 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
								S.fade(lid, 0.6)
								S.fade(valve, 0.4)
							end)
						end } })
					end },
				})
			end, "pentola a pressione")
		end,
	}
end
