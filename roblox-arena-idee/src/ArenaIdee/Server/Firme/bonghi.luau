-- BONGHI (stella L, aura): il ritmo che fa ballare i nemici vicini resta. In piu' davanti a te salta fuori
-- una coppia di bonghi giganti, uno grande e uno piccolo legati insieme, che arrivano dal nemico FACENDO LA
-- RUOTA: un tamburo scavalca l'altro a ogni passo, "TOC!" "TUM!" "TOC!", e ogni atterraggio ha il suo
-- cerchio. Arrivati da lui saltano in alto insieme e ricadono: "TUM-TUM!", e chi c'e' sotto balla confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 100, 55)
	local HIDE = Color3.fromRGB(240, 220, 180)
	local BAND = Color3.fromRGB(230, 170, 40)

	local function drum(cW, r)
		return {
			body = S.part({ shape = "Cylinder", size = Vector3.new(3, r * 2, r * 2), color = cW, mat = "Wood", life = 3.6 }),
			top = S.part({ shape = "Cylinder", size = Vector3.new(0.2, r * 2 + 0.2, r * 2 + 0.2), color = HIDE, mat = "Fabric", life = 3.6 }),
			band = S.part({ shape = "Cylinder", size = Vector3.new(0.4, r * 2 + 0.25, r * 2 + 0.25), color = BAND, mat = "Metal", life = 3.6 }),
		}
	end
	local function placeDrum(dr, cf)
		dr.body.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
		dr.top.CFrame = cf * CFrame.new(0, 1.55, 0) * CFrame.Angles(0, 0, math.pi / 2)
		dr.band.CFrame = cf * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
	end

	local function roll(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, BAND)
		local O = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = O + d * 1.5
		local dist = (P - F).Magnitude
		local n = math.clamp(math.floor(dist / 4.5 + 0.5) - 1, 1, 4)
		local D = math.clamp(dist / (n + 1), 2.5, 7)
		local function spot(i)
			return F + d * D * (i + 1) + UP * 1.5
		end
		local drums = { drum(cW, 1.9), drum(cW, 1.5) }
		local bar = S.part({ size = Vector3.new(0.5, 0.5, D), color = BAND, mat = "Metal", life = 3.6 })
		-- st.piv = indice del tamburo fermo, st.a = avanzamento del passo (0..1), st.i = passo
		local st = { i = 0, a = 1, piv = 1, y = 0 }
		local pos = { spot(-1), spot(0) }
		S.loop(function(dt, t)
			if not bar.Parent then
				return false
			end
			local mv = 3 - st.piv
			local pv = pos[st.piv]
			local ang = math.pi * st.a
			if st.a < 1 then
				pos[mv] = pv + (-d * math.cos(ang) + UP * math.sin(ang)) * D
			end
			local roll0 = (st.i - 1 + st.a) * math.pi
			for j = 1, 2 do
				placeDrum(drums[j], CFrame.new(pos[j] + UP * st.y) * CFrame.fromAxisAngle(side, -roll0))
			end
			local a, b = pos[1] + UP * st.y, pos[2] + UP * st.y
			bar.CFrame = CFrame.lookAt((a + b) / 2, b)
			return t < 3.6
		end, 3.6)
		S.say(u.model, "A RITMO!", c, 0.6)
		local T = 0.3
		for i = 1, n do
			G.after(T + (i - 1) * 0.5, function()
				st.i = i
				st.piv = (i % 2 == 1) and 2 or 1
				st.a = 0
				S.warn(S.ground(spot(i)), 2.8, 0.5, c)
				S.anim(0.5, function(a)
					st.a = a
				end, function()
					if not u.alive then
						return
					end
					local q = S.ground(spot(i))
					S.show("label", q + UP * 5, { tx = (i % 2 == 1) and "TOC!" or "TUM!", c = c, size = 1 })
					S.fx("thud", { pos = q, r = 2.5 })
					S.hit(u, q, 2.8, 2 * k, { knock = 6, fx = item.fx, bag = bag })
				end)
			end, "bonghi")
		end
		local T2 = T + n * 0.5
		local Q = S.ground(spot(n)):Lerp(S.ground(spot(n - 1)), 0.5)
		S.seq({
			{ T2, function()
				S.warn(Q, 4.8, 0.7, c)
				S.anim(0.7, function(a)
					st.y = math.sin(a * math.pi) * 7
				end)
			end },
			{ T2 + 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 6, { tx = "TUM-TUM!", c = c, size = 1.4 })
				S.show("glyphs", Q + UP * 2, { tx = "♪", c = c, n = 6, mode = "rise" })
				S.shake(Q, 0.6)
				local _, list = S.hit(u, Q, 4.8, 9 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 2.5)
				end
			end },
			{ T2 + 1.05, function()
				S.fade(bar, 0.35)
				for j = 1, 2 do
					S.fade(drums[j].body, 0.35)
					S.fade(drums[j].top, 0.35)
					S.fade(drums[j].band, 0.35)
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
			G.after(0.2, function()
				roll(ps, item)
			end, "bonghi")
		end,
	}
end
