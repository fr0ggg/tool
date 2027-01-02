-- PENTOLACCIA (stella L, summon): la pentolaccia di cartapesta che si fa picchiare e semina monete resta.
-- Ogni tanto si ferma e grida "FESTA!": sopra il nemico scende una corda con appesa una sua sorellina, che
-- dondola avanti e indietro sempre piu' forte (il cerchio e' l'avviso). "CRAC!": la corda si spezza, la
-- pentolina gli cade in testa e si apre di colpo, "SORPRESA!", in una fontana di caramelle colorate e
-- monete che rimbalzano tutt'intorno e lo fanno scivolare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CANDY = { Color3.fromRGB(255, 80, 160), Color3.fromRGB(255, 220, 60), Color3.fromRGB(90, 200, 255), Color3.fromRGB(120, 230, 110) }
	local ROPE = Color3.fromRGB(170, 140, 90)

	local function party(me, t, rec)
		if rec.pBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.pBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or CANDY[2])
		local P = S.ground(G.pos(t))
		local sw = G.flatDir(G.pos(me), P)
		if sw.Magnitude < 0.1 then
			sw = Vector3.new(1, 0, 0)
		end
		local R = 4.5
		S.hold(me, 2.2)
		S.say(me.model, "FESTA!", item.colors[1] or CANDY[1], 0.7)
		local hook = P + UP * 14
		local mini = S.model(item, { height = 2.2 })
		local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, life = 2.4 })
		S.remove(mini, 2.6)
		local st = { amp = 0, len = 14, snap = false, pos = hook }
		S.loop(function(dt, t2)
			if not (mini.Parent and rope.Parent) then
				return false
			end
			if not st.snap then
				local ang = math.sin(t2 * 7) * st.amp
				local len = math.min(st.len, 9.5)
				st.pos = hook + (sw * math.sin(ang) - UP * math.cos(ang)) * len
				S.place(mini, CFrame.lookAt(st.pos, st.pos + Vector3.new(-sw.Z, 0, sw.X)) * CFrame.Angles(0, 0, ang * 0.6))
				rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, (hook - st.pos).Magnitude))
				rope.CFrame = CFrame.lookAt((hook + st.pos) / 2, hook)
			end
			return S.alive(rec)
		end, 2.6)
		S.warn(P, R, 1.45, c)
		S.anim(0.4, function(a)
			st.len = 14 * S.ease.out(a)
		end)
		S.anim(1.1, function(a)
			st.amp = 0.9 * a
		end)
		S.seq({
			{ 1.15, function()
				if not (S.alive(rec) and mini.Parent) then
					return
				end
				st.snap = true
				S.show("label", st.pos + UP * 3, { tx = "CRAC!", c = ROPE, size = 1 })
				S.fade(rope, 0.2)
				local from = st.pos
				S.anim(0.3, function(a)
					local p = from:Lerp(P + UP * 2.5, a * a)
					S.place(mini, CFrame.new(p) * CFrame.Angles(0, a * 4, 0))
				end)
			end },
			{ 1.45, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SORPRESA!", c = CANDY[1], size = 1.4 })
				S.show("confetti", P + UP * 3, { c = CANDY[1], c2 = CANDY[3], n = 16 })
				S.fx("coins", { pos = P + UP * 2 })
				S.fx("pop", { c = CANDY[2], pos = P + UP * 2, r = 3 })
				S.hit(me, P, R, 8 * k, { knock = 10, up = 10, fx = item.fx, bag = rec })
				S.fade(mini, 0.2)
				-- fontana di caramelle
				for i = 1, 8 do
					local a = i * math.pi / 4
					local cd = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CANDY[(i % 4) + 1], neon = true, life = 1.4 })
					S.fly(cd, P + UP * 2.5, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 1.5)) + UP * 0.35, 0.6, 5)
				end
				S.warn(P, R + 2, 0.6, c)
			end },
			{ 2.05, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("glyphs", P + UP, { tx = "$", c = CANDY[2], n = 8, mode = "burst" })
				S.hit(me, P, R + 2, 5 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				rec.pBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.2,
				next = G.now() + 0.5,
				fn = function(me, t)
					return party(me, t, rec)
				end,
			}
		end,
	}
end
