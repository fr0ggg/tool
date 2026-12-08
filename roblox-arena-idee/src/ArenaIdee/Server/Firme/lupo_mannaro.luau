-- LUPO MANNARO (stella B, potere): alle tue spalle sorge una luna piena enorme, ti cresce il pelo
-- (ciuffi grigi sulle spalle) e ululi "AUUUUU!": diventi la bestia (trasformazione normale).
-- Per tre volte balzi sul nemico piu' vicino (cerchio giallo dove atterri) e lo graffi a X;
-- alla fine l'ululato alla luna: un anello si allarga (avviso) e chi e' vicino resta paralizzato
-- dalla paura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOON = Color3.fromRGB(245, 240, 200)
	local CLAW = Color3.fromRGB(255, 220, 90)

	local function beast(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.model) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local fur = item.colors[1] or Color3.fromRGB(120, 120, 120)
		local c = G.fxColor(item.fx, CLAW)
		local dir = S.dir(u, ps.aim)
		local p0 = G.pos(u)

		-- 1) luna piena alle spalle
		local moonPos = p0 - dir * 30 + UP * 24
		local moon = S.part({ size = Vector3.new(1, 1, 1), shape = "Ball", color = MOON, neon = true, pos = moonPos, life = 10.5 })
		S.anim(0.8, function(a)
			if moon.Parent then
				local s = 16 * S.ease.back(a)
				moon.Size = Vector3.new(s, s, s)
			end
		end)
		S.say(u.model, "AUUUUUUU!", MOON, 1.6)
		S.show("tint", u, { c = fur, dur = 1 })
		S.fx("aura", { model = u.model, c = fur, r = 4, time = 1.2 })

		-- 2) ciuffi di pelo sulle spalle per tutta la trasformazione
		local tufts = {}
		for i = 1, 4 do
			tufts[i] = S.part({ size = Vector3.new(0.5, 1.2, 0.8), shape = "Wedge", color = fur, life = 10 })
		end
		S.loop(function(dt, t)
			if t > 9.8 or not u.alive then
				for i = 1, #tufts do
					S.remove(tufts[i])
				end
				return false
			end
			local cf = u.root and u.root.CFrame
			if cf then
				for i = 1, #tufts do
					local x = (i - 2.5) * 0.55
					tufts[i].CFrame = cf * CFrame.new(x, 1.3 + math.sin(t * 8 + i) * 0.08, 0.3) * CFrame.Angles(0, math.pi, (i - 2.5) * 0.25)
				end
			end
			return true
		end, 10)

		-- 3) tre balzi con graffio a X
		local function pounce()
			if not (u.alive and u.model) then
				return
			end
			local e = S.enemy(u, 26)
			if not e then
				S.say(u.model, "SNIFF SNIFF...", fur, 0.8)
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, 4, 0.6, c)
			S.say(u.model, "GRRR!", c, 0.6)
			local from = G.pos(u)
			local flat = Vector3.new(P.X - from.X, 0, P.Z - from.Z)
			G.motion(u, "dash", flat / 0.45 + UP * 22, 0.45)
			S.seq({
				{ 0.6, function()
					if not u.alive then
						return
					end
					local me = G.pos(u)
					-- se il balzo non e' arrivato, graffia davanti a se'
					local at = P
					if Vector3.new(me.X - P.X, 0, me.Z - P.Z).Magnitude > 9 then
						at = S.ground(me + G.flatDir(me, P) * 3)
					end
					local look = G.flatDir(me, at)
					if look.Magnitude < 0.1 then
						look = dir
					end
					for s = -1, 1, 2 do
						local slash = S.part({ size = Vector3.new(0.35, 7, 0.35), color = c, neon = true, life = 0.6 })
						slash.CFrame = S.face(at + UP * 2.5, look) * CFrame.Angles(0, 0, math.rad(40 * s))
						S.fade(slash, 0.5)
					end
					S.fx("swing", { model = u.model, c = c })
					S.hit(u, at, 4.5, 7 * k, { knock = 30, fx = item.fx, bag = bag })
					S.show("label", at + UP * 4, { tx = "X!", c = c })
				end },
			})
		end
		S.seq({
			{ 1.2, pounce },
			{ 3.4, pounce },
			{ 5.6, pounce },
		})

		-- 4) ululato finale alla luna: paura
		S.seq({
			{ 7.0, function()
				if not (u.alive and u.model) then
					return
				end
				local at = S.ground(G.pos(u))
				S.warn(at, 16, 0.8, MOON)
				S.say(u.model, "AUUUUUUUUUUU!", MOON, 1.4)
				if moon.Parent then
					S.flash(moon.Position, MOON, 20)
				end
			end },
			{ 7.8, function()
				if not u.alive then
					return
				end
				local at = G.pos(u)
				S.fx("nova", { big = true, pos = S.ground(at), r = 16, c = MOON })
				local list = G.targets(u.team, at, 16)
				S.hit(u, at, 16, 6 * k, { knock = 0, stun = 1.2, bag = bag })
				for i = 1, #list do
					S.say(G.pos(list[i].u) + UP * 3, "!!!", Color3.fromRGB(255, 240, 80), 1)
				end
			end },
			{ 8.8, function()
				if moon.Parent then
					S.fade(moon, 0.8)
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
			beast(ps, item)
		end,
	}
end
