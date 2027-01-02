-- LUCIDATRICE (stella J, mount): la lucidatrice scivola e carica come sempre. Ogni tanto pero' vede per
-- terra l'OMBRA del nemico e la scambia per una macchia: "MACCHIA OSTINATA!". Ci corre sopra col disco che
-- gira a mille e la strofina a giri stretti, "STRIC! STRIC! STRIC!", e l'ombra (che gli resta attaccata ai
-- piedi) si rimpicciolisce a ogni passata, e lui con lei prende i colpi. Alla fine l'ombra sparisce del
-- tutto: "PULITO!", un luccichio "TING!" e il nemico scivola via sul pavimento tirato a specchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADE = Color3.fromRGB(25, 20, 35)
	local SHINE = Color3.fromRGB(255, 250, 220)

	local function scrub(me, t, rec)
		local model = me.model
		if me.lucida or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 50, 50))
		me.lucida = true
		S.hold(me, 2.9)
		local L = 3
		local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = item.colors[2] or SHINE, mat = "Metal", life = L })
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.08, 6, 6), color = SHADE, transp = 0.15, life = L })
		local st = { r = 3, ang = 0, spin = 8, orbit = false, P = S.ground(G.pos(t)) }
		S.loop(function(dt, tt)
			if not (pad.Parent and me.alive) then
				return false
			end
			if t.alive then
				st.P = S.ground(G.pos(t))
			end
			if st.orbit then
				st.ang = st.ang + dt * 9
				me.pos = S.ground(st.P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 2.2)
				me.facing = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			end
			shadow.Size = Vector3.new(0.08, st.r * 2, st.r * 2)
			shadow.CFrame = CFrame.new(st.P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
			pad.CFrame = CFrame.new(S.ground(me.pos) + UP * 0.25) * CFrame.Angles(0, tt * st.spin, math.pi / 2)
			return tt < L - 0.1
		end, L)
		S.say(model, "MACCHIA OSTINATA!", c, 0.8)
		S.warn(st.P, 3.5, 0.8, c)
		local O = me.pos
		S.anim(0.4, function(a)
			if me.alive then
				me.pos = O:Lerp(S.ground(st.P + G.flatDir(st.P, O) * 2.2), a)
			end
			st.spin = 8 + a * 30
		end, function()
			st.ang = math.atan2((me.pos - st.P).Z, (me.pos - st.P).X)
			st.orbit = true
		end)
		for i = 1, 3 do
			G.after(0.8 + (i - 1) * 0.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.r = 3 - i * 0.75
				S.show("label", st.P + UP * 5, { tx = "STRIC!", c = SHINE, size = 0.7 + i * 0.1 })
				S.show("sparkle", st.P + UP * 0.5, { c = SHINE, n = 4 })
				S.hit(me, st.P, 3.5, 2.5 * k, { knock = 0, slow = 0.6, fx = item.fx, bag = rec })
				if i == 3 then
					S.warn(st.P, 3.5, 0.6, SHINE)
				end
			end, "lucidatrice stric")
		end
		G.after(2.25, function()
			st.orbit = false
			me.lucida = nil
			if not (me.alive and S.alive(rec)) then
				return
			end
			st.r = 0.05
			S.fade(shadow, 0.2)
			S.show("label", st.P + UP * 6, { tx = "PULITO!", c = SHINE, size = 1.3 })
			S.show("sparkle", st.P + UP * 3, { c = SHINE, n = 12, r = 2 })
			S.show("label", st.P + UP * 3, { tx = "TING!", c = c, size = 0.8 })
			local _, list = S.hit(me, st.P, 3.5, 7 * k, { knock = 24, fx = item.fx, bag = rec })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "slow", 1.5, 0.5, me)
			end
			S.fade(pad, 0.4)
		end, "lucidatrice pulito")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return scrub(me, t, rec)
				end,
			}
		end,
	}
end
