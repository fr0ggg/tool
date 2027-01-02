-- ROBOT ASPIRAPOLVERE (stella E, evocazione): i due dischetti girano e investono come sempre. Ogni tanto
-- uno fa "BIP-BIP!", la spazzola laterale gira vorticosa e a terra si disegna la sua rotta a puntini:
-- tre tratti a zig-zag che rimbalzano come contro muri invisibili, passando sotto i piedi del nemico.
-- Dopo l'avviso parte a tutta: aspira la polvere (puntini che spariscono dentro), "BIP!" a ogni angolo, e
-- chi si trova sulla rotta saltella via con i piedi pizzicati ("HOP!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 40, 45)
	local LED = Color3.fromRGB(80, 220, 255)

	local function patrol(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local led = G.fxColor(item.fx, LED)
		S.hold(me, 2.6)
		-- rotta: di lato al nemico, sotto i suoi piedi, poi rimbalzo a caso
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, tp)
		local side = Vector3.new(-d.Z, 0, d.X) * ((math.random() < 0.5) and -1 or 1)
		local ang = (math.random() - 0.5) * 1.6
		local bounce = d * math.cos(ang) + side * math.sin(ang)
		local pts = { me.pos, S.ground(tp - d * 5 + side * 5), S.ground(tp + d * 1), S.ground(tp + d * 1 + bounce * 9) }
		-- puntini della rotta (avviso)
		for i = 1, 3 do
			local a0, b0 = pts[i], pts[i + 1]
			local n = math.max(2, math.floor((b0 - a0).Magnitude / 2.5))
			for j = 1, n do
				local p = a0:Lerp(b0, j / n)
				S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = led, neon = true, cf = CFrame.new(p + UP * 0.25), life = 0.65 + i * 0.35 })
			end
		end
		S.say(model, "BIP-BIP!", led, 0.8)
		S.show("glyphs", model, { tx = "·", c = Color3.fromRGB(160, 150, 130), n = 8, mode = "swirl", r = 3, dur = 0.7 })
		-- spazzola laterale che gira
		local brush = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.8, 1.8), color = DARK, mat = "Fabric", life = 2.7 })
		S.anim(2.6, function(a)
			if brush.Parent and model.Parent then
				brush.CFrame = S.cf(model) * CFrame.new(0.9, -0.3, -0.9) * CFrame.Angles(0, a * 60, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end, function()
			S.remove(brush)
		end)
		local seen = {}
		local function leg(i)
			if not (me.alive and S.alive(rec) and model.Parent) then
				return
			end
			if i > 3 then
				S.say(model, "PULITO!", led, 0.8)
				return
			end
			local a0, b0 = pts[i], pts[i + 1]
			local last = a0
			local f = G.flatDir(a0, b0)
			S.anim(0.35, function(a)
				if me.alive then
					local p = a0:Lerp(b0, a)
					me.pos = p
					if f.Magnitude > 0.01 then
						me.facing = f
					end
					local hits = S.sweep(me, last + UP, p + UP, 2.2, 4 * k, { knock = 10, up = 40, fx = item.fx, bag = rec }, seen)
					for h = 1, #hits do
						S.show("label", G.pos(hits[h]) + UP * 3, { tx = "HOP!", c = led })
					end
					last = p
				end
			end, function()
				if me.alive and i < 3 then
					S.say(model, "BIP!", led, 0.4)
					S.show("ring", b0, { c = led, r = 2 })
				end
				leg(i + 1)
			end)
		end
		G.after(0.65, function()
			leg(1)
		end, "firma robottino")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 2.6,
				fn = function(me, t)
					return patrol(me, t, rec)
				end,
			}
		end,
	}
end
