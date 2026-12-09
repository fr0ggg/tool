-- VOLO SUPERSONICO (stella Q, move): sfrecci in volo radente come sempre, cosi' veloce che sopra di te la
-- lancetta del tachimetro va a "MACH 1... MACH 2!" e lungo la strada restano appesi tre anelli bianchi di
-- vapore. Poi... silenzio. "IL SUONO E' RIMASTO INDIETRO!": la scia si accende per terra (l'avviso) e il
-- BOOM arriva in ritardo, correndo lungo tutta la tua scia, "BUUUM!", fa scoppiare gli anelli uno dopo
-- l'altro e sbalza di lato chi c'era vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 90, 230)
	local RED = Color3.fromRGB(230, 50, 50)
	local VAPOR = Color3.fromRGB(240, 245, 255)

	local function fly(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, VAPOR)
		local A = G.pos(u)
		local lv = u.root.CFrame.LookVector
		local d = Vector3.new(lv.X, 0, lv.Z)
		d = d.Magnitude > 0.01 and d.Unit or Vector3.new(0, 0, -1)
		local dist = (item.p and item.p.dist or 60) * (item.speedMul or 1)
		S.show("meter", u, { tx = "MACH", c = cB, dur = 0.5 })
		S.say(u.model, "MACH 1...", cB, 0.3)
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 5, 5), color = VAPOR, transp = 1, life = 2.4 })
		end
		for i = 1, 3 do
			S.seq({ { i * 0.09, function()
				if not u.alive then
					return
				end
				local p = G.pos(u)
				if (p - A).Magnitude < i * 5 then
					p = A + d * (dist * i / 4)
				end
				rings[i].CFrame = S.face(p + UP * 1, d) * CFrame.Angles(0, math.pi / 2, 0)
				rings[i].Transparency = 0.45
				if i == 2 then
					S.say(u.model, "MACH 2!", cR, 0.4)
				end
			end } })
		end
		S.seq({ { 0.45, function()
			if not u.alive then
				return
			end
			local B = G.pos(u)
			if (B - A).Magnitude < 10 then
				B = A + d * dist
			end
			B = S.ground(B)
			local A0 = S.ground(A)
			local len = (B - A0).Magnitude
			local dd = G.flatDir(A0, B)
			if dd.Magnitude < 0.1 then
				dd = d
			end
			local n = math.max(3, math.floor(len / 10))
			for i = 0, n do
				S.warn(A0 + dd * (len * i / n), 4.5, 1.15, c)
			end
			S.say(u.model, "IL SUONO E' RIMASTO INDIETRO!", cB, 1)
			local seen = {}
			local prev = A0
			local popped = {}
			local lastFx = -1
			S.seq({ { 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", A0:Lerp(B, 0.5) + UP * 7, { tx = "BUUUM!", c = cR, size = 1.6 })
				S.anim(0.45, function(a)
					local cur = A0:Lerp(B, a)
					local list = S.sweep(u, prev + UP * 2, cur + UP * 2, 4.5, 10 * k, { knock = 0, up = 14, stun = 0.3, fx = item.fx, bag = bag }, seen)
					for j = 1, #list do
						local o = list[j]
						local away = G.flatDir(cur, G.pos(o))
						local sdir = Vector3.new(-dd.Z, 0, dd.X)
						if away:Dot(sdir) < 0 then
							sdir = -sdir
						end
						G.knock(o, sdir * 45)
					end
					if a - lastFx >= 0.2 then
						lastFx = a
						S.fx("pulse", { c = c, pos = cur + UP, r = 3 })
					end
					prev = cur
					for r = 1, 3 do
						if not popped[r] and rings[r].Parent and rings[r].Transparency < 1 then
							local rp = rings[r].Position
							if (Vector3.new(rp.X, 0, rp.Z) - Vector3.new(A0.X, 0, A0.Z)).Magnitude <= len * a + 1 then
								popped[r] = true
								rings[r].Transparency = 1
								S.fx("pop", { c = VAPOR, pos = rp, r = 3 })
							end
						end
					end
				end)
				S.shake(A0:Lerp(B, 0.5), 1)
			end } })
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			fly(ps, item)
		end,
	}
end
