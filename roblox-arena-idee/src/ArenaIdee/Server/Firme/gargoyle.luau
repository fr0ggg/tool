-- GARGOYLE (stella D, potere): diventi la statua di pietra come sempre, ma da GUARDIANO. Sulla schiena
-- spuntano due ali di pietra chiuse e resti immobile ("..."). Quando un nemico si avvicina gli occhi si
-- accendono di rosso, le ali si spalancano e un cerchio segna il punto (avviso): balzi giu' e lo schiacci
-- "CRAC!" con un cratere. Poi richiudi le ali, gli occhi si spengono e torni statua. Fino a tre agguati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(125, 125, 118)
	local EYE = Color3.fromRGB(255, 60, 40)

	local function guard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or STONE
		local wings, eyes = {}, {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(0.3, 2.4, 2.4), shape = "Wedge", color = c, mat = "Slate", life = 9.5 })
			eyes[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.35), shape = "Ball", color = EYE, neon = true, transp = 1, life = 9.5 })
		end
		local st = { open = 0, busy = false, n = 0, cool = G.now() + 0.6 }
		S.say(u.model, "...", c, 1.2)
		S.show("smoke", u, { c = c, n = 6 })

		local function setOpen(to, time)
			local from = st.open
			S.anim(time, function(a)
				st.open = from + (to - from) * S.ease.out(a)
			end)
		end

		local function ambush(e)
			st.busy = true
			local spot = S.ground(G.pos(e))
			for i = 1, 2 do
				eyes[i].Transparency = 0
			end
			setOpen(1, 0.3)
			S.say(u.model, "...!", EYE, 0.8)
			S.warn(spot, 4, 0.65, EYE)
			S.seq({
				{ 0.35, function()
					if u.alive and u.root then
						local d = spot - G.pos(u)
						local flat = Vector3.new(d.X, 0, d.Z)
						G.motion(u, "dash", flat / 0.3 + UP * 8, 0.3)
					end
				end },
				{ 0.65, function()
					if not (u.alive and u.root) then
						return
					end
					S.fx("crater", { pos = spot, r = 4 })
					S.fx("quake", { pos = spot, r = 9 })
					S.show("label", spot + UP * 4, { tx = "CRAC!", c = c })
					S.hit(u, spot, 4, 10 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = bag })
				end },
				{ 1.3, function()
					setOpen(0, 0.4)
					for i = 1, 2 do
						eyes[i].Transparency = 1
					end
					if u.alive then
						S.say(u.model, "...", c, 0.8)
					end
					st.n = st.n + 1
					st.cool = G.now() + 1.4
					st.busy = false
				end },
			})
		end

		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 9 then
				for i = 1, 2 do
					S.remove(wings[i])
					S.remove(eyes[i])
				end
				return false
			end
			local cf = u.root.CFrame
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local ang = math.rad(10 + 70 * st.open) + math.sin(t * 9) * 0.06 * st.open
				wings[i].CFrame = cf * CFrame.new(s * 0.4, 0.9, 0.6) * CFrame.Angles(0, 0, s * ang) * CFrame.new(s * 0.2, 1.1, 0.4)
				eyes[i].CFrame = cf * CFrame.new(s * 0.22, 1.55, -0.55)
			end
			if not st.busy and st.n < 3 and G.now() > st.cool then
				local e = S.enemy(u, 18)
				if e then
					ambush(e)
				end
			end
			return true
		end, 10)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			guard(ps, item)
		end,
	}
end
