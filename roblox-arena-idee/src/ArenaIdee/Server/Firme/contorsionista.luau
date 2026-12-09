-- CONTORSIONISTA (stella I, transform): ti pieghi come un elastico e i colpi ti passano attraverso, come
-- sempre. In piu' fra te e il nemico spunta una PORTA chiusa: "E' CHIUSA!"... nessun problema! Il tuo
-- doppio di gomma rosa si stende piatto come un foglio, scivola sotto la porta, "STRIZZ...", e dall'altra
-- parte si tira su accanto al nemico allargando braccia e gambe a stella: "STRETCH!". Poi si apre in una
-- SPACCATA lunghissima che lo spazza via (il cerchio avvisa ogni volta) e torna piatto sotto la porta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local VIOLET = Color3.fromRGB(150, 80, 220)
	local WOOD = Color3.fromRGB(150, 100, 60)

	local function limb(p, from, dir, len)
		p.Size = Vector3.new(0.45, 0.45, len)
		p.CFrame = CFrame.lookAt(from + dir * (len / 2), from + dir * len)
	end

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or PINK
		local cB = item.colors[2] or VIOLET
		local c = G.fxColor(item.fx, cA)
		local U = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local D = U:Lerp(P, 0.5)
		local F = P - d * 1.6
		local T = 3.2
		local door = S.part({ size = Vector3.new(3.4, 5.4, 0.4), color = WOOD, mat = "Wood", life = T })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(240, 200, 70), mat = "Metal", life = T })
		local postA = S.part({ size = Vector3.new(0.5, 6.4, 0.6), color = cB, life = T })
		local postB = S.part({ size = Vector3.new(0.5, 6.4, 0.6), color = cB, life = T })
		local flat = S.part({ size = Vector3.new(1.6, 0.15, 3.2), color = cA, life = T })
		local torso = S.part({ size = Vector3.new(1.2, 1.8, 0.6), color = cA, transp = 1, life = T })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cA, transp = 1, life = T })
		local lims = {}
		for i = 1, 4 do
			lims[i] = S.part({ size = Vector3.new(0.45, 0.45, 2), color = (i <= 2) and cA or cB, transp = 1, life = T })
		end
		-- door = porta fuori da terra, f = posizione del foglio piatto, stand = in piedi, star = stella, split = spaccata
		local st = { door = 0, f = U + d * 1.5, thin = 1, stand = false, star = 0, split = 0 }
		S.loop(function()
			if not door.Parent then
				return false
			end
			local dc = CFrame.lookAt(D, D + d) * CFrame.new(0, -6.4 + 6.4 * st.door, 0)
			door.CFrame = dc * CFrame.new(0, 3.5, 0)
			knob.CFrame = dc * CFrame.new(1.2, 3.2, -0.35)
			postA.CFrame = dc * CFrame.new(-1.95, 3.2, 0)
			postB.CFrame = dc * CFrame.new(1.95, 3.2, 0)
			flat.Size = Vector3.new(1.6, 0.05 + 0.1 * st.thin, 3.2)
			flat.CFrame = CFrame.lookAt(st.f + UP * 0.1, st.f + UP * 0.1 + d)
			if st.stand then
				local base = CFrame.lookAt(F, F - d)
				local drop = 1.4 * st.split
				local tc = base * CFrame.new(0, 3.1 - drop, 0)
				torso.CFrame = tc
				head.CFrame = tc * CFrame.new(0, 1.5, 0)
				for i = 1, 2 do
					local sg = (i == 1) and -1 or 1
					local sh = (tc * CFrame.new(sg * 0.75, 0.7, 0)).Position
					local ang = 0.3 + 2.0 * st.star
					local ad = (base:VectorToWorldSpace(Vector3.new(sg * math.sin(ang), -math.cos(ang), 0)))
					limb(lims[i], sh, ad, 2 + 1.6 * st.star)
					local hip = (tc * CFrame.new(sg * 0.35, -0.9, 0)).Position
					local la = 0.1 + 0.45 * st.star + 1.4 * st.split
					local ld = base:VectorToWorldSpace(Vector3.new(sg * math.sin(la), -math.cos(la), 0))
					limb(lims[i + 2], hip, ld, 2.2 + 3.2 * st.split)
				end
			end
			return u.alive
		end, T)
		S.anim(0.3, function(a)
			st.door = S.ease.back(a)
		end)
		S.say(D + UP * 7, "E' CHIUSA!", cB, 0.6)
		S.seq({
			{ 0.3, function()
				S.say(u.model, "NESSUN PROBLEMA!", cA, 0.6)
				local from = st.f
				S.anim(0.4, function(a)
					st.f = from:Lerp(D - d * 1.6, a)
				end)
			end },
			{ 0.45, function()
				S.warn(P, 4, 1.15, c)
			end },
			{ 0.72, function()
				S.say(D + UP * 3, "STRIZZ...", cA, 0.5)
				local from = st.f
				S.anim(0.5, function(a)
					st.f = from:Lerp(F, a)
					st.thin = math.abs(a - 0.4) < 0.3 and 0 or 1
				end)
			end },
			{ 1.25, function()
				st.stand = true
				flat.Transparency = 1
				torso.Transparency = 0
				head.Transparency = 0
				for i = 1, 4 do
					lims[i].Transparency = 0
				end
				S.anim(0.25, function(a)
					st.star = S.ease.back(a)
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", F + UP * 7, { tx = "STRETCH!", c = cA, size = 1.2 })
				S.hit(u, P, 4, 6 * k, { knock = 10, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.65, c)
			end },
			{ 1.9, function()
				S.anim(0.25, function(a)
					st.star = 1 - a
					st.split = S.ease.out(a)
				end)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", F + UP * 5, { tx = "SPACCATA!", c = cB, size = 1.3 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 8 * k, { knock = 24, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.55, function()
				S.say(F + UP * 4, "TA-DAAN!", cA, 0.5)
				S.fade(torso, 0.3)
				S.fade(head, 0.3)
				for i = 1, 4 do
					S.fade(lims[i], 0.3)
				end
				S.anim(0.3, function(a)
					st.door = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			act(ps, item)
		end,
	}
end
