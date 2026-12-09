-- SERVIZIO IN CAMERA (stella P, summon): il cameriere col vassoio d'argento ti cura mentre combatti, come
-- sempre. Ogni tanto pero' si ferma, "SPREMUTA FRESCA!", e alza una caraffa di succo d'arancia sopra la
-- testa, sempre piu' in alto, da vero cameriere esperto. Il succo scende in un arco lunghissimo fino al
-- nemico (il cerchio e' l'avviso): "SPLASH!", e lascia una pozza appiccicosa che rallenta. Poi la caraffa
-- sale ancora, "DA PIU' IN ALTO!", e l'ultimo getto lo spinge via: "SERVITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local JUICE = Color3.fromRGB(255, 165, 40)
	local GLASS = Color3.fromRGB(210, 235, 245)
	local N = 7

	local function pour(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local c = G.fxColor(item.fx, JUICE)
		S.hold(me, 3.1)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local L = 3.2
		local jug = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.1, 1.1), color = GLASS, transp = 0.3, life = L })
		local inside = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 0.9, 0.9), color = JUICE, life = L })
		local drops = {}
		for i = 1, N do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, transp = 1, life = L })
		end
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = c, transp = 1, life = L })
		local st = { h = 3, tip = 0, flow = 0, P = P }
		S.loop(function(dt, tt)
			if not jug.Parent then
				return false
			end
			local hand = me.pos + UP * st.h + d * 0.6
			local cf = S.face(hand, d) * CFrame.Angles(-st.tip * 1.6, 0, 0)
			jug.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			inside.CFrame = cf * CFrame.new(0, -0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local mouth = (cf * CFrame.new(0, 0.6, -0.4)).Position
			local tgt = st.P + UP * 0.3
			for i = 1, N do
				local a = ((i - 1) / (N - 1) + tt * 2) % 1
				local p = mouth:Lerp(tgt, a) + UP * (4 * a * (1 - a) * 3)
				drops[i].CFrame = CFrame.new(p)
				drops[i].Transparency = (st.flow > 0) and 0.1 or 1
				drops[i].Size = Vector3.new(0.4, 0.4, 0.4) * (1 + st.flow)
			end
			return S.alive(rec)
		end, L)
		S.say(model, "SPREMUTA FRESCA!", c, 0.8)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-170), 0, 0), 0.4)
		S.anim(0.6, function(a)
			st.h = 3 + 4 * S.ease.out(a)
		end)
		S.warn(P, 3.4, 0.9, c)
		S.seq({
			{ 0.6, function()
				st.tip = 1
				st.flow = 0.6
				S.show("glyphs", me.pos + UP * 9, { tx = "GLU GLU", c = c, n = 3, mode = "rise", dur = 0.6 })
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = c, size = 1.1 })
				S.show("props", P + UP, { mode = "ball", c = c, n = 8, size = 0.4 })
				puddle.Transparency = 0.2
				puddle.Size = Vector3.new(0.15, 6.5, 6.5)
				puddle.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
				S.hit(me, P, 3.4, 5 * k, { knock = 2, slow = 2, fx = item.fx, bag = rec })
			end },
			{ 1.3, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.hit(me, P, 3.4, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
				S.say(model, "DA PIU' IN ALTO!", cW, 0.8)
				st.flow = 0
				st.tip = 0.3
				S.anim(0.4, function(a)
					st.h = 7 + 3 * S.ease.back(a)
				end)
				if t.alive then
					st.P = S.ground(G.pos(t))
				end
				S.warn(st.P, 4, 0.8, c)
			end },
			{ 2.1, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.tip = 1.1
				st.flow = 1.4
			end },
			{ 2.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", st.P + UP * 6, { tx = "SERVITO!", c = c, size = 1.3 })
				S.show("ring", st.P, { c = c, r = 4 })
				S.fx("pop", { c = c, pos = st.P + UP, r = 4 })
				S.hit(me, st.P, 4, 7 * k, { knock = 24, up = 4, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				st.flow = 0
				st.tip = 0
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.3)
					S.say(model, "ALTRO, SIGNORE?", cW, 0.8)
				end
				S.fade(jug, 0.4)
				S.fade(inside, 0.4)
				S.fade(puddle, 0.5)
				for i = 1, N do
					S.fade(drops[i], 0.3)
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
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return pour(me, t, rec)
				end,
			}
		end,
	}
end
