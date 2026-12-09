-- STATUA DELL'EROE (stella Q, build): la statua di un eroe inventato, in posa sul piedistallo, ti ricarica
-- come sempre. In piu' accanto al nemico spunta da terra la sua sorellina di pietra, che vuole giocare a
-- "UN, DUE, TRE... STELLA!": mentre conta si avvicina saltellando, e a ogni "STELLA!" si blocca in una posa
-- diversa (e chi le sta vicino si blocca un attimo anche lui). Al terzo "STELLA!" e' arrivata, il cerchio si
-- accende e "PRESO!": gli da' una spintarella di pietra che lo sbalza via. Poi torna seria e se ne va sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(170, 165, 155)
	local BRONZE = Color3.fromRGB(180, 120, 60)
	local GOLD = Color3.fromRGB(245, 205, 80)
	local POSES = { { 0.7, 0.15 }, { -0.8, -0.2 }, { 0.3, 0.3 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[2] or STONE
			local cB = item.colors[1] or BRONZE
			local c = G.fxColor(item.fx, GOLD)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local B0 = S.ground(P + side * 8)
				local steps = { B0:Lerp(P, 0.38), B0:Lerp(P, 0.7), P + side * 1.8 }
				local ok, m = pcall(S.prop, "structure", "statue", { cS, cB }, 5)
				if not (ok and m) then
					return
				end
				S.remove(m, 4.2)
				local plate = S.part({ size = Vector3.new(2.6, 0.5, 2.6), color = cB, mat = "Metal", life = 4.2 })
				local st = { pos = B0 + UP * -5, yaw = 0, lean = 0 }
				S.loop(function()
					if not m.Parent then
						return false
					end
					local look = Vector3.new(P.X, st.pos.Y, P.Z)
					if (look - st.pos).Magnitude < 0.2 then
						look = st.pos - side
					end
					local cf = CFrame.lookAt(st.pos, look) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(-st.lean, 0, 0)
					S.place(m, cf * CFrame.new(0, 0.5, 0))
					plate.CFrame = cf * CFrame.new(0, 0.25, 0)
					return S.alive(rec)
				end, 4.2)
				S.anim(0.35, function(a)
					st.pos = B0 + UP * (-5 * (1 - S.ease.out(a)))
				end)
				S.say(B0 + UP * 7, "GIOCHIAMO?", GOLD, 0.5)
				-- tre giri di "UN, DUE, TRE... STELLA!"
				for i = 1, 3 do
					local t0 = 0.45 + (i - 1) * 0.7
					G.after(t0, function()
						if not (S.alive(rec) and m.Parent) then
							return
						end
						S.show("label", P + UP * 8, { tx = "UN, DUE, TRE...", c = Color3.new(1, 1, 1), size = 0.8 })
						if i == 3 then
							S.warn(P, 3.6, 0.85, c)
						end
						local from = st.pos
						local to = steps[i]
						st.yaw, st.lean = 0, 0
						S.anim(0.35, function(a)
							st.pos = from:Lerp(to, a) + UP * (2.5 * math.sin(a * math.pi))
						end, function()
							S.fx("thud", { pos = to, r = 1.5 })
						end)
					end, "statua passo")
					G.after(t0 + 0.45, function()
						if not (S.alive(rec) and m.Parent) then
							return
						end
						st.yaw, st.lean = POSES[i][1], POSES[i][2]
						S.show("label", P + UP * 8.5, { tx = "STELLA!", c = GOLD, size = 1.1 })
						local list = S.targets(u.team, st.pos, 5)
						for j = 1, #list do
							S.status(list[j].u, "slow", 0.6)
						end
					end, "statua stella")
				end
				-- "PRESO!": spintarella di pietra
				G.after(2.7, function()
					if not (S.alive(rec) and u.alive and m.Parent) then
						return
					end
					st.yaw = 0
					local from = st.pos
					S.anim(0.15, function(a)
						st.lean = 0.5 * a
						st.pos = from:Lerp(P + side * 0.8, a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PRESO!", c = GOLD, size = 1.4 })
						S.show("sparkle", P + UP * 3, { c = GOLD, c2 = cS, n = 12 })
						S.hit(u, P, 3.6, 10 * k, { knock = 22, up = 6, stun = 0.4, fx = item.fx, bag = rec })
						S.anim(0.3, function(a)
							st.lean = 0.5 * (1 - a)
						end)
					end)
				end, "statua preso")
				G.after(3.4, function()
					if not m.Parent then
						return
					end
					S.say(m, "...", cS, 0.5)
					local from = st.pos
					S.anim(0.6, function(a)
						st.pos = from + UP * (-5.5 * a)
					end)
				end, "statua via")
			end, "statua_eroe")
		end,
	}
end
