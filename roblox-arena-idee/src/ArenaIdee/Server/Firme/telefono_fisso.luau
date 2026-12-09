-- TELEFONO FISSO (stella J, summon): l'amico che hai chiamato arriva di corsa come sempre. Ogni tanto pero'
-- accanto a lui spunta il telefono di casa che squilla, "DRIIIN!": lui alza la cornetta ("PRONTO?") e
-- chiacchierando corre oltre il nemico... ma il filo a molla e' corto! Il filo si tende, diventa rosso e
-- lampeggia per terra (l'avviso): "OPS, IL FILO!". Poi "BOING!": la molla lo richiama indietro di colpo e
-- lui travolge chi sta in mezzo. Alla fine il telefono fa "TU-TU-TU..." e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local CREAM = Color3.fromRGB(250, 240, 215)
	local NSEG = 8

	local function call(me, t, rec)
		if rec.ring or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		rec.ring = true
		S.hold(me, 2.6)
		local B = S.ground(me.pos)
		-- il telefono: base, rotella e cornetta
		local base = S.part({ size = Vector3.new(2, 1, 2.4), color = c, life = 3, cf = CFrame.new(B + UP * 0.5) })
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.4, 1.4), color = CREAM, life = 3,
			cf = CFrame.new(B + UP * 1.05) * CFrame.Angles(0, 0, math.pi / 2) })
		local hand = S.part({ size = Vector3.new(0.6, 0.6, 2.2), color = c, life = 3 })
		local cord = {}
		for i = 1, NSEG do
			cord[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = CREAM, life = 3 })
		end
		S.say(base, "DRIIIN!", CREAM, 0.6)
		S.show("glyphs", B + UP * 2, { tx = "!", c = c, n = 4, mode = "burst", dur = 0.5 })
		local st = { taut = false }
		S.loop(function(dt, tt)
			if not (base.Parent and me.alive and me.model and me.model.Parent) or tt > 2.4 then
				return false
			end
			local ear = G.pos(me) + UP * 1.6
			hand.CFrame = CFrame.lookAt(ear, ear + (me.facing or Vector3.new(0, 0, -1))) * CFrame.Angles(0.3, 0, 0)
			dial.CFrame = CFrame.new(B + UP * 1.05) * CFrame.Angles(tt * 6, 0, math.pi / 2)
			local a0 = B + UP * 1
			local L = (ear - a0).Magnitude
			local prev = a0
			for i = 1, NSEG do
				local f = i / NSEG
				local curl = st.taut and 0 or 0.6
				local p = a0:Lerp(ear, f) + Vector3.new(math.sin(i * 2.1), math.cos(i * 2.1), 0) * curl * (1 - f) - UP * (st.taut and 0 or math.sin(f * math.pi) * L * 0.08)
				local seg = cord[i]
				seg.Size = Vector3.new(0.25, 0.25, math.max(0.3, (p - prev).Magnitude))
				seg.CFrame = CFrame.lookAt((prev + p) / 2, p)
				seg.Color = (st.taut and math.floor(tt * 10) % 2 == 0) and RED or CREAM
				prev = p
			end
			return true
		end, 2.5)
		local P, F, d
		S.seq({
			{ 0.3, function()
				if not (me.alive and t.alive) then
					return
				end
				S.say(me.model, "PRONTO? SI'... SI'...", CREAM, 0.8)
				P = S.ground(G.pos(t))
				d = G.flatDir(B, P)
				local dist = math.clamp((P - B).Magnitude + 8, 10, 32)
				F = B + d * dist
				local from = S.ground(me.pos)
				S.anim(0.6, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(F, S.ease.out(a)))
						me.facing = d
					end
				end)
			end },
			-- il filo si tende: striscia rossa per terra
			{ 0.95, function()
				if not (me.alive and F) then
					return
				end
				st.taut = true
				local len = (F - B).Magnitude
				S.part({ size = Vector3.new(4.4, 0.1, len), color = RED, neon = true, transp = 0.5, life = 0.75,
					cf = S.face((B + F) / 2 + UP * 0.1, d) })
				S.say(me.model, "OPS, IL FILO!", RED, 0.7)
			end },
			-- BOING: la molla lo richiama indietro
			{ 1.7, function()
				if not (me.alive and F and S.alive(rec)) then
					return
				end
				S.show("label", F + UP * 6, { tx = "BOING!", c = c, size = 1.2 })
				local seen, last = {}, F + UP * 2
				S.anim(0.3, function(a)
					if not me.alive then
						return
					end
					me.pos = S.ground(F:Lerp(B + d * 1.5, a))
					me.facing = d
					local p = me.pos + UP * 2
					S.sweep(me, last, p, 2.2, 7 * k, { knock = 28, up = 8, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					S.fx("thud", { pos = B, r = 4 })
					st.taut = false
				end)
			end },
			{ 2.2, function()
				S.say(B + UP * 3, "TU-TU-TU...", CREAM, 0.7)
				S.fade(base, 0.4)
				S.fade(dial, 0.4)
				S.fade(hand, 0.4)
				for i = 1, NSEG do
					S.fade(cord[i], 0.4)
				end
			end },
			{ 2.7, function()
				rec.ring = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 34,
				pause = 2.6,
				next = G.now() + 0.3,
				fn = function(me, t)
					return call(me, t, rec)
				end,
			}
		end,
	}
end
