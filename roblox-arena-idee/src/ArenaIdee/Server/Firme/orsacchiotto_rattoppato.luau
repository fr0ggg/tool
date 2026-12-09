-- ORSACCHIOTTO RATTOPPATO (stella L, summon): i tre peluche pieni di toppe mordicchiano come sempre. Ogni
-- tanto uno si sbottona il CUORE DI STOFFA dal petto e lo lancia al nemico: "TI PRESTO IL CUORE!". Il cuore
-- gli si attacca addosso e batte, "TU-TUM... TU-TUM...", e a ogni battito un po' della sua vita torna ai
-- peluche. Poi l'orsetto ci ripensa, "ME LO RIDAI?", e il cuore torna a casa con un ultimo battitone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(190, 40, 60)
	local THREAD = Color3.fromRGB(245, 230, 200)
	local BROWN = Color3.fromRGB(150, 100, 60)

	local function heart(me, t, rec)
		local model = me.model
		if me.cuore or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = G.fxColor(item.fx, item.colors[2] or RED)
		local cB = item.colors[1] or BROWN
		me.cuore = true
		S.hold(me, 3.6)
		local L = 3.6
		-- il cuore: due palline, una punta a rombo e il punto di cucitura
		local lobes = {
			S.part({ shape = "Ball", size = Vector3.new(1, 1, 0.7), color = cR, mat = "Fabric", life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1, 1, 0.7), color = cR, mat = "Fabric", life = L }),
		}
		local tip = S.part({ size = Vector3.new(1, 1, 0.6), color = cR, mat = "Fabric", life = L })
		local stitch = S.part({ size = Vector3.new(1.1, 0.12, 0.75), color = THREAD, life = L })
		local st = { pos = G.pos(me) + UP * ((me.height or 3) * 0.6), s = 1, on = nil }
		S.loop(function(dt, tt)
			if not tip.Parent then
				return false
			end
			local p = st.pos
			if st.on and st.on.alive then
				p = G.pos(st.on) + UP * 1.2
			end
			local s = st.s
			local cf = CFrame.new(p) * CFrame.Angles(0, tt * 1.5, 0)
			lobes[1].CFrame = cf * CFrame.new(-0.35 * s, 0.25 * s, 0)
			lobes[2].CFrame = cf * CFrame.new(0.35 * s, 0.25 * s, 0)
			tip.CFrame = cf * CFrame.new(0, -0.2 * s, 0) * CFrame.Angles(0, 0, math.rad(45))
			stitch.CFrame = cf * CFrame.new(0, 0.1 * s, 0) * CFrame.Angles(0, 0, 0.5)
			for _, p2 in ipairs({ lobes[1], lobes[2] }) do
				p2.Size = Vector3.new(1, 1, 0.7) * s
			end
			tip.Size = Vector3.new(0.95, 0.95, 0.6) * s
			return S.alive(rec)
		end, L)
		S.say(model, "TI PRESTO IL CUORE!", cB, 0.9)
		local P = S.ground(G.pos(t))
		S.warn(P, 3.5, 0.65, cR)
		local from = st.pos
		S.anim(0.6, function(a)
			st.pos = from:Lerp(G.pos(t) + UP * 1.2, a) + UP * (4 * 4 * a * (1 - a))
		end, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			S.show("label", G.pos(t) + UP * 5, { tx = "ATTACCATO AL CUORE!", c = cR, size = 0.8 })
			if S.hitOne(me, t, 3 * k, { knock = 0, fx = item.fx, bag = rec }) then
				st.on = t
				S.status(t, "slow", 1.6, 0.5, me)
			end
		end)
		-- i battiti: il cuore si gonfia (l'avviso) e poi batte
		for n = 1, 3 do
			local T = 0.75 + n * 0.5
			G.after(T - 0.15, function()
				if st.on then
					S.anim(0.15, function(a)
						st.s = 1 + 0.6 * a
					end)
				end
			end, "orsacchiotto gonfia")
			G.after(T, function()
				st.s = 1
				local v = st.on
				if not (v and v.alive and me.alive and S.alive(rec)) then
					return
				end
				S.show("label", G.pos(v) + UP * 4.5, { tx = "TU-TUM!", c = cR, size = 0.7 + n * 0.1 })
				S.show("glyphs", G.pos(v) + UP * 2, { tx = "♥", c = cR, n = 3, mode = "rise" })
				if S.hitOne(me, v, 2.5 * k, { knock = 0, fx = item.fx, bag = rec }) then
					for _, o in ipairs(rec.units or {}) do
						if o.alive then
							G.heal(o, 2 * k, me)
						end
					end
				end
			end, "orsacchiotto battito")
		end
		S.seq({
			{ 2.35, function()
				if me.model and me.model.Parent then
					S.say(me.model, "ME LO RIDAI?", cB, 0.8)
				end
				if st.on and st.on.alive then
					S.warn(S.ground(G.pos(st.on)), 4, 0.65, cR)
				end
			end },
			{ 3.0, function()
				local v = st.on
				st.on = nil
				if v and v.alive and me.alive and S.alive(rec) then
					st.pos = G.pos(v) + UP * 1.2
					S.show("label", st.pos + UP * 4, { tx = "TU-TUUUM!", c = cR, size = 1.2 })
					S.fx("pulse", { c = cR, pos = S.ground(st.pos), r = 4 })
					S.hit(me, S.ground(st.pos), 4, 5 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
				end
				local a0 = st.pos
				S.anim(0.4, function(a)
					if me.alive then
						st.pos = a0:Lerp(G.pos(me) + UP * ((me.height or 3) * 0.6), a) + UP * (3 * 4 * a * (1 - a))
					end
				end, function()
					for _, p in ipairs({ lobes[1], lobes[2], tip, stitch }) do
						S.fade(p, 0.2)
					end
					if me.model and me.model.Parent then
						S.say(me.model, "RICUCITO!", cB, 0.6)
					end
				end)
			end },
			{ 3.6, function()
				me.cuore = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 28, pause = 3.4, next = G.now() + 0.4, fn = function(me, t)
				return heart(me, t, rec)
			end }
		end,
	}
end
