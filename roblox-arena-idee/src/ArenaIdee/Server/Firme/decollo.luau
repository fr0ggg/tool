-- DECOLLO (stella K, move): rombo di motori e ti alzi in volo come un aereo, come sempre. In piu' ti spuntano
-- due alette sulle spalle e accanto al nemico sale dal terreno una MANICA A VENTO a strisce: il tuo decollo
-- la gonfia, "VENTO IN POPPA!", e lei gira sul palo come una lancetta impazzita (il cerchio avvisa), "FLAP!
-- FLAP!". Poi si ferma puntata sul nemico e gli sputa addosso una gran folata: "DECOLLA ANCHE TU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLE = Color3.fromRGB(200, 205, 210)
	local NSEG = 4

	local function windsock(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or Color3.fromRGB(250, 250, 250)
		local cR = item.colors[2] or Color3.fromRGB(225, 50, 50)
		local c = G.fxColor(item.fx, cR)
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(2.6, 0.2, 1.1), color = (i == 1) and cW or cR, life = 1.6 })
		end
		S.loop(function(dt, t)
			if not (wings[1].Parent and u.alive and u.root) then
				return false
			end
			local flap = math.sin(t * 14) * 0.25
			wings[1].CFrame = u.root.CFrame * CFrame.new(-1.9, 0.7, 0.3) * CFrame.Angles(0, 0, -flap)
			wings[2].CFrame = u.root.CFrame * CFrame.new(1.9, 0.7, 0.3) * CFrame.Angles(0, 0, flap)
			return t < 1.5
		end, 1.6)
		S.say(u.model, "ALI APERTE!", cW, 0.6)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local Q = P + Vector3.new(-d.Z, 0, d.X) * 3
			local L = 3.1
			local pole = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = POLE, mat = "Metal", life = L })
			local segs = {}
			for i = 1, NSEG do
				segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.5, 2, 2), color = (i % 2 == 1) and cR or cW, mat = "Fabric", life = L })
			end
			-- h = altezza del palo, inf = gonfiaggio (0 floscia, 1 dritta), yaw = direzione, spd = giri
			local st = { h = 0.2, inf = 0, yaw = math.atan2(d.Z, d.X), spd = 0 }
			S.loop(function(dt, t)
				if not pole.Parent then
					return false
				end
				st.yaw = st.yaw + st.spd * dt
				pole.CFrame = CFrame.new(Q + UP * (st.h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				local top = Q + UP * st.h
				local droop = (1 - st.inf) * 1.3 + math.sin(t * 11) * 0.06 * st.inf
				local dv = Vector3.new(math.cos(st.yaw) * math.cos(droop), -math.sin(droop), math.sin(st.yaw) * math.cos(droop))
				for i = 1, NSEG do
					local D = 2 - 0.3 * i
					local cpos = top + dv * ((i - 0.5) * 1.5 + 0.2)
					segs[i].Size = Vector3.new(1.5, D, D)
					segs[i].CFrame = CFrame.lookAt(cpos, cpos + dv) * CFrame.Angles(0, math.pi / 2, 0)
				end
				return t < L - 0.05
			end, L)
			S.anim(0.35, function(a)
				st.h = 0.2 + 3.3 * S.ease.back(a)
			end)
			S.fx("uproot", { pos = Q, r = 3 })
			S.warn(Q, 7, 1.15, c)
			S.seq({
				{ 0.35, function()
					S.say(segs[1], "VENTO IN POPPA!", cR, 0.7)
					S.anim(0.3, function(a)
						st.inf = S.ease.out(a)
					end)
				end },
				{ 0.6, function()
					st.spd = 13
				end },
				{ 1.05, function()
					if u.alive then
						S.say(segs[3], "FLAP!", cW, 0.3)
						S.hit(u, Q, 7, 2 * k, { knock = 8, fx = item.fx, bag = bag })
					end
				end },
				{ 1.5, function()
					if u.alive then
						S.say(segs[3], "FLAP!", cW, 0.3)
						S.hit(u, Q, 7, 3 * k, { knock = 8, fx = item.fx, bag = bag })
					end
					st.spd = 0
					local tgt = math.atan2(P.Z - Q.Z, P.X - Q.X)
					local y0 = st.yaw % (math.pi * 2)
					if tgt < y0 - math.pi then
						tgt = tgt + math.pi * 2
					end
					S.anim(0.25, function(a)
						st.yaw = y0 + (tgt - y0) * S.ease.out(a)
					end)
					S.warn(P, 3.8, 0.75, c)
					S.say(segs[NSEG], "MIRA...", cR, 0.5)
				end },
				{ 2.25, function()
					S.anim(0.3, function(a)
						st.inf = 1 - 0.8 * a
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "DECOLLA ANCHE TU!", c = cR, size = 1.1 })
					S.fx("cone", { c = cW, dir = (P - Q).Unit, from = Q + UP * 3.5, range = 6 })
					S.show("smoke", P + UP, { c = cW, n = 6 })
					S.hit(u, P, 3.8, 6 * k, { knock = 14, up = 28, fx = item.fx, bag = bag })
				end },
				{ 2.75, function()
					S.fade(pole, 0.3)
					for i = 1, NSEG do
						S.fade(segs[i], 0.3)
					end
				end },
			})
		end, "decollo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			windsock(ps, item)
		end,
	}
end
