-- BAMBOLA MALEDETTA (stella G, evocazione): la bambola salta addosso come sempre. Ogni tanto si blocca,
-- le si accendono due occhietti rossi e sussurra "GIOCHIAMO?". Poi sparisce in uno sbuffo nero e
-- ricompare piu' vicina al nemico ("UNO..."), sparisce ancora e ricompare ancora piu' vicina ("DUE..."):
-- ogni volta le luci tremolano. Alla terza riappare proprio alle spalle del nemico, sotto di lui si accende
-- un cerchio rosso scuro (l'avviso) e "BU!": lo spavento fa male e lascia stordito ("AAAH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(25, 10, 20)
	local EYE = Color3.fromRGB(255, 30, 40)

	local function play(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 10, 25))
		local h = math.clamp(me.height or 2.5, 1.5, 6)
		S.hold(me, 2.8)
		me.facing = G.flatDir(me.pos, G.pos(t))
		-- gli occhietti rossi
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, neon = true, life = 2.9 })
		end
		S.loop(function()
			if not (me.alive and eyes[1].Parent) then
				S.remove(eyes[1])
				S.remove(eyes[2])
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local sd = Vector3.new(-f.Z, 0, f.X)
			for i = 1, 2 do
				eyes[i].CFrame = CFrame.new(me.pos + UP * (h * 0.85) + f * (h * 0.22) + sd * (i == 1 and 0.25 or -0.25))
			end
			return true
		end, 2.9)
		S.say(model, "GIOCHIAMO?", c, 0.8)
		S.show("tint", me.pos, { c = DARK, dur = 0.3 })
		-- due scomparse, ogni volta piu' vicina
		local words = { "UNO...", "DUE..." }
		for n = 1, 2 do
			G.after(0.25 + n * 0.45, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				local tp = G.pos(t)
				S.fx("poof", { c = DARK, pos = me.pos, r = 2 })
				me.pos = S.ground(me.pos:Lerp(tp, n == 1 and 0.4 or 0.6))
				me.facing = G.flatDir(me.pos, tp)
				S.fx("poof", { c = DARK, pos = me.pos, r = 2 })
				S.show("glitch", me.pos, { c = c, dur = 0.25 })
				S.say(model, words[n], c, 0.45)
			end, "bambola passo")
		end
		-- la terza: alle spalle del nemico, cerchio, poi BU!
		local spot
		G.after(1.2, function()
			if not (me.alive and t.alive and S.alive(rec)) then
				return
			end
			local tp = G.pos(t)
			local away = G.flatDir(me.pos, tp)
			S.fx("poof", { c = DARK, pos = me.pos, r = 2 })
			spot = S.ground(tp)
			me.pos = S.ground(tp + away * 3)
			me.facing = -away
			S.fx("poof", { c = DARK, pos = me.pos, r = 2.5 })
			S.show("flash", spot, { c = DARK, dur = 0.3 })
			S.warn(spot, 4.5, 0.65, c)
		end, "bambola dietro")
		G.after(1.9, function()
			if not (spot and me.alive and S.alive(rec)) then
				return
			end
			S.show("label", spot + UP * 6, { tx = "BU!", c = EYE, size = 1.6 })
			S.fx("nova", { c = c, pos = spot, r = 4.5 })
			S.shake(spot, 0.6)
			local _, list = S.hit(me, spot, 4.5, 10 * k, { knock = 30, stun = 0.8, fx = item.fx, bag = rec })
			for i = 1, #(list or {}) do
				S.show("bubble", list[i].u, { tx = "AAAH!", c = Color3.fromRGB(255, 255, 255) })
			end
			S.say(model, "HIHIHI", c, 0.7)
		end, "bambola bu")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
