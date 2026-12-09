-- REMORA (stella I, summon): i pesci ventosa si attaccano come sempre, ma ogni tanto uno alza la pinna come
-- un pollice, "PASSAGGIO?". Nessuno si ferma... "MI ARRANGIO!": incolla la ventosa per terra, "SCHLUP!", e
-- indietreggia allungandosi come un ELASTICO, mentre a terra si accende la corsia verso il nemico (l'avviso).
-- Poi la ventosa si stacca, "PLOP!", e il pesce parte come una fionda di gomma a testa bassa: travolge chi trova.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(80, 85, 95)
	local PAD = Color3.fromRGB(160, 160, 170)
	local PINK = Color3.fromRGB(230, 150, 160)
	local SEA = Color3.fromRGB(120, 200, 255)

	local function sling(me, t, rec)
		local model = me.model
		if me.elastico or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		me.elastico = true
		S.hold(me, 2.8)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h0 = me.hover or 0
		-- la pinna-pollice alzata
		local top = S.cf(model).Position + UP * (S.height(model) * 0.5)
		local thumb = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.4, 0.9), color = item.colors[1] or GREY, cf = S.face(top + UP * 0.7, d), life = 0.6 })
		S.say(model, "PASSAGGIO?", c, 0.6)
		-- la ventosa a terra e l'elastico che la lega al pesce
		local padPos = A + d * 1.2
		local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.7, 1.7), color = PAD, mat = "Fabric", transp = 1, cf = CFrame.new(padPos + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2), life = 2.8 })
		local band = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = item.colors[2] or PINK, mat = "Fabric", transp = 1, life = 2.8 })
		local st = { band = false }
		S.loop(function()
			if not (band.Parent and me.alive and model.Parent) then
				return false
			end
			if st.band then
				local a = padPos + UP * 0.3
				local b = S.cf(model).Position
				local len = math.max(0.3, (b - a).Magnitude)
				local w = math.max(0.15, 0.6 - len * 0.08)
				band.Size = Vector3.new(w, w, len)
				band.CFrame = CFrame.lookAt((a + b) / 2, b)
				band.Transparency = 0
			else
				band.Transparency = 1
			end
			return true
		end, 2.8)
		S.seq({
			{ 0.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.remove(thumb)
				S.say(model, "MI ARRANGIO!", c, 0.6)
				pad.Transparency = 0
				S.show("label", padPos + UP * 3, { tx = "SCHLUP!", c = PAD, size = 0.9 })
				st.band = true
				-- indietreggia tendendo l'elastico
				S.anim(0.7, function(a)
					if me.alive then
						me.pos = A - d * (4.5 * S.ease.out(a))
					end
				end)
				-- la corsia di lancio (l'avviso)
				local far = P + d * 4
				S.part({ size = Vector3.new(2.4, 0.1, (far - A).Magnitude), color = c, neon = true, transp = 0.6, cf = CFrame.lookAt((A + far) / 2 + UP * 0.08, far + UP * 0.08), life = 1.2 })
				S.warn(P, 2.6, 0.85, c)
			end },
			{ 1.45, function()
				st.band = false
				S.remove(band)
				S.fade(pad, 0.3)
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", padPos + UP * 3, { tx = "PLOP!", c = c, size = 1.2 })
				S.fx("pop", { c = c, pos = padPos + UP, r = 2 })
				local from = me.pos
				local to = P + d * 4
				local seen, last = {}, from + UP * 1.5
				S.anim(0.3, function(a)
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.pos = from:Lerp(to, a)
					me.hover = h0 + 1.2 * math.sin(a * math.pi)
					local now = me.pos + UP * 1.5
					S.sweep(me, last, now, 2.2, 10 * k, { knock = 26, up = 12, fx = item.fx, bag = rec }, seen)
					last = now
				end, function()
					me.hover = h0
					if me.alive and S.alive(rec) then
						S.show("label", to + UP * 3, { tx = "CIUC!", c = PAD, size = 0.8 })
						S.hit(me, to, 3, 3 * k, { knock = 10, fx = item.fx, bag = rec })
					end
				end)
			end },
			{ 2.6, function()
				me.elastico = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.remN = (rec.remN or 0) + 1
			u.special = {
				every = 8,
				range = 26,
				pause = 2.6,
				next = G.now() + 0.5 + (rec.remN - 1) * 4,
				fn = function(me, t)
					return sling(me, t, rec)
				end,
			}
		end,
	}
end
