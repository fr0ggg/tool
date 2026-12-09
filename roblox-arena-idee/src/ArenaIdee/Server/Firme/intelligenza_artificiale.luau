-- INTELLIGENZA ARTIFICIALE (stella G, evocazione): l'assistente ti cura come sempre. Ogni tanto pero'
-- "ANALIZZO..." studia come si muove il nemico e INDOVINA dove andra': li' proietta un suo fantasma di
-- luce azzurra con la scritta "PREVISTO 97%" e una scia di puntini (il cerchio e' l'avviso). Poi dal cielo
-- cade un raggio di dati sul punto previsto: se l'ha preso "PREVISIONE ESATTA!" e ti cura un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local WHITE = Color3.fromRGB(240, 250, 255)

	local function predict(me, t, rec)
		if not (S.alive(rec) and me.alive and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local p0 = G.pos(t)
		S.hold(me, 1.6)
		S.say(me.model, "ANALIZZO...", c, 0.6)
		S.show("beamto", p0, { from = me.pos + UP * 3, c = c })
		S.show("meter", me.model, { tx = "CALCOLO", c = c, dur = 0.6 })
		G.after(0.25, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local p1 = t.alive and G.pos(t) or p0
			local v = (p1 - p0) / 0.25
			v = Vector3.new(v.X, 0, v.Z) * 0.75
			if v.Magnitude > 10 then
				v = v.Unit * 10
			end
			local P = S.ground(p1 + v)
			-- fantasma previsto: corpo, testa, scia di puntini
			local body = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 2, 2), cf = CFrame.new(P + UP * 1.9) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.6, life = 1.2 })
			local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), cf = CFrame.new(P + UP * 4.3), color = c, neon = true, transp = 0.6, life = 1.2 })
			for i = 1, 4 do
				local d = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), cf = CFrame.new(S.ground(p1:Lerp(P, i / 5)) + UP * 0.4), color = WHITE, neon = true, life = 0.9 })
				S.fade(d, 0.9)
			end
			S.say(head, "PREVISTO 97%", WHITE, 0.8)
			S.warn(P, 4.5, 0.7, c)
			S.show("ring", P, { c = c, r = 4.5, n = 2 })
			G.after(0.7, function()
				S.fade(body, 0.2)
				S.fade(head, 0.2)
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.fx("bolt", { big = true, c = c, from = P + UP * 18, to = P })
				S.show("glyphs", P + UP * 2, { tx = "01", c = c, n = 10, mode = "burst", dur = 0.6 })
				local n = S.hit(me, P, 4.5, 8 * k, { knock = 20, stun = 0.7, fx = item.fx, bag = rec })
				local owner = S.owner(rec)
				if n > 0 then
					S.say(me.model, "PREVISIONE ESATTA!", c, 0.9)
					if owner and owner.alive then
						G.heal(owner, 8, me)
					end
				else
					S.say(me.model, "RICALCOLO...", WHITE, 0.8)
				end
			end, "ia raggio")
		end, "ia previsione")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 32, pause = 1.2, next = G.now() + 0.5, fn = function(me, target)
				return predict(me, target, rec)
			end }
		end,
	}
end
