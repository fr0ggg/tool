-- BACCHETTA DELLA FATA (stella G, arma): le stelline normali restano. Al primo colpo e poi ogni 4 agiti
-- la bacchetta ("FATINE, A ME!") e ne escono tre fatine luminose che volano dal nemico e lo afferrano tutte
-- insieme per portarlo via in volo (il cerchio e' l'avviso): "OOF... PESA!". Sbattono le ali come matte e
-- riescono ad alzarlo un pochino... poi "OPS!": mollano la presa tutte e tre, lui ricade giu' e chi e'
-- dentro si rimpicciolisce. Le fatine tornano da te sbuffando e ti curano un pochino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 200)
	local SILVER = Color3.fromRGB(225, 230, 245)

	local function lift(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or PINK
		local wing = item.colors[2] or SILVER
		local fxc = G.fxColor(item.fx, c)
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 35)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 14, ps.aim)
		local R = 3 * math.clamp(item.size or 1, 0.8, 1.4)
		local fairies = {}
		for i = 1, 3 do
			fairies[i] = {
				body = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 3.2 }),
				wl = S.part({ size = Vector3.new(0.9, 0.6, 0.06), color = wing, transp = 0.35, mat = "Glass", life = 3.2 }),
				wr = S.part({ size = Vector3.new(0.9, 0.6, 0.06), color = wing, transp = 0.35, mat = "Glass", life = 3.2 }),
			}
		end
		local function put(f, p, t, face, flapSpd)
			if not f.body.Parent then
				return
			end
			local cf = CFrame.lookAt(p, p + face)
			local flap = math.sin(t * flapSpd) * 0.7
			f.body.CFrame = cf
			f.wl.CFrame = cf * CFrame.new(-0.35, 0.2, 0.2) * CFrame.Angles(0, flap, 0) * CFrame.new(-0.45, 0, 0)
			f.wr.CFrame = cf * CFrame.new(0.35, 0.2, 0.2) * CFrame.Angles(0, -flap, 0) * CFrame.new(0.45, 0, 0)
		end
		S.say(u.model, "FATINE, A ME!", c, 0.8)
		S.show("sparkle", u, { c = c, n = 8 })
		S.warn(P, R, 1, fxc)
		local hand = G.pos(u) + UP * 2
		-- h = di quanto lo stanno alzando (solo per le fatine: il colpo usa "up")
		local st = { phase = "go", h = 0, grabbed = nil }
		S.loop(function(dt, t)
			local pos = (st.grabbed and st.grabbed.alive) and S.ground(G.pos(st.grabbed)) or P
			for i = 1, 3 do
				local ang = i * math.pi * 2 / 3
				local hold = pos + UP * (2.8 + st.h) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.3
				local face = Vector3.new(-math.cos(ang), 0, -math.sin(ang))
				local p
				local spd = 40
				if st.phase == "go" then
					p = hand:Lerp(hold, math.min(1, t / 0.5)) + UP * math.sin(math.min(1, t / 0.5) * math.pi) * 2
				elseif st.phase == "lift" then
					p = hold + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.25
					spd = 90
				else
					local me = u.alive and (G.pos(u) + UP * 3) or P
					p = hold:Lerp(me, math.clamp((t - 2.1) / 0.6, 0, 1))
				end
				put(fairies[i], p, t, face, spd)
			end
			if t >= 2.8 then
				if u.alive then
					G.heal(u, 6 * k, u)
					S.fx("heal", { amt = math.floor(6 * k), pos = G.pos(u) })
				end
				for i = 1, 3 do
					S.fade(fairies[i].body, 0.3)
					S.fade(fairies[i].wl, 0.3)
					S.fade(fairies[i].wr, 0.3)
				end
				return false
			end
			return true
		end, 3.1)
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				st.phase = "lift"
				S.say(P + UP * 6, "OOF... PESA!", c, 0.8)
				local _, list = S.hit(u, P, R, 3 * k, { knock = 0, up = 12, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					st.grabbed = st.grabbed or list[j].u
					S.status(list[j].u, "lift", 0.9, 1, u)
				end
				S.anim(0.9, function(a)
					st.h = 2.5 * a + math.sin(a * math.pi * 5) * 0.4
				end)
				S.warn(P, R, 0.9, fxc)
			end },
			{ 1.95, function()
				st.phase = "back"
				st.h = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "OPS!", c = c, size = 1.2 })
				S.fx("nova", { c = c, pos = P, r = R })
				local _, list = S.hit(u, P, R + 0.5, 7 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "shrink", 3, 0.6, u)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return lift(ps, item, w)
		end,
	}
end
