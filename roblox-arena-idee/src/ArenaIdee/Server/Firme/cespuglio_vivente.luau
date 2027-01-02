-- CESPUGLIO VIVENTE (stella N, summon): il cespuglio balza addosso ai nemici come sempre. Ogni tanto si
-- ferma e sussurra "SSST... NASCONDINO!": attorno al nemico spuntano dal prato tre cespugli tutti uguali
-- a lui che gli girano intorno sempre piu' veloci (il cerchio e' l'avviso): "QUALE SONO IO?". Poi tutti e
-- tre saltano insieme gridando "BU!": i finti scoppiano in una nuvola di foglie e quello vero piomba giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 140, 60)
	local DARK = Color3.fromRGB(35, 95, 40)

	local function hide(me, t, rec)
		if me.nascondino or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cL = item.colors[1] or LEAF
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cL)
		me.nascondino = true
		S.hold(me, 2.6)
		local P = S.ground(G.pos(t))
		local A = me.pos
		local h0 = me.hover or 0
		local R = 6
		S.say(me.model, "SSST... NASCONDINO!", cL, 0.9)
		local bush = {}
		for i = 1, 3 do
			local ok, m = pcall(S.prop, "bush", "bush", { cL, cD }, 3)
			if ok and m then
				bush[#bush + 1] = m
				S.remove(m, 2.4)
			end
		end
		local st = { r = R, ang = 0, spd = 1.5, y = -3, jump = 0 }
		S.loop(function(dt, tt)
			if not S.alive(rec) then
				return false
			end
			st.ang = st.ang + dt * st.spd
			for i = 1, #bush do
				local m = bush[i]
				if m.Parent then
					local a = st.ang + i * 2 * math.pi / 3
					local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
					local wob = math.sin(tt * 14 + i) * 0.1
					S.place(m, CFrame.new(q + UP * (st.y + st.jump)) * CFrame.Angles(0, -a, wob))
				end
			end
			return tt < 2.2
		end, 2.3)
		-- spuntano da terra e cominciano a girare
		S.anim(0.4, function(a)
			st.y = -3 * (1 - S.ease.back(a))
		end)
		S.anim(1.1, function(a)
			st.spd = 1.5 + 7 * a
		end)
		S.warn(P, 4.5, 1.25, c)
		G.after(0.45, function()
			S.say(P + UP * 7, "QUALE SONO IO?", cL, 0.8)
			S.show("glyphs", P + UP * 4, { tx = "?", c = cL, n = 6, mode = "spin", dur = 0.9 })
		end, "cespuglio domanda")
		-- tutti e tre saltano verso il centro
		G.after(1.25, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.say(me.model, "BU!", cL, 0.6)
			local r0 = st.r
			S.anim(0.35, function(a)
				st.r = r0 * (1 - a)
				st.jump = 5 * math.sin(a * math.pi)
				if me.alive then
					me.pos = S.ground(A:Lerp(P, a))
					me.hover = h0 + 6 * math.sin(a * math.pi)
				end
			end, function()
				if not S.alive(rec) then
					return
				end
				me.hover = h0
				for i = 1, #bush do
					S.remove(bush[i])
				end
				S.show("label", P + UP * 6, { tx = "BU!", c = cL, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "wedge", c = cL, c2 = cD, n = 16, size = 0.6 })
				S.fx("poof", { pos = P + UP * 2, r = 5, c = cL })
				S.shake(P, 0.5)
				S.hit(me, P, 4.5, 10 * k, { knock = 26, up = 18, stun = 0.7, fx = item.fx, bag = rec })
			end)
		end, "cespuglio salto")
		G.after(2.2, function()
			if me.alive and me.model and me.model.Parent then
				S.say(me.model, "TROVATO!", cD, 0.7)
			end
			me.nascondino = nil
		end, "cespuglio fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return hide(me, t, rec)
				end,
			}
		end,
	}
end
