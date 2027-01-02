-- SOUFFLE' (stella K, transform): ti gonfi gigante come un souffle' nel forno, come sempre. In piu' sotto il
-- nemico compare uno stampino bianco e sopra la sua testa parte il timer da cucina (il cerchio avvisa):
-- "STA LIEVITANDO...". Il souffle' cresce dorato sotto i suoi piedi e lo spinge su come un ascensore, "DING!":
-- il cappello salta in aria come un tappo e lui con lui. Poi "PFFF...": si sgonfia, e lo sbuffo caldo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 248, 240)
	local CRUST = Color3.fromRGB(205, 140, 60)

	local function oven(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(250, 225, 130)
		local cT = item.colors[2] or CRUST
		local c = G.fxColor(item.fx, cG)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local L = 3.3
			local cup = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.5, 0.5), color = WHITE, life = L })
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.6, 0.6), color = WHITE, mat = "Glass", transp = 0.2, life = L })
			local body = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6, 6), color = cG, life = L })
			local cap = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 6.4, 6.4), color = cT, life = L })
			-- r = raggio dello stampino, rise = quanto e' cresciuto il souffle', pop = salto del cappello
			local st = { r = 0.3, rise = 0, pop = 0, wob = 0 }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local rot = CFrame.Angles(0, 0, math.pi / 2)
				local R = st.r
				cup.Size = Vector3.new(2, R * 2, R * 2)
				cup.CFrame = CFrame.new(P + UP * 1) * rot
				rim.Size = Vector3.new(0.3, R * 2 + 0.4, R * 2 + 0.4)
				rim.CFrame = CFrame.new(P + UP * 2) * rot
				local h = 0.4 + st.rise * 4.5
				local w = R * 2 - 0.3 + math.sin(t * 9) * st.wob
				body.Size = Vector3.new(h, w, w)
				body.CFrame = CFrame.new(P + UP * (1.5 + h / 2)) * rot
				cap.Size = Vector3.new(1.6, w + 0.5, w + 0.5)
				cap.CFrame = CFrame.new(P + UP * (2.3 + h + st.pop)) * CFrame.Angles(0, t * st.pop, 0) * rot
				return t < L - 0.05
			end, L)
			S.anim(0.3, function(a)
				st.r = 0.3 + 3 * S.ease.back(a)
			end)
			S.say(P + UP * 6, "STA LIEVITANDO...", cG, 1)
			S.show("count", P + UP * 9, { n = 3, tx = "DING!", c = cT, dur = 1.3 })
			S.warn(P, 4, 1.4, c)
			S.anim(1.3, function(a)
				st.rise = a * 0.8
				st.wob = 0.15 * a
			end)
			S.seq({
				{ 0.85, function()
					if u.alive then
						S.say(body, "SALE... SALE...", cT, 0.5)
						S.hit(u, P, 4, 2 * k, { knock = 0, up = 10, fx = item.fx, bag = bag })
					end
				end },
				{ 1.4, function()
					S.anim(0.15, function(a)
						st.rise = 0.8 + 0.2 * a
					end)
					S.anim(0.6, function(a)
						st.pop = 7 * math.sin(a * math.pi)
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 8, { tx = "DING!", c = cT, size = 1.3 })
					S.show("sparkle", P + UP * 6, { c = cG, n = 10 })
					S.hit(u, P, 4, 6 * k, { knock = 4, up = 24, fx = item.fx, bag = bag })
				end },
				{ 1.8, function()
					S.say(cap, "oh no...", cT, 0.6)
					S.warn(P, 6.5, 0.6, cG)
					st.wob = 0.4
				end },
				{ 2.35, function()
					S.anim(0.3, function(a)
						st.rise = 1 - 0.9 * S.ease.out(a)
						st.wob = 0
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "PFFF...", c = cG, size = 1.1 })
					S.show("ring", P + UP, { c = WHITE, r = 6.5, n = 2, dur = 0.5 })
					S.fx("poof", { c = WHITE, pos = P + UP * 2, r = 5 })
					S.hit(u, P, 6.5, 4 * k, { knock = 26, slow = 1, fx = item.fx, bag = bag })
				end },
				{ 2.75, function()
					S.fade(cup, 0.3)
					S.fade(rim, 0.3)
					S.fade(body, 0.3)
					S.fade(cap, 0.3)
				end },
			})
		end, "souffle")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			oven(ps, item)
		end,
	}
end
