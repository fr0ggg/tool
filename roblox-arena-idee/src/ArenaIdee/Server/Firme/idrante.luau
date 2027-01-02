-- IDRANTE (stella H, raggio): il getto potente resta quello di sempre. Al primo colpo e poi ogni tre,
-- accanto al nemico spunta dal marciapiede un idrante con attaccato un tubo da pompiere che si agita da
-- solo come un serpente: "TUBO IMPAZZITO!". Per terra si accende la striscia blu e "SCIAAAF!": il tubo si
-- alza e frusta giu' lungo la striscia. Lo fa tre volte, e l'ultima frustata schizza tutti in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 35)
	local HOSE = Color3.fromRGB(230, 205, 150)
	local WATER = Color3.fromRGB(90, 170, 240)
	local N = 7

	local function lashes(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, WATER)
		local d0 = G.flatDir(G.pos(u), G.pos(e))
		local H = S.ground(G.pos(e) + Vector3.new(-d0.Z, 0, d0.X) * 6)
		local hyd = S.prop("street", "hydrant", { item.colors[1] or RED, item.colors[2] or Color3.fromRGB(200, 200, 205) }, 2.5)
		S.place(hyd, S.face(H, d0))
		S.remove(hyd, 3.6)
		S.fx("uproot", { pos = H, r = 2 })
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.7, 0.7), color = HOSE, mat = "Fabric", life = 3.5 })
		end
		local tip = S.part({ size = Vector3.new(0.6, 0.6, 1), color = Color3.fromRGB(190, 160, 60), mat = "Metal", life = 3.5 })
		local st = { E = H + d0 * 8, lift = 0 }
		local root = H + UP * 1.6
		S.loop(function(dt, t)
			if not (u.alive and tip.Parent) then
				return false
			end
			local prev = root
			for i = 1, N do
				local a = i / N
				local wig = Vector3.new(math.sin(t * 9 + i), 0, math.cos(t * 7 + i)) * 0.6 * (1 - st.lift)
				local p = root:Lerp(st.E + UP * 0.5, a) + UP * (st.lift * 9 * math.sin(a * math.pi * 0.9)) + wig * a
				segs[i].Size = Vector3.new(math.max(0.3, (p - prev).Magnitude), 0.7, 0.7)
				segs[i].CFrame = CFrame.lookAt((p + prev) / 2, p + Vector3.new(0.001, 0, 0.001)) * CFrame.Angles(0, math.rad(90), 0)
				prev = p
			end
			tip.CFrame = CFrame.new(prev)
			return t < 3.3
		end, 3.4)
		S.say(hyd, "TUBO IMPAZZITO!", c, 0.9)
		local function aim(t)
			if not (u.alive and tip.Parent) then
				return nil
			end
			local x = S.enemy(u, 45)
			local P = x and S.ground(G.pos(x)) or st.E
			local dd = G.flatDir(H, P)
			local len = math.min(16, (Vector3.new(P.X - H.X, 0, P.Z - H.Z)).Magnitude + 3)
			local E = H + dd * len
			S.part({ size = Vector3.new(2.6, 0.1, len), color = c, neon = true, transp = 0.5, life = t,
				cf = S.face(H + dd * (len / 2) + UP * 0.1, dd) })
			S.warn(E, 2.5, t, c)
			S.anim(t * 0.8, function(a)
				st.lift = S.ease.out(a)
				st.E = st.E:Lerp(E, a)
			end)
			return E
		end
		local function lash(E, dmg, up, word)
			if not (E and u.alive and tip.Parent) then
				return
			end
			S.anim(0.1, function(a)
				st.lift = 1 - a
			end)
			S.show("label", E + UP * 4, { tx = word, c = c, size = 1 })
			S.fx("line", { c = c, from = H + UP, to = E + UP, w = 1.2 })
			S.fx("beamhit", { c = c, pos = E })
			S.line(u, H + UP, E + UP, 1.6, dmg, { knock = 30, up = up, fx = item.fx, bag = bag })
		end
		local E1, E2, E3
		S.seq({
			{ 0.2, function() E1 = aim(0.6) end },
			{ 0.8, function() lash(E1, 4 * k, 0, "SCIAF!") end },
			{ 1.0, function() E2 = aim(0.6) end },
			{ 1.6, function() lash(E2, 4 * k, 0, "SCIAAF!") end },
			{ 1.8, function() E3 = aim(0.7) end },
			{ 2.5, function()
				lash(E3, 6 * k, 30, "SCIAAAAF!")
				if E3 then
					S.fx("geyser", { c = c, pos = E3, r = 3 })
				end
			end },
			{ 3.0, function()
				if hyd.Parent then
					S.fade(hyd, 0.4)
					for i = 1, N do
						S.fade(segs[i], 0.4)
					end
					S.fade(tip, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			lashes(ps, item)
		end,
	}
end
