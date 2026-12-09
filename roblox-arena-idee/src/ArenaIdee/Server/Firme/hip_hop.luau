-- HIP HOP (stella P, summon): i due ballerini di strada che fanno le capriole addosso restano. Ogni tanto
-- pero' uno si ferma e fa il "POPPING": a ogni scatto delle braccia, "POP!", parte un'onda luminosa per terra
-- che corre fino al nemico (il cerchio e' l'avviso). Tre scatti, tre onde. Poi il ballerino si blocca in
-- posa, "LOCK!", e davanti al nemico si chiude di scatto un LUCCHETTO d'oro gigante: "CLIC!", lui resta
-- bloccato. Finale: il lucchetto si spalanca, "SBLOCCATO!", e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function popLock(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cG)
		S.hold(me, 1.6)
		local P = S.ground(G.pos(t))
		local A = S.ground(me.pos)
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local L = 3
		S.warn(P, 3.5, 1.3, c)
		local function pop(i)
			if not (S.alive(rec) and me.alive) then
				return
			end
			local arm = (i % 2 == 1) and "ArmL" or "ArmR"
			S.pose(model, arm, CFrame.Angles(0, 0, (i % 2 == 1) and 1.4 or -1.4), 0.06)
			G.after(0.18, function()
				if model.Parent then
					S.pose(model, arm, CFrame.new(), 0.08)
				end
			end, "hip hop braccio")
			S.say(model, "POP!", cG, 0.3)
			local wave = S.part({ size = Vector3.new(3.2, 0.2, 0.6), color = (i == 2) and cB or cG, neon = true, life = 0.5 })
			S.anim(0.35, function(a)
				local p = A:Lerp(P, a) + UP * 0.15
				wave.CFrame = CFrame.lookAt(p, p + d)
			end, function()
				S.remove(wave)
				if S.alive(rec) and me.alive then
					S.show("ring", P, { c = cG, r = 3 })
					S.hit(me, P, 3.5, 2 * k, { knock = 2, fx = item.fx, bag = rec })
				end
			end)
		end
		-- il lucchetto: corpo, arco a U (due gambe e il ponte) e il buco della chiave
		local Q = P - d * 2.2 + UP * 3
		local face = CFrame.lookAt(Q, Q - d)
		local body = S.part({ size = Vector3.new(3, 2.6, 0.9), color = cG, mat = "Metal", transp = 1, life = L })
		local hole = S.part({ size = Vector3.new(0.4, 0.9, 0.2), color = cB, transp = 1, life = L })
		local legs = {
			S.part({ size = Vector3.new(0.5, 2.2, 0.5), color = Color3.fromRGB(200, 200, 210), mat = "Metal", transp = 1, life = L }),
			S.part({ size = Vector3.new(0.5, 2.2, 0.5), color = Color3.fromRGB(200, 200, 210), mat = "Metal", transp = 1, life = L }),
		}
		local bridge = S.part({ size = Vector3.new(2.4, 0.5, 0.5), color = Color3.fromRGB(200, 200, 210), mat = "Metal", transp = 1, life = L })
		local st = { up = 1.6, open = 0 }
		local function place()
			body.CFrame = face
			hole.CFrame = face * CFrame.new(0, -0.2, -0.5)
			local lift = st.up
			legs[1].CFrame = face * CFrame.new(-0.95, 1.9 + lift, 0)
			legs[2].CFrame = face * CFrame.new(0.95, 1.9 + lift + st.open * 1.5, 0) * CFrame.Angles(0, 0, 0)
			bridge.CFrame = face * CFrame.new(0, 3 + lift, 0) * CFrame.new(st.open * 0.6, st.open * 0.8, 0) * CFrame.Angles(0, 0, st.open * 0.6)
		end
		place()
		S.seq({
			{ 0.25, function()
				pop(1)
			end },
			{ 0.6, function()
				pop(2)
			end },
			{ 0.95, function()
				pop(3)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(model, "LOCK!", cG, 0.6)
				for _, p in ipairs({ body, hole, legs[1], legs[2], bridge }) do
					p.Transparency = 0
				end
				S.warn(P, 3, 0.6, c)
			end },
			{ 1.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.1, function(a)
					st.up = 1.6 * (1 - a)
					place()
				end)
				S.show("label", Q + UP * 3, { tx = "CLIC!", c = cG, size = 1.2 })
				local _, list = S.hit(me, P, 3, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "#", c = cG, n = 4, mode = "orbit", r = 2 })
				end
				S.warn(P, 3.2, 0.6, c)
			end },
			{ 2.45, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.open = a
					place()
				end)
				S.show("label", Q + UP * 4, { tx = "SBLOCCATO!", c = c, size = 1.1 })
				S.hit(me, P, 3.2, 4 * k, { knock = 16, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				for _, p in ipairs({ body, hole, legs[1], legs[2], bridge }) do
					S.fade(p, 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			-- i due ballerini non fanno il numero nello stesso momento
			rec.hipN = (rec.hipN or 0) + 1
			local delay = 0.4 + (rec.hipN - 1) * 3
			u.special = {
				every = 7,
				range = 30,
				pause = 1.2,
				next = G.now() + delay,
				fn = function(me, t)
					return popLock(me, t, rec)
				end,
			}
		end,
	}
end
