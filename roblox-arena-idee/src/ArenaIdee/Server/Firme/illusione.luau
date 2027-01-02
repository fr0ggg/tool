-- ILLUSIONE (stella F, summon): le tre copie di vetro di te distraggono i nemici come sempre, ma a turno
-- fanno un trucco. Una copia si ferma, sopra la testa le gira un "?" e sotto il nemico compare il cerchio:
-- "INDOVINA CHI?". Poi sparisce e riappare addosso a lui, ma e' finta: "CRASH!" va in mille schegge di vetro
-- che tagliano chi e' vicino... e un attimo dopo si ricompone li' accanto: "TA-DAAN! ERA FINTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(180, 225, 255)
	local MAGIC = Color3.fromRGB(150, 120, 255)

	local function trick(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GLASS)
		me.busy = true
		S.hold(me, 2.2)
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(G.pos(me), P)
		S.say(model, "INDOVINA CHI?", MAGIC, 0.8)
		S.show("glyphs", me, { tx = "?", c = MAGIC, n = 3, mode = "spin" })
		S.show("tint", me, { c = c, n = 3 })
		S.warn(P, 4.5, 0.75, c)
		G.after(0.75, function()
			if not (me.alive and S.alive(rec)) then
				me.busy = nil
				return
			end
			local from = G.pos(me)
			-- riappare addosso al nemico e va in frantumi
			me.pos = S.ground(P + me.facing * 1.5)
			S.fx("blink", { c = MAGIC, from = from, to = P + UP * 2 })
			S.show("label", P + UP * 6, { tx = "CRASH!", c = c, size = 1.2 })
			S.show("props", P + UP * 2.5, { mode = "wedge", c = c, n = 12, size = 0.6 })
			S.show("glitch", me, { c = c, dur = 0.5 })
			S.flash(P + UP * 2, c, 5)
			S.hit(me, P, 4.5, 7 * k, { knock = 30, up = 10, slow = 1, fx = item.fx, bag = rec })
		end, "illusione")
		-- si ricompone accanto a lui
		G.after(1.4, function()
			me.busy = nil
			if me.alive and model.Parent then
				S.fx("spawn", { c = c, pos = G.pos(me), r = 2.5 })
				S.say(model, "TA-DAAN! ERA FINTA!", MAGIC, 0.9)
			end
		end, "illusione")
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if u and u.alive then
				S.show("label", G.pos(u) + UP * 7, { tx = "QUAL E' QUELLO VERO?", c = MAGIC, size = 0.9 })
			end
		end,
		onUnit = function(u, rec)
			-- a turno: la prima copia subito, le altre dopo
			local n = #rec.units
			u.special = {
				every = 5.5,
				range = 30,
				pause = 0.5,
				next = G.now() + 0.6 + (n - 1) * 1.6,
				fn = function(me, t)
					return trick(me, t, rec)
				end,
			}
		end,
	}
end
