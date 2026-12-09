-- RAGNO ROBOT (stella L, summon): i due ragni d'acciaio che sparano laser restano. Ogni tanto uno si ferma,
-- l'occhio rosso lampeggia "BERSAGLIO!" e spara tre CHIODINI che si piantano a triangolo attorno al nemico.
-- Tra i chiodini si accendono tre fili laser rossi: e' una RETE LASER (il cerchio e' l'avviso). "TRAPPOLA
-- PRONTA!"... poi i chiodini scivolano verso il centro, il triangolo si stringe e chi c'e' dentro prende la
-- scossa: "STRINGO!" e, quando si chiude del tutto, "ZAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 50)
	local DARK = Color3.fromRGB(55, 55, 65)

	local function web(me, t, rec)
		if rec.webBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.webBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cD = item.colors[1] or DARK
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local P = S.ground(G.pos(t))
		local R = 5.5
		local L = 2.6
		S.hold(me, 2.2)
		S.say(me.model, "BERSAGLIO!", c, 0.6)
		S.show("tint", me, { c = c, dur = 0.5 })
		local from = G.pos(me) + UP * 1.5
		local pins, beams, at = {}, {}, {}
		local st = { r = R, on = false }
		for i = 1, 3 do
			at[i] = (i - 1) * math.pi * 2 / 3 + math.random() * 0.4
			pins[i] = S.part({ size = Vector3.new(0.5, 1.6, 0.5), color = cD, mat = "Metal", life = L, cf = CFrame.new(from) })
			beams[i] = S.part({ size = Vector3.new(0.18, 0.18, 1), color = c, neon = true, transp = 1, life = L })
		end
		local function pinPos(i)
			return P + Vector3.new(math.cos(at[i]), 0, math.sin(at[i])) * st.r + UP * 0.8
		end
		for i = 1, 3 do
			S.fly(pins[i], from, pinPos(i), 0.35, 4, function()
				S.fx("thud", { pos = P + Vector3.new(math.cos(at[i]), 0, math.sin(at[i])) * R, r = 1 })
			end)
		end
		S.warn(P, R, 1.2, c)
		S.loop(function()
			if not (st.on and pins[1].Parent) then
				return pins[1].Parent ~= nil and S.alive(rec)
			end
			for i = 1, 3 do
				local a, b = pinPos(i), pinPos((i % 3) + 1)
				pins[i].CFrame = CFrame.new(a)
				beams[i].Size = Vector3.new(0.18, 0.18, math.max(0.1, (b - a).Magnitude))
				beams[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				beams[i].Transparency = 0
			end
			return S.alive(rec)
		end, L)
		S.seq({
			{ 0.45, function()
				st.on = true
				S.say(P + UP * 5, "TRAPPOLA PRONTA!", c, 0.7)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "STRINGO!", c = c, size = 1.1 })
				S.hit(me, P, R, 7 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					st.r = R * (1 - 0.92 * S.ease.inOut(a))
				end)
			end },
			{ 1.75, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "ZAP!", c = c, size = 1.4 })
				S.fx("pop", { c = c, pos = P + UP, r = 3 })
				S.show("sparkle", P + UP * 2, { c = c, n = 10 })
				S.hit(me, P, 3, 7 * k, { knock = 14, up = 8, stun = 0.5, fx = item.fx, bag = rec })
				for i = 1, 3 do
					S.fade(pins[i], 0.3)
					S.fade(beams[i], 0.2)
				end
			end },
			{ 2.3, function()
				rec.webBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.2,
				next = G.now() + 0.5,
				fn = function(me, t)
					return web(me, t, rec)
				end,
			}
		end,
	}
end
