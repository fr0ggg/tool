-- CALAMITA (stella B, arma): a ogni uso (si ricarica piano) la calamita ronza ("ZZZMMM..."):
-- attira verso di te i nemici vicini e i pezzi di metallo sparsi per terra (chiavi, ingranaggi, lattine),
-- che ti girano attorno. Poi "INVERTO!": diventi blu, attorno a te si segna il cerchio e con un "BOING!"
-- tutti vengono sparati via, e i pezzi di metallo volano addosso ai nemici.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(240, 50, 50)
	local BLUE = Color3.fromRGB(60, 130, 255)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local JUNK = { { "tool", "wrench" }, { "tool", "gear" }, { "can", "" }, { "key", "" } }

	local function magnet(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local R = 20 * sz
		local burst = 9 * sz
		local cRed = item.colors[1] or RED
		item.ready = math.max(item.ready or 0, G.now() + 3.2)

		-- 1) attira: campo rosso, nemici e metallo verso di te
		S.say(u.model, "ZZZMMM...", cRed, 1)
		S.show("ring", u.model, { c = cRed, r = R, dur = 1.2 })
		S.fx("force", { c = cRed, mode = "pull", model = u.model, pos = G.pos(u), r = R, time = 1.2 })
		local junk = {}
		local center = G.pos(u)
		for i = 1, #JUNK do
			local a = (i / #JUNK) * math.pi * 2 + math.random()
			local p = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * (R * 0.8)) + UP * 0.5
			local m = S.prop(JUNK[i][1], JUNK[i][2], { STEEL, Color3.fromRGB(120, 120, 130) }, 1.3)
			S.place(m, CFrame.new(p))
			junk[i] = { m = m, from = p, ang = a }
		end
		local t0 = G.now()
		S.anim(1.2, function(a, dt)
			if not (u.alive and u.root) then
				return
			end
			local me = u.root.Position
			local list = G.targets(u.team, me, R)
			for i = 1, #list do
				local o = list[i].u
				if list[i].d > 3.5 then
					local d = me - G.pos(o)
					G.pull(o, Vector3.new(d.X, 0, d.Z).Unit * 14 * dt)
				end
			end
			for i = 1, #junk do
				local j = junk[i]
				if j.m.Parent then
					local orbit = me + Vector3.new(math.cos(j.ang + (G.now() - t0) * 5), 0.5, math.sin(j.ang + (G.now() - t0) * 5)) * 3.5
					S.place(j.m, CFrame.new(j.from:Lerp(orbit, S.ease.inOut(a))) * CFrame.Angles(a * 8, a * 5, 0))
				end
			end
		end)

		S.seq({
			-- 2) inversione: blu e cerchio d'avviso
			{ 1.2, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "INVERTO!", BLUE, 0.7)
				S.show("tint", u.model, { c = BLUE, dur = 0.8 })
				S.warn(S.ground(u.root.Position), burst, 0.6, BLUE)
				-- i pezzi restano in orbita, intanto si segna dove voleranno
				local targets = G.targets(u.team, u.root.Position, 26)
				for i = 1, #junk do
					local j = junk[i]
					local t = targets[((i - 1) % math.max(1, #targets)) + 1]
					if t then
						j.land = S.ground(G.pos(t.u))
					else
						j.land = S.ground(u.root.Position + Vector3.new(math.cos(j.ang), 0, math.sin(j.ang)) * 16)
					end
					S.warn(j.land, 2.5, 1.0, BLUE)
				end
				local t1 = G.now()
				S.anim(0.6, function()
					if not (u.alive and u.root) then
						return
					end
					local me = u.root.Position
					for i = 1, #junk do
						local j = junk[i]
						if j.m.Parent then
							local ang = j.ang + (G.now() - t0) * 9
							S.place(j.m, CFrame.new(me + Vector3.new(math.cos(ang), 0.5, math.sin(ang)) * 3.5) * CFrame.Angles(G.now() - t1, 0, 0))
						end
					end
				end)
			end },
			-- 3) BOING!
			{ 1.8, function()
				if not (u.alive and u.root) then
					for i = 1, #junk do
						S.remove(junk[i].m)
					end
					return
				end
				local me = u.root.Position
				S.show("label", me, { tx = "BOING!", c = BLUE })
				S.fx("nova", { pos = me, r = burst, c = BLUE })
				-- come la vecchia firma: chi e' vicino perde l'arma che ha in mano (attirata via)
				local near = G.targets(u.team, me, burst)
				for i = 1, #near do
					local o = near[i].u
					local tps = o.player and G.players[o.player]
					if tps and tps.weapon and G.Ideas and G.Ideas.dropWeapon then
						G.Ideas.dropWeapon(tps)
						S.say(G.pos(o) + UP * 2, "LA MIA ARMA!", STEEL, 0.9)
					end
				end
				S.hit(u, S.ground(me), burst, 9 * k, { bag = w, fx = item.fx, knock = 110, up = 30 })
				for i = 1, #junk do
					local j = junk[i]
					if j.m.Parent then
						local from = S.cf(j.m).Position
						S.fly(j.m, from, j.land + UP * 0.5, 0.4, 4, function()
							S.hit(u, j.land, 2.5, 4 * k, { bag = w, fx = item.fx, knock = 30 })
							S.fx("hit", { pos = j.land, c = STEEL })
							S.fade(j.m, 0.4)
						end, 2)
					end
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			-- la calamita si ricarica piano: ogni uso e' la mossa intera
			if not w then
				return false
			end
			return magnet(ps, item, w)
		end,
	}
end
