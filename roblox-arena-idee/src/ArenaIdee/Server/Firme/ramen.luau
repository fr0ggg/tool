-- RAMEN (stella D, potere): dopo il brodo normale arrivano gli SPAGHETTI TIRATI A MANO. Sopra il nemico piu'
-- vicino compare un grosso cordone di pasta gialla che si allunga, "TIRA...", e si piega in due: le due
-- corde sbattono a terra, "PLAF!". Si tira e si ripiega ancora, 4 spaghetti, poi 8, a ventaglio sempre piu'
-- largo: ogni sbattuta ha il suo cerchio d'avviso. All'ultima, "8 SPAGHETTI!", il ventaglio lo sbalza via
-- e tu ti fai un bel risucchio: "SLURP!" (un po' di cura).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NOODLE = Color3.fromRGB(250, 225, 120)
	local BROTH = Color3.fromRGB(240, 200, 120)
	local STEPS = { { n = 2, r = 3, tx = "PLAF!" }, { n = 4, r = 3.6, tx = "PLAF! PLAF!" }, { n = 8, r = 4.4, tx = "8 SPAGHETTI!" } }

	local function pull(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cN = item.colors[2] or NOODLE
		local c1 = item.colors[1] or BROTH
		local fxc = G.fxColor(item.fx, cN)
		local L = 3.4
		local strands = {}
		for i = 1, 8 do
			strands[i] = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.45, 0.45), color = cN, transp = 1, life = L })
		end
		-- n = spaghetti visibili, len = lunghezza, drop = 0 in alto .. 1 sbattuti a terra, fan = apertura
		local st = { n = 1, len = 4, drop = 0, fan = 0 }
		local P, side
		S.loop(function(dt, t)
			if not strands[1].Parent then
				return false
			end
			if not P then
				return true
			end
			for i = 1, 8 do
				local s = strands[i]
				if i <= st.n then
					s.Transparency = 0
					local off = (st.n > 1) and ((i - 1) / (st.n - 1) - 0.5) or 0
					local yaw = off * st.fan
					local axis = side * math.cos(yaw) + Vector3.new(side.Z, 0, -side.X) * math.sin(yaw)
					local h = 6 * (1 - st.drop) + 0.3 + math.sin(t * 10 + i) * 0.15 * (1 - st.drop)
					local ctr = P + UP * h + Vector3.new(side.Z, 0, -side.X) * off * 0.8 * (1 - st.drop)
					s.Size = Vector3.new(st.len, 0.45, 0.45)
					s.CFrame = CFrame.lookAt(ctr, ctr + axis) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(math.sin(t * 6 + i) * 0.2, 0, 0)
				else
					s.Transparency = 1
				end
			end
			return true
		end, L)
		G.after(0.25, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 32)
			P = S.ground(e and G.pos(e) or S.front(u, 10, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			side = Vector3.new(-d.Z, 0, d.X)
			S.say(P + UP * 8, "TIRA...", c1, 0.5)
			S.anim(0.35, function(a)
				st.len = 4 + 6 * a
			end)
			for j = 1, 3 do
				local stp = STEPS[j]
				local t0 = 0.2 + (j - 1) * 0.85
				G.after(t0, function()
					if not u.alive then
						return
					end
					st.n = stp.n
					st.drop = 0
					st.fan = (j - 1) * 0.6
					S.warn(P, stp.r, 0.6, fxc)
					S.show("label", P + UP * 8.5, { tx = "PIEGA!", c = cN, size = 0.6 })
				end, "ramen piega")
				G.after(t0 + 0.6, function()
					S.anim(0.12, function(a)
						st.drop = a * a
					end)
				end, "ramen giu'")
				G.after(t0 + 0.72, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = stp.tx, c = cN, size = 0.8 + j * 0.15 })
					S.fx("thud", { pos = P, r = stp.r })
					if j < 3 then
						S.hit(u, P, stp.r, 4 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = bag })
					else
						S.shake(P, 0.4)
						S.hit(u, P, stp.r, 8 * k, { knock = 24, up = 14, fx = item.fx, bag = bag })
					end
				end, "ramen plaf")
			end
			G.after(2.95, function()
				for i = 1, 8 do
					S.fade(strands[i], 0.3)
				end
				if u.alive then
					S.say(u.model, "SLURP!", c1, 0.8)
					G.heal(u, 6, u)
					S.fx("heal", { amt = 6, pos = G.pos(u) + UP * 2 })
				end
			end, "ramen slurp")
		end, "ramen")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pull(ps, item)
		end,
	}
end
