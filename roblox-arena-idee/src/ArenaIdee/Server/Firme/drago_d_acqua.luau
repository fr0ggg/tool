-- DRAGO D'ACQUA (stella M, summon): il drago fatto d'acqua vola e spara getti a pressione come sempre. Ogni
-- tanto gioca a NASCONDINO: accanto a se' apre una pozzanghera e ci si tuffa dentro di testa, "TUFFO!",
-- sparendo sotto terra. Una fila di bollicine corre per terra fino al nemico, dove si allarga una seconda
-- pozzanghera (cerchio d'avviso)... "CUCU'!": il drago schizza fuori proprio da li' sotto e lo lancia in
-- aria con una colonna d'acqua, poi si scrolla come un cane bagnato: "SCIUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 170, 240)
	local FOAM = Color3.fromRGB(235, 248, 255)

	local function puddle(pos, c, r, life)
		return S.part({ shape = "Cylinder", size = Vector3.new(0.12, r * 2, r * 2), cf = CFrame.new(pos + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = c, transp = 0.3, life = life })
	end

	local function hide(me, t, rec)
		if me.cucu or not (me.alive and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		me.cucu = true
		me.dash = nil
		S.hold(me, 2.6)
		local h0 = me.hover or 8
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local A = S.ground(me.pos + d * 3)
		local p1 = puddle(A, c, 3, 1.6)
		local p2 = puddle(P, c, 4, 2.6)
		p2.Transparency = 0.7
		S.say(me.model, "TUFFO!", c, 0.6)
		local O = me.pos
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = O:Lerp(A, a)
				me.hover = h0 + (-10 - h0) * a * a
				me.facing = d
			end
		end, function()
			S.fx("geyser", { c = c, pos = A, r = 2.5 })
			S.show("label", A + UP * 5, { tx = "SPLOSH!", c = FOAM, size = 0.9 })
		end)
		S.warn(P, 4.5, 1.0, c)
		-- le bollicine corrono sotto terra fino alla seconda pozzanghera
		for i = 1, 4 do
			G.after(0.45 + i * 0.12, function()
				if S.alive(rec) then
					S.show("props", A:Lerp(P, i / 4) + UP * 0.4, { c = FOAM, n = 3, mode = "ball", size = 0.3 })
				end
			end, "drago bolle")
		end
		G.after(0.5, function()
			if me.alive then
				me.pos = P
				me.hover = -10
			end
			if p2.Parent then
				p2.Transparency = 0.3
			end
			S.show("glyphs", P + UP * 3, { tx = "?", c = FOAM, n = 3 })
		end, "drago sotto")
		G.after(1.02, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 8, { tx = "CUCU'!", c = c, size = 1.4 })
			S.fx("geyser", { c = c, pos = P, r = 4.5 })
			S.hit(me, P, 4.5, 10 * k, { knock = 10, up = 24, fx = item.fx, bag = rec })
			S.anim(0.35, function(a)
				if me.alive then
					me.hover = -10 + (h0 + 10) * S.ease.out(a)
				end
			end)
		end, "drago fuori")
		G.after(1.7, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(me.model, "SCIUFF!", FOAM, 0.6)
			S.show("props", me.model, { c = c, c2 = FOAM, n = 8, mode = "ball", size = 0.4 })
			S.fade(p2, 0.5)
		end, "drago scrollata")
		G.after(2.6, function()
			me.cucu = nil
			if me.alive then
				me.hover = h0
			end
		end, "drago fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 40, pause = 2.6, next = G.now() + 0.5, fn = function(me, t)
				return hide(me, t, rec)
			end }
		end,
	}
end
