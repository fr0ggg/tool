-- BACCHETTA DELLA FATA (stella G, arma): le stelline normali restano. Al primo colpo e poi ogni 4 agiti
-- la bacchetta ("FATINE, A ME!") e ne escono tre fatine luminose che volano attorno al nemico facendo il
-- GIROTONDO e spargendo polvere rosa a terra (il cerchio e' l'avviso). Quando il girotondo si chiude si
-- tuffano tutte insieme su di lui: "PICCINO PICCINO!", chi e' dentro si rimpicciolisce. Poi tornano da te
-- e ti curano un pochino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 200)
	local SILVER = Color3.fromRGB(225, 230, 245)

	local function ring(ps, item, w)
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
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local fairies = {}
		for i = 1, 3 do
			fairies[i] = {
				body = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 3.4 }),
				wl = S.part({ size = Vector3.new(0.9, 0.6, 0.06), color = wing, transp = 0.35, mat = "Glass", life = 3.4 }),
				wr = S.part({ size = Vector3.new(0.9, 0.6, 0.06), color = wing, transp = 0.35, mat = "Glass", life = 3.4 }),
			}
		end
		local function put(f, p, t, face)
			if not f.body.Parent then
				return
			end
			local cf = CFrame.lookAt(p, p + face)
			local flap = math.sin(t * 40) * 0.7
			f.body.CFrame = cf
			f.wl.CFrame = cf * CFrame.new(-0.35, 0.2, 0.2) * CFrame.Angles(0, flap, 0) * CFrame.new(-0.45, 0, 0)
			f.wr.CFrame = cf * CFrame.new(0.35, 0.2, 0.2) * CFrame.Angles(0, -flap, 0) * CFrame.new(0.45, 0, 0)
		end
		S.say(u.model, "FATINE, A ME!", c, 0.8)
		S.show("sparkle", u, { c = c, n = 8 })
		S.warn(P, R, 1.6, fxc)
		local hand = G.pos(u) + UP * 2
		local phase = "go"
		local done, said = false, false
		S.loop(function(dt, t)
			if not u.alive then
				phase = "back"
			end
			for i = 1, 3 do
				local ang = t * 5 + i * math.pi * 2 / 3
				local orbit = P + UP * (2.5 + math.sin(t * 6 + i) * 0.5) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
				local p
				if phase == "go" then
					p = hand:Lerp(orbit, math.min(1, t / 0.4))
				elseif phase == "dive" then
					p = orbit:Lerp(P + UP * 1.5, math.min(1, (t - 1.6) / 0.25))
				else
					local me = u.alive and (G.pos(u) + UP * 3) or P
					p = (P + UP * 2):Lerp(me, math.clamp((t - 1.9) / 0.6, 0, 1))
				end
				put(fairies[i], p, t, Vector3.new(-math.sin(ang), 0, math.cos(ang)))
			end
			if phase == "go" and t > 0.4 and math.random() < 0.15 then
				S.fx("drop", { pos = P + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4)), c = c })
			end
			if phase == "go" and t >= 1.6 then
				phase = "dive"
			end
			if phase == "dive" and t >= 1.85 and not done then
				done = true
				phase = "back"
				if u.alive then
					S.fx("nova", { c = c, pos = P, r = R })
					S.show("label", P + UP * 5, { tx = "PICCINO PICCINO!", c = c, size = 1 })
					local _, list = S.hit(u, P, R, 9 * k, { knock = 10, fx = item.fx, bag = w })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "shrink", 3, 0.6, u)
					end
				end
			end
			if t >= 2.5 then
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
			if phase == "go" and t > 0.5 and not said then
				said = true
				S.show("bubble", P + UP * 5, { tx = "GIROTONDO!", c = c })
			end
			return true
		end, 3)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return ring(ps, item, w)
		end,
	}
end
