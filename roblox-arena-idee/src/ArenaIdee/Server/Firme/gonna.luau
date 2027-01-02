-- GONNA (stella Q, melee): la giravolta che spazza via chi ti sta intorno resta. Al primo colpo e poi ogni
-- quattro la gonna a ruota fa davvero la RUOTA: si stacca, si mette di taglio e corre rotolando verso il
-- nemico (i cerchi a terra avvisano): "UNA RUOTA!". Dopo averlo travolto si alza sopra di lui e si apre come un
-- PARACADUTE rosa che ondeggia: "SI APRE!". Poi "SVOLAZZO!": il vento sotto la gonna lo solleva in aria tra i petali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local FUCHSIA = Color3.fromRGB(220, 40, 140)

	local function wheel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.gonBusy = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or FUCHSIA
		local c = G.fxColor(item.fx, c1)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local Q = P + d * 2
		local D = 5 * sz
		local L = 2.8
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, D, D), color = c1, mat = "Fabric", life = L })
		local hem = S.part({ shape = "Cylinder", size = Vector3.new(0.4, D + 0.6, D + 0.6), color = c2, mat = "Fabric", life = L })
		local pleats = {}
		for i = 1, 4 do
			pleats[i] = S.part({ size = Vector3.new(0.6, D * 0.95, 0.25), color = c2, mat = "Fabric", life = L })
		end
		local st = { pos = O + d * 2, roll = 0, tilt = 0, sway = 0, h = D / 2, scale = 1 }
		S.loop(function()
			if not disc.Parent then
				return false
			end
			local p = st.pos + UP * st.h
			local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(st.sway, 0, 0) * CFrame.Angles(0, 0, st.tilt) * CFrame.Angles(st.roll, 0, 0)
			local D2 = D * st.scale
			disc.Size = Vector3.new(0.5, D2, D2)
			hem.Size = Vector3.new(0.4, D2 + 0.6, D2 + 0.6)
			disc.CFrame = cf
			hem.CFrame = cf * CFrame.new(-0.15 * (st.scale - 1), 0, 0)
			for i = 1, 4 do
				pleats[i].Size = Vector3.new(0.6, D * 0.95 * st.scale, 0.25)
				pleats[i].CFrame = cf * CFrame.Angles(i * math.pi / 4, 0, 0)
			end
			return true
		end, L)
		S.say(disc, "UNA RUOTA!", c2, 0.8)
		S.warn(O + d * ((P - O).Magnitude * 0.5), 3, 0.6, c)
		S.warn(P, 3.5, 0.75, c)
		local seen = {}
		G.after(0.25, function()
			local last = st.pos
			S.anim(0.55, function(a)
				st.pos = (O + d * 2):Lerp(Q, a)
				st.roll = -a * 12
				if u.alive and a > 0.5 then
					S.sweep(u, last + UP * 2, st.pos + UP * 2, 1.8 * sz, 6 * k, { knock = 20, up = 6, fx = item.fx, bag = bag }, seen)
				end
				last = st.pos
			end, function()
				if not u.alive then
					return
				end
				S.say(Q + UP * 9, "SI APRE!", c1, 0.9)
				S.warn(Q, 4.5 * sz, 1, c)
				-- si alza e si apre in orizzontale come un paracadute che ondeggia
				local P0 = st.pos
				S.anim(1, function(a)
					local b = S.ease.out(math.min(1, a * 1.6))
					st.pos = P0:Lerp(Q, b)
					st.tilt = 1.57 * b
					st.h = D / 2 + 6 * b
					st.scale = 1 + 0.7 * b
					st.sway = math.sin(a * math.pi * 3) * 0.12 * b
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 10, { tx = "SVOLAZZO!", c = c2, size = 1.3 })
					S.show("confetti", Q + UP * 2, { c = c1, n = 16 })
					S.fx("geyser", { c = c, pos = Q, r = 4 })
					local _, list = S.hit(u, Q, 4.5 * sz, 7 * k, { knock = 6, up = 36, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "lift", 1)
					end
					local h0 = st.h
					S.anim(0.6, function(a)
						st.h = h0 + 10 * a
						st.sway = math.sin(a * math.pi * 2) * 0.15
					end)
					for _, p in ipairs({ disc, hem, pleats[1], pleats[2], pleats[3], pleats[4] }) do
						if p.Parent then
							S.fade(p, 0.6)
						end
					end
				end)
			end)
		end, "gonna ruota")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.gonBusy or 0) then
				return
			end
			wheel(ps, item, w)
		end,
	}
end
