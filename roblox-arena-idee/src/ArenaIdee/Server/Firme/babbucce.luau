-- BABBUCCE (stella L, move): il gran salto che atterra sui nemici resta. Appena tocchi terra ai tuoi lati
-- compaiono due pantofoline morbide con la punta tutta arricciata, che si sgranchiscono: "CIAF CIAF!".
-- Per terra si accende la striscia verso il nemico e una punta si SROTOLA di colpo come una lingua di
-- carnevale, "PRRRT!", fino a dargli un buffetto col pompon; poi l'altra, piu' forte. E si riarricciano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local VIOLET = Color3.fromRGB(150, 70, 200)
	local N = 9

	local function slippers(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cV = item.colors[2] or VIOLET
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 45)
		local O = S.ground(G.pos(u))
		local P = e and S.ground(G.pos(e)) or (O + S.dir(u, ps.aim) * 14)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.0
		local sl = {}
		for i = 1, 2 do
			local o = {
				s = (i == 1) and 1 or -1,
				curl = 1, len = 0.55, idle = true, beads = {},
				body = S.part({ size = Vector3.new(2, 1, 4), color = cV, mat = "Fabric", life = L }),
				heel = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.4, 1.4), color = cV, mat = "Fabric", life = L }),
				trim = S.part({ size = Vector3.new(2.1, 0.3, 1.2), color = cG, life = L }),
			}
			for j = 1, N do
				local last = j == N
				o.beads[j] = S.part({ shape = "Ball", size = last and Vector3.new(1.4, 1.4, 1.4) or Vector3.new(0.7, 0.7, 0.7), color = last and cV or cG, life = L })
			end
			sl[i] = o
		end
		local locks = 0
		S.loop(function(dt, t)
			if not sl[1].body.Parent then
				return false
			end
			-- le pantofole ti seguono e guardano il nemico, tranne mentre una punta prende la mira
			if locks == 0 and u.alive then
				O = S.ground(G.pos(u))
				if e and e.alive then
					local nd = G.flatDir(O, G.pos(e))
					if nd.Magnitude > 0.1 then
						d = nd
						side = Vector3.new(-d.Z, 0, d.X)
					end
				end
			end
			for i = 1, 2 do
				local o = sl[i]
				local base = S.face(O + side * (o.s * 2.2) + UP * 0.5, d)
				local cu = o.curl + (o.idle and 0.12 * math.sin(t * 9 + i * 2) or 0)
				o.body.CFrame = base
				o.heel.CFrame = base * CFrame.new(0, 0.1, 1.8)
				o.trim.CFrame = base * CFrame.new(0, 0.55, 0.6)
				-- la punta: catena di palline che si arriccia all'insu' (curl) o si stende (curl = 0)
				local p = (base * CFrame.new(0, 0.2, -2)).Position
				local h = 0
				for j = 1, N do
					h = h + cu * (0.55 + j * 0.12)
					local dirj = d * math.cos(h) + UP * math.sin(h)
					p = p + dirj * o.len
					o.beads[j].CFrame = CFrame.new(p)
				end
				o.tip = p
			end
			return true
		end, L)
		S.say(u.model, "CIAF CIAF!", cG, 0.7)
		local function unroll(i, dmg, big)
			local o = sl[i]
			locks = locks + 1
			if e and e.alive then
				P = S.ground(G.pos(e))
			end
			local A = O + side * (o.s * 2.2)
			local dd = d
			local lane = S.part({ size = Vector3.new(2.2, 0.06, 15), color = c, neon = true, transp = 0.55, life = 0.7, cf = S.face(A + d * 9.5 + UP * 0.08, d) })
			S.warn(P, big and 4 or 3, 0.65, c)
			G.after(0.6, function()
				if lane.Parent then
					S.fade(lane, 0.1)
				end
				if not u.alive then
					return
				end
				S.show("label", A + d * 8 + UP * 4, { tx = big and "PRRRRT!!" or "PRRRT!", c = cG, size = big and 1.3 or 1 })
				o.idle = false
				S.anim(0.18, function(a)
					o.curl = 1 - a
					o.len = 0.55 + (1.75 - 0.55) * a
				end, function()
					if not u.alive then
						return
					end
					local from = A + UP * 0.7
					local ee = S.enemy(u, 80)
					G.report("DBG", tostring(i) .. " e " .. tostring(ee and (G.pos(ee) - from)) .. " u " .. tostring(G.pos(u) - from) .. " dd " .. tostring(dd))
					S.sweep(u, from, from + dd * 16, big and 3 or 2.5, dmg * k, { knock = big and 32 or 10, up = big and 8 or 0, fx = item.fx, bag = bag }, {})
					S.show("sparkle", (o.tip or P) + UP, { c = cG, n = 6 })
					G.after(0.35, function()
						locks = locks - 1
						S.anim(0.3, function(a)
							o.curl = S.ease.back(a)
							o.len = 1.75 - (1.75 - 0.55) * a
						end, function()
							o.idle = true
						end)
					end, "babbucce arriccia")
				end)
			end, "babbucce srotola")
		end
		S.seq({
			{ 0.25, function()
				unroll(1, 5)
			end },
			{ 1.2, function()
				unroll(2, 8, true)
			end },
			{ 2.5, function()
				S.say(O + UP * 4, "RIARRICCIATE!", cV, 0.5)
				for i = 1, 2 do
					for _, p in pairs(sl[i]) do
						if typeof(p) == "Instance" then
							S.fade(p, 0.3)
						end
					end
					for j = 1, N do
						S.fade(sl[i].beads[j], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- aspetta l'atterraggio del gran salto
			G.after(1.0, function()
				slippers(ps, item)
			end, "babbucce")
		end,
	}
end
